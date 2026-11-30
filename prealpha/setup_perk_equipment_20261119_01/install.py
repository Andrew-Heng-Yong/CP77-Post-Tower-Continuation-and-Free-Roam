"""Install the cumulative Tower setup update using the verified file transaction."""

import argparse
import shutil
from datetime import datetime, timezone
from pathlib import Path

from stage import BASE, BASE_SHA, DONOR, DONOR_SHA, EDITED, HERE, SCRIPTS, build
import deploy as tx

CORE = HERE / "candidate_01/core_manifest.json"
CORE_SHA = "633D5CCDB4C5B1FEAE8B7A50446AD0E5F882AAED7E7E37CC9EE75E1B2D91437B"
PACKAGE = CORE.parent / "package"
COMPILE = HERE / "work/stage_04/compile/assessment.json"
WORK = HERE / "work/install_01"
PLAN = WORK / "install_plan.json"
CASES = WORK / "fixture_results.json"
RECOVERY = WORK / "recovery"
RECEIPT = RECOVERY / "installed.json"
INSTALLED = HERE / "installed_manifest.json"
CET = "bin/x64/plugins/cyber_engine_tweaks/mods/PTFR_PreAlpha/init.lua"
CHANGED = tuple(sorted({CET, SCRIPTS + "PTFR_LoadingCoverLC1.reds"} | EDITED))
tx.CHANGED = CHANGED


def require(condition, message):
    if not condition:
        raise ValueError(message)


def inputs():
    require(build.sha(BASE) == BASE_SHA and build.sha(CORE) == CORE_SHA and
            build.sha(DONOR / "core_manifest.json") == DONOR_SHA, "Candidate or predecessor changed")
    base, core, donor = (build.read(path) for path in (BASE, CORE, DONOR / "core_manifest.json"))
    require(base["status"] == "INSTALLED_VERIFIED" and core["status"] == "STAGED_OFFLINE" and
            base["game_root"] == str(build.GAME) and base["save_root"] == str(tx.SAVES) and
            build.sha(build.safe(build.GAME, build.EXE)) == build.EXE_SHA, "Wrong game or installation")
    require(core["baseline_sha256"] == donor["baseline_sha256"] == BASE_SHA and
            core["predecessor_candidate_sha256"] == DONOR_SHA, "Staged lineage mismatch")
    before, after = base["core_files"], core["core_files"]
    require(len(before) == len(after) == 51 and [r["path"] for r in before] == [r["path"] for r in after] and
            [a["path"] for a, b in zip(before, after) if a != b] == list(CHANGED), "Unexpected game replacements")
    require([a["path"] for a, b in zip(after, donor["core_files"], strict=True) if a != b] ==
            core["changed_paths"] == sorted(EDITED), "Unexpected staged-parent differences")
    build.verify_rows(PACKAGE, after)
    proof = build.read(COMPILE)
    require(build.sha(COMPILE) == core["compile_assessment_sha256"] and proof["status"] == "PASS" and
            proof["registered_sources"] == len(proof["compiled"]) == core["registered_sources"] and
            build.sha(COMPILE.parent / "cache/compiled.redscripts") == proof["compiled_sha256"], "Compiler proof mismatch")
    for files, hashes in ((before, proof["installed"]), (after, proof["compiled"])):
        require(all(hashes[r["path"]] == r["sha256"] for r in files if r["path"].endswith(".reds")), "Wrong compile inputs")
    require(build.sha(HERE / "test_refunds.mjs") == core["fixture_sha256"] and
            (COMPILE.parent.parent / "fixtures.log").read_text(encoding="utf-8").splitlines() ==
            ["PASS " + name for name in core["passed_fixture_groups"]] + ["17 fixture groups passed"], "Fixture proof mismatch")
    return base, core, dict(proof, auxiliary_inputs=proof["auxiliary"])


def check_recovery():
    passed = []
    for point in range(len(CHANGED) + 1):
        name = f"interrupted_after_{point}" if point else "install_and_rollback"
        root = WORK / "fixtures" / name
        game, saves, recovery = (root / rel for rel in ("game", "saves", "recovery"))
        for rel in CHANGED:
            target = build.safe(game, rel)
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(build.safe(build.GAME, rel), target)
        control = build.safe(game, "archive/pc/mod/external.archive")
        control.parent.mkdir(parents=True)
        control.write_bytes(b"unrelated mod")
        saves.mkdir()
        (saves / "test.sav").write_bytes(b"untouched save")
        plan = dict(before=[build.row(game, rel) for rel in CHANGED], after=[build.row(PACKAGE, rel) for rel in CHANGED],
                    required_files=[build.row(game, "archive/pc/mod/external.archive")], archivexl_files=[], ifp_files=[],
                    preferences=[], archive_environment=tx.archive_environment(game), saved_files=tx.snapshot(saves))
        def fixture_guard():
            build.plain(root)
            require(root.is_relative_to(WORK / "fixtures"), "Fixture escaped the workspace")
        try:
            tx.install(plan, game, saves, PACKAGE, recovery, fixture_guard, fail_after=point or None)
        except RuntimeError as error:
            if not point or str(error) != f"Fixture interruption after replacement {point}":
                raise
            require(build.read(recovery / "recovered.json")["status"] == "RESTORED_PREDECESSOR_VERIFIED", "Recovery failed")
        else:
            require(point == 0, "Interruption not exercised")
            tx.recover(plan, game, saves, recovery, fixture_guard)
        build.verify_rows(game, plan["before"])
        tx.verify_protected(plan, game, saves)
        require(not list(game.rglob(".ptfr_seat_*")), "Unfinished replacement in fixture")
        passed.append(name)
    build.write(CASES, {"status": "PASS", "cases": passed, "changed_paths": list(CHANGED)})


