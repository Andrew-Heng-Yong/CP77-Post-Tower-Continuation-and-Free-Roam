"""Install the staged Raymond bar encounter update over the verified NCART Core."""
import argparse
from datetime import datetime, timezone
from pathlib import Path

from runtime import HERE, PARENT, S29, build
import deploy as tx
import fixtures

BASE = HERE.parent / "ncart_paradise_install_20261118_01/installed_manifest.json"
BASE_SHA = "26D703A9084D8F6FD58E3BA98055E6C160085115B91E49E6B2EE12A359C5FC7A"
CANDIDATE = HERE / "candidate_01"
CORE = CANDIDATE / "core_manifest.json"
CORE_SHA = "5EF52EE81DE307DA33D3FD7DC42BCEC4D2BDB3468F83EBB0E7AE9227A673EDBE"
PROOF = CANDIDATE / "verification.json"
PROOF_SHA = "3D4FE52587C3503262B35E5BE31FC3D845999DCAA8D1DB3881AF4CBEEAA201ED"
PACKAGE = CANDIDATE / "package"
COMPILE = HERE / "work/compile_02/assessment.json"
ASSETS = HERE / "work/pack_03/readback.json"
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
        raise RuntimeError("Run with Python assertions enabled")
    assert build.sha(BASE) == BASE_SHA and build.sha(CORE) == CORE_SHA and build.sha(PROOF) == PROOF_SHA
    base, core, proof = (build.read(p) for p in (BASE, CORE, PROOF))
    assert (base["game_root"], base["save_root"]) == (str(build.GAME), str(tx.SAVES))
    assert base["status"] == "INSTALLED_VERIFIED" and proof["status"] == core["status"] == "STAGED_OFFLINE"
    assert build.sha(build.safe(build.GAME, build.EXE)) == build.EXE_SHA
    assert core["baseline_sha256"] == BASE_SHA and proof["core_sha256"] == CORE_SHA
    assert core["predecessor_candidate_sha256"] == base["core_manifest_sha256"] == build.sha(PARENT/"core_manifest.json")
    before, after = base["core_files"], core["core_files"]
    assert len(before) == len(after) == 51 and [r["path"] for r in before] == [r["path"] for r in after]
    assert [n["path"] for n,o in zip(after,before) if n != o] == core["changed_paths"] == list(CHANGED)
    assert build.sha(COMPILE) == core["compile_assessment_sha256"] and build.sha(ASSETS) == core["asset_assessment_sha256"]
    compiler, assets = build.read(COMPILE), build.read(ASSETS)
    assert compiler["status"] == "PASS" and compiler["changed_sources"] == [S29]
    assert build.sha(COMPILE.parent/"cache/compiled.redscripts") == compiler["compiled_sha256"]
    assert (assets["members"], assets["unchanged_members"]) == (1772, 1770)
    assert assets["archive_sha256"] == build.row(PACKAGE,build.ARCHIVE)["sha256"]
    assert compiler["source_after"][S29] == build.row(PACKAGE,S29)["sha256"]
    build.verify_rows(PACKAGE, after)
    return base, core, compiler


def fixture_checks():
    fixtures.ROOT, fixtures.CHANGED, fixtures.PACKAGE = OUT, CHANGED, PACKAGE
    results = []
    for case, fail_after in (("round_trip", None), ("interrupt_after_archive", 1), ("interrupt_after_script", 2)):
        plan, game, saves, recovery = fixtures.make_fixture(case)
        try:
            tx.install(plan, game, saves, PACKAGE, recovery, fixtures.allow_fixture, fail_after=fail_after)
        except RuntimeError as exc:
            if fail_after is None or str(exc) != f"Fixture interruption after replacement {fail_after}":
                raise
            assert build.read(recovery/"recovered.json")["status"] == "RESTORED_PREDECESSOR_VERIFIED"
        else:
            assert fail_after is None
            build.verify_rows(game, plan["after"])
            tx.recover(plan, game, saves, recovery, fixtures.allow_fixture)
        build.verify_rows(game, plan["before"])
        tx.verify_protected(plan, game, saves)
        assert not list(game.rglob(".ptfr_seat_*"))
        results.append(case)
    build.write(CASES, {"status":"PASS", "cases":results, "changed_paths":list(CHANGED), "game_writes":0, "save_writes":0})


