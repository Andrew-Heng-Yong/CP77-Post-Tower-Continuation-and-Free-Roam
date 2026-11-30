"""Install the verified Raymond doorway handler over the 19 November marker build."""
import argparse
from datetime import datetime, timezone
from pathlib import Path

from runtime import BASE_SHA, CORE_SHA as PREVIOUS_CORE_SHA, HERE, PRIOR, S29, build
import deploy as tx
import fixtures

BASE = PRIOR / "installed_manifest.json"
CANDIDATE = HERE / "candidate_01"
PACKAGE = CANDIDATE / "package"
CORE = CANDIDATE / "core_manifest.json"
CORE_SHA = "2D1D961803C231A046302463F198C8469827DAFC12C45AA83DDCBCE243BCC1D7"
PROOF = CANDIDATE / "verification.json"
PROOF_SHA = "E24409B264B25DD6A54A584FDD7E36F8AB3C66BF0A7E411819E1C80ED712AD9A"
COMPILE = HERE / "work/compile_01/assessment.json"
ASSETS = HERE / "work/pack_01/readback.json"
OUT = HERE / "deployment_01"
PLAN = OUT / "install_plan.json"
CASES = OUT / "fixture_results.json"
RECOVERY = OUT / "recovery"
RECEIPT = RECOVERY / "installed.json"
INSTALLED = HERE / "installed_manifest.json"
CHANGED = (build.ARCHIVE, S29)
tx.CHANGED = CHANGED


def inputs():
    if not __debug__:
        raise RuntimeError("Run with assertions enabled")
    assert build.sha(BASE) == BASE_SHA and build.sha(CORE) == CORE_SHA and build.sha(PROOF) == PROOF_SHA
    base, core, proof = (build.read(p) for p in (BASE, CORE, PROOF))
    assert base["status"] == "INSTALLED_VERIFIED" and core["status"] == proof["status"] == "STAGED_OFFLINE"
    assert (base["game_root"], base["save_root"]) == (str(build.GAME), str(tx.SAVES))
    assert build.sha(build.safe(build.GAME, build.EXE)) == build.EXE_SHA
    assert core["baseline_sha256"] == BASE_SHA and proof["core_sha256"] == CORE_SHA
    assert core["predecessor_candidate_sha256"] == base["core_manifest_sha256"] == PREVIOUS_CORE_SHA
    assert build.sha(PRIOR / "candidate_01/core_manifest.json") == PREVIOUS_CORE_SHA
    before, after = base["core_files"], core["core_files"]
    assert len(before) == len(after) == 51 and [r["path"] for r in before] == [r["path"] for r in after]
    assert [n["path"] for o, n in zip(before, after) if o != n] == core["changed_paths"] == list(CHANGED)
    assert build.sha(COMPILE) == core["compile_assessment_sha256"] and build.sha(ASSETS) == core["asset_assessment_sha256"]
    compiler, assets = build.read(COMPILE), build.read(ASSETS)
    assert compiler["status"] == "PASS" and compiler["changed_sources"] == [S29]
    assert compiler["compiled_sha256"] == build.sha(COMPILE.parent / "cache/compiled.redscripts")
    assert compiler["source_after"][S29] == build.row(PACKAGE, S29)["sha256"]
    assert (assets["baseline_sha256"], assets["members"], assets["unchanged_members"]) == (BASE_SHA, 1772, 1770)
    assert assets["archive_sha256"] == build.row(PACKAGE, build.ARCHIVE)["sha256"]
    build.verify_rows(PACKAGE, after)
    return base, core, compiler


def check_recovery():
    fixtures.ROOT, fixtures.CHANGED, fixtures.PACKAGE = OUT, CHANGED, PACKAGE
    cases = []
    for name, step in (("round_trip", None), ("after_archive", 1), ("after_script", 2)):
        plan, game, saves, recovery = fixtures.make_fixture(name)
        try:
            tx.install(plan, game, saves, PACKAGE, recovery, fixtures.allow_fixture, fail_after=step)
        except RuntimeError as error:
            if step is None or str(error) != f"Fixture interruption after replacement {step}":
                raise
            assert build.read(recovery / "recovered.json")["status"] == "RESTORED_PREDECESSOR_VERIFIED"
        else:
            assert step is None
            build.verify_rows(game, plan["after"])
            tx.recover(plan, game, saves, recovery, fixtures.allow_fixture)
        build.verify_rows(game, plan["before"])
        tx.verify_protected(plan, game, saves)
        assert not list(game.rglob(".ptfr_seat_*"))
        cases.append(name)
    build.write(CASES, {"status": "PASS", "cases": cases, "changed_paths": list(CHANGED),
                        "game_writes": 0, "save_writes": 0})