def prepare():
    tx.closed()
    base, core, proof = inputs()
    build.verify_rows(build.GAME, base["core_files"])
    tx.compare_sources(proof, "installed")
    environment = tx.archive_environment(build.GAME)
    previous = Path(base["installation_plan"])
    require(build.sha(previous) == base["installation_plan_sha256"] and
            environment == build.read(previous)["archive_environment"], "Archive environment drifted")
    build.plain(WORK)
    WORK.mkdir(exist_ok=False)
    check_recovery()
    plan = dict(paths=list(CHANGED), game_root=str(build.GAME), save_root=str(tx.SAVES), package_root=str(PACKAGE),
                baseline_sha256=BASE_SHA, core_sha256=CORE_SHA, fixture_sha256=build.sha(CASES),
                before=base["core_files"], after=core["core_files"], required_files=base["required_files"],
                archivexl_files=base["archivexl_files"], ifp_files=base["ifp_files"], archive_environment=environment,
                preferences=[build.row(build.GAME, r["path"]) for r in base["preferences_at_install"]],
                saved_files=tx.snapshot(tx.SAVES))
    tx.verify_protected(plan, build.GAME, tx.SAVES)
    build.write(PLAN, plan)
    print(f"Ready: plan {build.sha(PLAN)}, {len(plan['saved_files'])} save files, six recovery fixtures passed.")


def apply(action, digest):
    tx.closed()
    base, core, proof = inputs()
    require(digest == build.sha(PLAN), "Install plan mismatch")
    plan = build.read(PLAN)
    require((plan["game_root"], plan["save_root"], plan["package_root"]) == (str(build.GAME), str(tx.SAVES), str(PACKAGE)) and
            plan["paths"] == list(CHANGED) and plan["before"] == base["core_files"] and plan["after"] == core["core_files"] and
            (plan["baseline_sha256"], plan["core_sha256"]) == (BASE_SHA, CORE_SHA) and
            build.sha(CASES) == plan["fixture_sha256"] and build.read(CASES)["status"] == "PASS", "Wrong install plan or fixtures")
    if action == "install":
        require(not RECOVERY.exists() and not INSTALLED.exists(), "Recovery or receipt already exists")
        tx.compare_sources(proof, "installed")
        tx.install(plan, build.GAME, tx.SAVES, PACKAGE, RECOVERY, tx.closed,
                   verify_after=lambda: tx.compare_sources(proof, "compiled"))
    receipt = build.read(RECEIPT)
    require(receipt["status"] == "INSTALLED_VERIFIED" and receipt["changed_paths"] == list(CHANGED), "Wrong installation receipt")
    build.verify_rows(build.GAME, plan["after"])
    build.verify_rows(RECOVERY / "old", [r for r in plan["before"] if r["path"] in CHANGED])
    tx.verify_protected(plan, build.GAME, tx.SAVES)
    tx.compare_sources(proof, "compiled")
    if not INSTALLED.exists():
        slots = {r["path"]: r["sha256"] for r in plan["saved_files"]}
        build.write(INSTALLED, dict(base, schema="PTFR_INSTALLED_EQUIPMENT_SETUP_V1", core_epoch="EQUIPMENT_SETUP",
            recorded_utc=datetime.now(timezone.utc).isoformat(), predecessor_manifest=str(BASE), predecessor_manifest_sha256=BASE_SHA,
            core_manifest=str(CORE), core_manifest_sha256=CORE_SHA, core_files=plan["after"], changed_paths=list(CHANGED),
            compile_assessment=str(COMPILE), compile_assessment_sha256=build.sha(COMPILE),
            verification=str(CASES), verification_sha256=build.sha(CASES), installation_plan=str(PLAN),
            installation_plan_sha256=digest, installation_receipt=str(RECEIPT), installation_receipt_sha256=build.sha(RECEIPT),
            rollback_backup=str(RECOVERY / "old"), rollback_verified=True, preferences_at_install=plan["preferences"],
            save_files_preserved=receipt["save_files_preserved"],
            autosave_2_sha256=slots.get("AutoSave-2/sav.dat"), autosave_13_sha256=slots.get("AutoSave-13/sav.dat"),
            autosave_16_sha256=slots.get("AutoSave-16/sav.dat"), gameplay="PENDING_IN_GAME_TEST"))
    recorded = build.read(INSTALLED)
    require(recorded["installation_receipt_sha256"] == build.sha(RECEIPT) and
            recorded["installation_plan_sha256"] == digest and recorded["core_files"] == core["core_files"], "Installation manifest drift")
    print(receipt)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=("prepare", "install", "verify"))
    parser.add_argument("--plan-sha")
    args = parser.parse_args()
    if args.action == "prepare":
        prepare()
    else:
        apply(args.action, args.plan_sha)
