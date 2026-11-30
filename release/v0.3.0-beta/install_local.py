"""Apply the checked beta payload to the existing Raymond installation."""
import argparse
from datetime import datetime, timezone
import json
import shutil
import zipfile
from pathlib import Path

from build_beta import BASE_SHA, HERE, INSTALLED as BASE, OUTPUT, S23, VERSION, ZIP_NAME, build, inputs, prior
import deploy as tx
import fixtures

PROOF = OUTPUT / "package-verification.json"
PROOF_SHA = "69F8F40B823975998BFAD4F66746B0CA52990C9CC3615D5776016E81E80917FA"
PACKAGE = OUTPUT / "qualification/core"
OUT = OUTPUT / "deployment_02"
CORE = OUT / "core_manifest.json"
COMPILE = OUT / "compile/assessment.json"
PLAN = OUT / "install_plan.json"
CASES = OUT / "fixture_results.json"
RECOVERY = OUT / "recovery"
RECEIPT = RECOVERY / "installed.json"
INSTALLED = HERE / "installed_manifest.json"
CHANGED = (S23,)
tx.CHANGED = CHANGED


def payload():
    base = prior.read_json(BASE, BASE_SHA)
    proof = prior.read_json(PROOF, PROOF_SHA)
    zip_path = OUTPUT / ZIP_NAME
    prior.require(proof["status"] == proof["release_compile"]["status"] == "PASS" and
                  proof["installed_baseline_sha256"] == BASE_SHA and proof["changed_core_paths"] == list(CHANGED) and
                  prior.file_sha(zip_path) == proof["zip_sha256"], "Package proof changed")
    prior.require((base["game_root"], base["save_root"]) == (str(build.GAME), str(tx.SAVES)) and
                  build.sha(build.safe(build.GAME, build.EXE)) == build.EXE_SHA, "Unexpected game installation")
    with zipfile.ZipFile(zip_path) as source:
        manifest = json.loads(source.read("readme/FILES.json"))
        after = manifest["files"]
        before = base["core_files"]
        prior.require(manifest["release"] == VERSION and len(before) == len(after) == 51 and
                      [r["path"] for r in before] == [r["path"] for r in after] and
                      [o["path"] for o, n in zip(before, after) if o != n] == list(CHANGED),
                      "Unexpected scope of beta replacement")
        for row in after:
            prior.checked_payload(source.read(row["path"]), row)
    build.verify_rows(PACKAGE, after)
    return base, after


def test_recovery():
    for name, fail_after in (("round_trip", None), ("interrupted_replacement", 1)):
        root = OUT / "deployment_fixtures" / name
        game, saves, recovery = (root / part for part in ("game", "saves", "recovery"))
        target = build.safe(game, S23)
        target.parent.mkdir(parents=True, exist_ok=False)
        shutil.copyfile(build.safe(build.GAME, S23), target)
        external = game / "archive/pc/mod/external.archive"
        external.parent.mkdir(parents=True, exist_ok=False)
        external.write_bytes(b"protected archive fixture")
        saves.mkdir()
        (saves / "test.sav").write_bytes(b"protected save fixture")
        plan = dict(before=[build.row(game, S23)], after=[build.row(PACKAGE, S23)], required_files=[],
                    archivexl_files=[], ifp_files=[], preferences=[], archive_environment=tx.archive_environment(game),
                    saved_files=tx.snapshot(saves))
        try:
            tx.install(plan, game, saves, PACKAGE, recovery, fixtures.allow_fixture, fail_after=fail_after)
        except RuntimeError as error:
            if fail_after is None or str(error) != "Fixture interruption after replacement 1":
                raise
            prior.require(build.read(recovery / "recovered.json")["status"] == "RESTORED_PREDECESSOR_VERIFIED",
                          "Fixture did not recover")
        else:
            prior.require(fail_after is None, "Interruption fixture did not run")
            tx.recover(plan, game, saves, recovery, fixtures.allow_fixture)
        build.verify_rows(game, plan["before"])
        tx.verify_protected(plan, game, saves)
        prior.require(not list(game.rglob(".ptfr_seat_*")), "Fixture left a staged file")
    build.write(CASES, {"status": "PASS", "cases": ["round_trip", "interrupted_replacement"]})