def prepare():
    tx.closed()
    base, core, compiler = inputs()
    build.verify_rows(build.GAME, base["core_files"])
    tx.compare_sources(compiler, "source_before")
    prior_plan = Path(base["installation_plan"])
    assert build.sha(prior_plan) == base["installation_plan_sha256"]
    environment = tx.archive_environment(build.GAME)
    assert environment == build.read(prior_plan)["archive_environment"]
    assert len(environment["archives"]) + 1 == build.read(ASSETS)["providers"]
    build.plain(OUT)
    OUT.mkdir(exist_ok=False)
    check_recovery()
    plan = dict(paths=list(CHANGED), baseline_sha256=BASE_SHA, candidate_sha256=CORE_SHA,
                before=base["core_files"], after=core["core_files"], fixture_sha256=build.sha(CASES),
                game_root=str(build.GAME), save_root=str(tx.SAVES), package_root=str(PACKAGE),
                required_files=base["required_files"], archivexl_files=base["archivexl_files"], ifp_files=base["ifp_files"],
                preferences=[build.row(build.GAME, r["path"]) for r in base["preferences_at_install"]],
                saved_files=tx.snapshot(tx.SAVES), archive_environment=environment)
    tx.verify_protected(plan, build.GAME, tx.SAVES)
    build.write(PLAN, plan)
    print(f"Ready: plan {build.sha(PLAN)}, {len(plan['saved_files'])} save files, three recovery fixtures passed.")


def live(action, digest):
    tx.closed()
    base, core, compiler = inputs()
    assert digest == build.sha(PLAN)
    plan = build.read(PLAN)
    assert (plan["game_root"], plan["save_root"], plan["package_root"]) == (str(build.GAME), str(tx.SAVES), str(PACKAGE))
    assert (plan["baseline_sha256"], plan["candidate_sha256"]) == (BASE_SHA, CORE_SHA)
    assert plan["paths"] == list(CHANGED) and plan["before"] == base["core_files"] and plan["after"] == core["core_files"]
    assert plan["fixture_sha256"] == build.sha(CASES) and build.read(CASES)["status"] == "PASS"
    if action == "recover":
        assert build.read(RECOVERY / "prepared.json")["paths"] == list(CHANGED)
        plan["saved_files"] = tx.snapshot(tx.SAVES)
        plan["preferences"] = [build.row(build.GAME, r["path"]) for r in plan["preferences"]]
        tx.verify_protected(plan, build.GAME, tx.SAVES)
        tx.recover(plan, build.GAME, tx.SAVES, RECOVERY, tx.closed)
        print("Verified predecessor files restored.")
        return
    if action == "install":
        assert not INSTALLED.exists() and not RECOVERY.exists()
        tx.compare_sources(compiler, "source_before")
        tx.install(plan, build.GAME, tx.SAVES, PACKAGE, RECOVERY, tx.closed,
                   verify_after=lambda: tx.compare_sources(compiler, "source_after"))

    receipt = build.read(RECEIPT)
    assert receipt["status"] == "INSTALLED_VERIFIED" and receipt["changed_paths"] == list(CHANGED)
    build.verify_rows(build.GAME, plan["after"])
    build.verify_rows(RECOVERY / "old", [r for r in plan["before"] if r["path"] in CHANGED])
    tx.verify_protected(plan, build.GAME, tx.SAVES)
    tx.compare_sources(compiler, "source_after")
    saves = {r["path"]: r["sha256"] for r in plan["saved_files"]}
    if not INSTALLED.exists():
        build.write(INSTALLED, dict(base, schema="PTFR_INSTALLED_RAYMOND_BAR_RETURN_V2", core_epoch="RAYMOND_BAR_RETURN",
            recorded_utc=datetime.now(timezone.utc).isoformat(), predecessor_manifest=str(BASE), predecessor_manifest_sha256=BASE_SHA,
            core_manifest=str(CORE), core_manifest_sha256=CORE_SHA, core_files=plan["after"], changed_paths=list(CHANGED),
            archive_sha256=build.row(build.GAME, build.ARCHIVE)["sha256"], compile_assessment=str(COMPILE),
            compile_assessment_sha256=build.sha(COMPILE), asset_assessment=str(ASSETS), asset_assessment_sha256=build.sha(ASSETS),
            verification=str(PROOF), verification_sha256=PROOF_SHA, installation_plan=str(PLAN), installation_plan_sha256=digest,
            installation_receipt=str(RECEIPT), installation_receipt_sha256=build.sha(RECEIPT), rollback_backup=str(RECOVERY / "old"),
            rollback_verified=True, preferences_at_install=plan["preferences"], save_files_preserved=receipt["save_files_preserved"],
            autosave_2_sha256=saves.get("AutoSave-2/sav.dat"), autosave_16_sha256=saves.get("AutoSave-16/sav.dat"),
            game_launches=0, save_writes=0, gameplay="PENDING_USER_RETEST"))
    installed = build.read(INSTALLED)
    assert installed["installation_receipt_sha256"] == build.sha(RECEIPT) and installed["core_manifest_sha256"] == CORE_SHA
    assert installed["autosave_2_sha256"] == saves.get("AutoSave-2/sav.dat") and installed["rollback_verified"]
    print(receipt)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=("prepare", "install", "verify", "recover"))
    parser.add_argument("--plan-sha")
    args = parser.parse_args()
    if args.action == "prepare":
        prepare()
    else:
        live(args.action, args.plan_sha)
