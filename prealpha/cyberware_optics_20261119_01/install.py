"""Install the verified optics correction over the original v0.3.0-beta."""
import argparse
from datetime import datetime, timezone
from pathlib import Path
import shutil

from stage import BASE, BASE_SHA, BASE_CORE_SHA, HERE, R1, build
import deploy as tx
from fixtures import allow_fixture

CORE = HERE / "candidate_01/core_manifest.json"
CORE_SHA = "82F0C4D2276116A53705A3424684B83A3187935CB4BF22741832548D43D95FA4"
PACKAGE = CORE.parent / "package"
COMPILE = HERE / "work/stage_01/compile/assessment.json"
WORK = HERE / "work/install_01"
PLAN = WORK / "install_plan.json"
CASES = WORK / "fixture_results.json"
RECOVERY = WORK / "recovery"
RECEIPT = RECOVERY / "installed.json"
INSTALLED = HERE / "installed_manifest.json"
tx.CHANGED = (R1,)


def inputs():
    if not __debug__:
        raise RuntimeError("Run with assertions enabled")
    assert build.sha(BASE) == BASE_SHA and build.sha(CORE) == CORE_SHA
    base, core = build.read(BASE), build.read(CORE)
    assert base["status"] == "INSTALLED_VERIFIED" and core["status"] == "STAGED_OFFLINE"
    assert (base["game_root"], base["save_root"]) == (str(build.GAME), str(tx.SAVES))
    assert build.sha(build.safe(build.GAME, build.EXE)) == build.EXE_SHA
    assert core["baseline_sha256"] == BASE_SHA and core["predecessor_candidate_sha256"] == BASE_CORE_SHA
    assert build.sha(Path(base["core_manifest"])) == BASE_CORE_SHA
    assert core["changed_paths"] == [R1] and build.sha(COMPILE) == core["compile_assessment_sha256"]
    compiler = build.read(COMPILE)
    assert compiler["status"] == "PASS" and compiler["changed_sources"] == [R1]
    assert build.sha(COMPILE.parent / "cache/compiled.redscripts") == compiler["compiled_sha256"]
    assert build.row(PACKAGE, R1)["sha256"] == compiler["source_after"][R1]
    before, after = base["core_files"], core["core_files"]
    assert len(before) == len(after) == 51 and [r["path"] for r in before] == [r["path"] for r in after]
    assert [left["path"] for left, right in zip(before, after) if left != right] == [R1]
    build.verify_rows(PACKAGE, after)
    return base, core, compiler


def check_recovery():
    for name, step in (("round_trip", None), ("interrupted_replacement", 1)):
        root = WORK / "fixtures" / name
        game, saves, backup = (root / relative for relative in ("game", "saves", "recovery"))
        target = build.safe(game, R1)
        target.parent.mkdir(parents=True, exist_ok=False)
        shutil.copyfile(build.safe(build.GAME, R1), target)
        external = game / "archive/pc/mod/external.archive"
        external.parent.mkdir(parents=True, exist_ok=False)
        external.write_bytes(b"protected archive fixture")
        saves.mkdir()
        (saves / "test.sav").write_bytes(b"protected save fixture")
        plan = dict(before=[build.row(game, R1)], after=[build.row(PACKAGE, R1)], required_files=[],
                    archivexl_files=[], ifp_files=[], preferences=[], archive_environment=tx.archive_environment(game),
                    saved_files=tx.snapshot(saves))
        try:
            tx.install(plan, game, saves, PACKAGE, backup, allow_fixture, fail_after=step)
        except RuntimeError as error:
            if step is None or str(error) != "Fixture interruption after replacement 1":
                raise
            assert build.read(backup / "recovered.json")["status"] == "RESTORED_PREDECESSOR_VERIFIED"
        else:
            assert step is None
            tx.recover(plan, game, saves, backup, allow_fixture)
        build.verify_rows(game, plan["before"])
        tx.verify_protected(plan, game, saves)
        assert not list(game.rglob(".ptfr_seat_*"))
    build.write(CASES, {"status": "PASS", "cases": ["round_trip", "interrupted_replacement"]})