def prepare():
    tx.closed()
    base, _, _, _, _ = inputs()
    _, after = payload()
    previous_plan = prior.read_json(Path(base["installation_plan"]), base["installation_plan_sha256"])
    environment = tx.archive_environment(build.GAME)
    prior.require(environment == previous_plan["archive_environment"], "Archive or XL provider inventory changed")
    build.plain(OUT)
    OUT.mkdir(exist_ok=False)
    build.REDS = S23
    compiler = build.compile_overlay(build.safe(PACKAGE, S23), COMPILE.parent)
    test_recovery()
    build.write(CORE, {"status": "STAGED_OFFLINE", "release": VERSION, "baseline_sha256": BASE_SHA,
                       "core_files": after, "changed_paths": list(CHANGED), "package_proof_sha256": PROOF_SHA,
                       "compile_assessment_sha256": build.sha(COMPILE)})
    plan = {"paths": list(CHANGED), "before": base["core_files"], "after": after,
            "baseline_sha256": BASE_SHA, "core_sha256": build.sha(CORE), "fixture_sha256": build.sha(CASES),
            "game_root": str(build.GAME), "save_root": str(tx.SAVES), "package_root": str(PACKAGE),
            "required_files": base["required_files"], "archivexl_files": base["archivexl_files"], "ifp_files": base["ifp_files"],
            "preferences": [build.row(build.GAME, r["path"]) for r in base["preferences_at_install"]],
            "archive_environment": environment, "saved_files": tx.snapshot(tx.SAVES)}
    tx.verify_protected(plan, build.GAME, tx.SAVES)
    tx.compare_sources(compiler, "source_before")
    build.write(PLAN, plan)
    print(f"Plan {build.sha(PLAN)} | {len(plan['saved_files'])} save files | two recovery fixtures passed")


def apply(action, digest):
    tx.closed()
    base, after = payload()
    plan = prior.read_json(PLAN, digest)
    core = prior.read_json(CORE, plan["core_sha256"])
    compiler = prior.read_json(COMPILE, core["compile_assessment_sha256"])
    cases = prior.read_json(CASES, plan["fixture_sha256"])
    prior.require(plan["baseline_sha256"] == core["baseline_sha256"] == BASE_SHA and
                  (plan["game_root"], plan["save_root"], plan["package_root"]) == (str(build.GAME), str(tx.SAVES), str(PACKAGE)) and
                  plan["paths"] == core["changed_paths"] == list(CHANGED) and plan["before"] == base["core_files"] and
                  plan["after"] == core["core_files"] == after and cases["status"] == compiler["status"] == "PASS" and
                  compiler["changed_sources"] == list(CHANGED) and
                  compiler["source_after"][S23] == build.row(PACKAGE, S23)["sha256"], "Install plan no longer matches package")
    if action == "install":
        prior.require(not INSTALLED.exists() and not RECOVERY.exists(), "Install already started")
        tx.compare_sources(compiler, "source_before")
        tx.install(plan, build.GAME, tx.SAVES, PACKAGE, RECOVERY, tx.closed,
                   verify_after=lambda: tx.compare_sources(compiler, "source_after"))
    receipt = build.read(RECEIPT)
    prior.require(receipt["status"] == "INSTALLED_VERIFIED" and receipt["changed_paths"] == list(CHANGED),
                  "Missing verified installation receipt")
    build.verify_rows(build.GAME, after)
    build.verify_rows(RECOVERY / "old", [r for r in plan["before"] if r["path"] in CHANGED])
    tx.verify_protected(plan, build.GAME, tx.SAVES)
    tx.compare_sources(compiler, "source_after")
    if not INSTALLED.exists():
        saved = {r["path"]: r["sha256"] for r in plan["saved_files"]}
        build.write(INSTALLED, dict(base, schema="PTFR_INSTALLED_OPEN_BETA_030", core_epoch="OPEN_BETA_030",
            release=VERSION, recorded_utc=datetime.now(timezone.utc).isoformat(),
            predecessor_manifest=str(BASE), predecessor_manifest_sha256=BASE_SHA, changed_paths=list(CHANGED),
            core_manifest=str(CORE), core_manifest_sha256=plan["core_sha256"], core_files=after,
            compile_assessment=str(COMPILE), compile_assessment_sha256=build.sha(COMPILE),
            verification=str(PROOF), verification_sha256=PROOF_SHA, installation_plan=str(PLAN), installation_plan_sha256=digest,
            installation_receipt=str(RECEIPT), installation_receipt_sha256=build.sha(RECEIPT),
            rollback_backup=str(RECOVERY / "old"), rollback_verified=True, preferences_at_install=plan["preferences"],
            save_files_preserved=receipt["save_files_preserved"], autosave_2_sha256=saved.get("AutoSave-2/sav.dat"),
            autosave_16_sha256=saved.get("AutoSave-16/sav.dat"), gameplay="PROPHET_MARKER_PENDING_USER_RETEST"))
    installed = build.read(INSTALLED)
    prior.require(installed["installation_receipt_sha256"] == build.sha(RECEIPT) and
                  installed["core_manifest_sha256"] == plan["core_sha256"], "Installed manifest mismatch")
    print(receipt)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=("prepare", "install", "verify"))
    parser.add_argument("--plan-sha")
    args = parser.parse_args()
    if args.action == "prepare":
        prepare()
    else:
        if not args.plan_sha:
            parser.error("--plan-sha is required")
        apply(args.action, args.plan_sha)