def prepare():
    tx.closed()
    base, core, compiler = inputs()
    build.verify_rows(build.GAME,base["core_files"])
    tx.compare_sources(compiler,"source_before")
    previous = Path(base["installation_plan"])
    assert build.sha(previous) == base["installation_plan_sha256"]
    environment = tx.archive_environment(build.GAME)
    assert environment == build.read(previous)["archive_environment"]
    assert len(environment["archives"]) + 1 == build.read(ASSETS)["providers"]
    build.plain(OUT)
    OUT.mkdir(exist_ok=False)
    fixture_checks()
    plan = dict(paths=list(CHANGED), before=base["core_files"], after=core["core_files"],
                baseline_sha256=BASE_SHA, candidate_sha256=CORE_SHA, fixture_sha256=build.sha(CASES),
                game_root=str(build.GAME), save_root=str(tx.SAVES), package_root=str(PACKAGE),
                required_files=base["required_files"], archivexl_files=base["archivexl_files"], ifp_files=base["ifp_files"],
                preferences=[build.row(build.GAME,r["path"]) for r in base["preferences_at_install"]],
                saved_files=tx.snapshot(tx.SAVES), archive_environment=environment)
    tx.verify_protected(plan,build.GAME,tx.SAVES)
    build.write(PLAN,plan)
    print(f"Ready. Plan {build.sha(PLAN)}, {len(plan['saved_files'])} save files.")


def live(action, digest):
    tx.closed()
    assert digest == build.sha(PLAN)
    base, core, compiler = inputs()
    plan = build.read(PLAN)
    assert plan["paths"] == list(CHANGED) and plan["before"] == base["core_files"] and plan["after"] == core["core_files"]
    assert plan["baseline_sha256"] == BASE_SHA and plan["candidate_sha256"] == CORE_SHA
    assert plan["fixture_sha256"] == build.sha(CASES) and build.read(CASES)["status"] == "PASS"
    if action == "recover":
        assert build.read(RECOVERY/"prepared.json")["paths"] == list(CHANGED)
        plan["saved_files"] = tx.snapshot(tx.SAVES)
        plan["preferences"] = [build.row(build.GAME,r["path"]) for r in plan["preferences"]]
        tx.verify_protected(plan,build.GAME,tx.SAVES)
        tx.recover(plan,build.GAME,tx.SAVES,RECOVERY,tx.closed)
        return
    if action == "install":
        assert not INSTALLED.exists() and not RECOVERY.exists()
        tx.compare_sources(compiler,"source_before")
        tx.install(plan,build.GAME,tx.SAVES,PACKAGE,RECOVERY,tx.closed,
                   verify_after=lambda: tx.compare_sources(compiler,"source_after"))
    receipt = build.read(RECEIPT)
    assert receipt["status"] == "INSTALLED_VERIFIED" and receipt["changed_paths"] == list(CHANGED)
    build.verify_rows(build.GAME,plan["after"])
    build.verify_rows(RECOVERY/"old",[r for r in plan["before"] if r["path"] in CHANGED])
    tx.verify_protected(plan,build.GAME,tx.SAVES)
    tx.compare_sources(compiler,"source_after")
    if not INSTALLED.exists():
        slot = next((r["sha256"] for r in plan["saved_files"] if r["path"] == "AutoSave-16/sav.dat"), None)
        build.write(INSTALLED, dict(base, schema="PTFR_INSTALLED_RAYMOND_BAR_REENTRY_V1", core_epoch="RAYMOND_BAR_REENTRY",
            recorded_utc=datetime.now(timezone.utc).isoformat(), predecessor_manifest=str(BASE), predecessor_manifest_sha256=BASE_SHA,
            core_manifest=str(CORE), core_manifest_sha256=CORE_SHA, core_files=plan["after"], changed_paths=list(CHANGED),
            archive_sha256=build.row(build.GAME,build.ARCHIVE)["sha256"], compile_assessment=str(COMPILE), compile_assessment_sha256=build.sha(COMPILE),
            asset_assessment=str(ASSETS), asset_assessment_sha256=build.sha(ASSETS), verification=str(PROOF), verification_sha256=PROOF_SHA,
            installation_plan=str(PLAN), installation_plan_sha256=digest, installation_receipt=str(RECEIPT), installation_receipt_sha256=build.sha(RECEIPT),
            rollback_backup=str(RECOVERY/"old"), rollback_verified=True, preferences_at_install=plan["preferences"],
            save_files_preserved=receipt["save_files_preserved"], autosave_16_sha256=slot, gameplay="PENDING_USER_RETEST"))
    result = build.read(INSTALLED)
    assert result["installation_receipt_sha256"] == build.sha(RECEIPT) and result["core_manifest_sha256"] == CORE_SHA
    print(receipt)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=("prepare","install","verify","recover"))
    parser.add_argument("--plan-sha")
    args = parser.parse_args()
    if args.action == "prepare":
        prepare()
    else:
        live(args.action, args.plan_sha)