def prepare():
    tx.closed()
    base, core, compiler = inputs()
    build.verify_rows(build.GAME, base["core_files"])
    tx.compare_sources(compiler, "source_before")
    previous = Path(base["installation_plan"])
    assert build.sha(previous) == base["installation_plan_sha256"]
    environment = tx.archive_environment(build.GAME)
    assert environment == build.read(previous)["archive_environment"]
    build.plain(WORK)
    WORK.mkdir(exist_ok=False)
    check_recovery()
    plan = dict(paths=[R1], baseline_sha256=BASE_SHA, core_sha256=CORE_SHA, fixture_sha256=build.sha(CASES),
                before=base["core_files"], after=core["core_files"], game_root=str(build.GAME),
                save_root=str(tx.SAVES), package_root=str(PACKAGE), archive_environment=environment,
                required_files=base["required_files"], archivexl_files=base["archivexl_files"], ifp_files=base["ifp_files"],
                preferences=[build.row(build.GAME, row["path"]) for row in base["preferences_at_install"]],
                saved_files=tx.snapshot(tx.SAVES))
    tx.verify_protected(plan, build.GAME, tx.SAVES)
    build.write(PLAN, plan)
    print(f"Plan {build.sha(PLAN)} | {len(plan['saved_files'])} saved files | two recovery fixtures passed")


def apply(action, digest):
    tx.closed()
    base, core, compiler = inputs()
    assert digest == build.sha(PLAN)
    plan = build.read(PLAN)
    assert (plan["game_root"], plan["save_root"], plan["package_root"]) == (str(build.GAME), str(tx.SAVES), str(PACKAGE))
    assert plan["paths"] == [R1] and (plan["baseline_sha256"], plan["core_sha256"]) == (BASE_SHA, CORE_SHA)
    assert plan["fixture_sha256"] == build.sha(CASES) and build.read(CASES)["status"] == "PASS"
    assert plan["before"] == base["core_files"] and plan["after"] == core["core_files"]
    if action == "install":
        assert not RECOVERY.exists() and not INSTALLED.exists()
        tx.compare_sources(compiler, "source_before")
        tx.install(plan, build.GAME, tx.SAVES, PACKAGE, RECOVERY, tx.closed,
                   verify_after=lambda: tx.compare_sources(compiler, "source_after"))
    receipt = build.read(RECEIPT)
    assert receipt["status"] == "INSTALLED_VERIFIED" and receipt["changed_paths"] == [R1]
    build.verify_rows(build.GAME, core["core_files"])
    build.verify_rows(RECOVERY / "old", [r for r in plan["before"] if r["path"] == R1])
    tx.verify_protected(plan, build.GAME, tx.SAVES)
    tx.compare_sources(compiler, "source_after")
    if not INSTALLED.exists():
        slots = {r["path"]: r["sha256"] for r in plan["saved_files"]}
        build.write(INSTALLED, dict(base, schema="PTFR_INSTALLED_CYBERWARE_OPTICS_V1", core_epoch="CYBERWARE_OPTICS",
            recorded_utc=datetime.now(timezone.utc).isoformat(), predecessor_manifest=str(BASE), predecessor_manifest_sha256=BASE_SHA,
            core_manifest=str(CORE), core_manifest_sha256=CORE_SHA, core_files=core["core_files"], changed_paths=[R1],
            compile_assessment=str(COMPILE), compile_assessment_sha256=build.sha(COMPILE),
            verification=str(CASES), verification_sha256=build.sha(CASES),
            installation_plan=str(PLAN), installation_plan_sha256=digest, installation_receipt=str(RECEIPT),
            installation_receipt_sha256=build.sha(RECEIPT), rollback_backup=str(RECOVERY / "old"),
            rollback_verified=True, preferences_at_install=plan["preferences"], save_files_preserved=receipt["save_files_preserved"],
            autosave_2_sha256=slots.get("AutoSave-2/sav.dat"), autosave_13_sha256=slots.get("AutoSave-13/sav.dat"),
            autosave_16_sha256=slots.get("AutoSave-16/sav.dat"), gameplay="PENDING_USER_RETEST"))
    verified = build.read(INSTALLED)
    assert verified["installation_receipt_sha256"] == build.sha(RECEIPT) and verified["core_manifest_sha256"] == CORE_SHA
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
