"""Stage, install or recover the verified villa lip-sync archive with the game closed."""

import argparse
from datetime import datetime, timezone
import json
from pathlib import Path
import shutil
import subprocess
import sys

from verify_bindings import BASE, BASE_SHA, HERE, INPUTS, PACK, PACKAGE, PREVIOUS, QA, WORK, require
from build import ARCHIVE, EXE, EXE_SHA, GAME, read, row, safe, sha, verify_rows, write

sys.path.insert(0, str(HERE.parent / "nomad_camp_20261123_01"))
from install_camp import external
import deploy as transaction

transaction.CHANGED = (ARCHIVE,)
SAVES = Path(r"C:\Users\Ayong\Saved Games\CD Projekt Red\Cyberpunk 2077")
PWSH = Path(r"C:\Users\Ayong\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\powershell\pwsh.exe")
DEPS = HERE.parent / "tower_startup_recap_20261119_01/installed_manifest.json"
DEPS_SHA = "9E3F58722FF81DCF2850F942A9F6A26F290123B6481F31DC4A6D5D7CCDDCED9C"
PLAN = WORK / "installation_plan.json"
RECOVERY = WORK / "installation"
FIXTURES = HERE / "rollback_fixtures.json"
INSTALLED = HERE / "installed_manifest.json"


def candidate():
    require(sha(BASE) == BASE_SHA and sha(DEPS) == DEPS_SHA, "Baseline or dependency manifest changed")
    prior, deps, qa = read(BASE), read(DEPS), read(QA)
    for manifest in (prior, deps):
        require((Path(manifest["game_root"]), Path(manifest["save_root"])) == (GAME, SAVES), "Installation roots changed")
    before = prior["core_files"] + prior["recap_companion"]
    after = [row(PACKAGE, r["path"]) for r in before]
    changed = [r for original, r in zip(before, after) if original != r]
    require(qa["status"] == "PASS" and qa["baseline_manifest"] == BASE_SHA and qa["changed"] == changed
            and len(before) == len({r["path"] for r in before}) == 53 and [r["path"] for r in changed] == [ARCHIVE]
            and qa["player_slot"] == 0 and qa["captured_slots"] == 1 and qa["findings_sha256"] == sha(HERE / "findings.json") and qa["packed"] == read(PACK / "readback.json")
            and (qa["packed"]["members"], qa["packed"]["unchanged_members"]) == (1780, 1779)
            and qa["packed"]["archive"] == changed[0]["sha256"] and sha(safe(GAME, EXE)) == EXE_SHA,
            "Unexpected candidate or game version")
    return before, after, deps


def providers(*, installed):
    qa = read(QA)
    source = INPUTS / "providers.json"
    require(sha(source) == qa["provider_inventory_sha256"], "Captured providers changed")
    expected = read(source)
    if installed:
        for member in expected["members"]:
            if member["alias"] == "kerry":
                member["sha256"] = qa["packed"]["changes"][member["alias"]]["after"]
    command = [PWSH, "-NoProfile", "-File", HERE / "providers.ps1", "-CheckOnly"]
    run = subprocess.run(command, capture_output=True, encoding="utf-8", timeout=120, check=True,
                         creationflags=subprocess.CREATE_NO_WINDOW)
    require(json.loads(run.stdout) == expected, "Villa, controller, mirror or rental providers changed")
    return {"archives": expected["archives"], "provider_matches": len(expected["members"]),
            "scenes": {r["alias"]: r["sha256"] for r in expected["members"] if r["alias"] == "kerry"}}


def fixture():
    before, after, _ = candidate()
    cases = ("install and rollback", "interruption after replacement", "unknown target drift")
    for case in cases:
        parent = WORK / "fixtures" / case
        parent.mkdir(parents=True, exist_ok=False)
        game, saves, recovery = (parent / p for p in ("game", "saves", "recovery"))
        current = safe(game, ARCHIVE)
        current.parent.mkdir(parents=True)
        shutil.copyfile(safe(PREVIOUS / "work/package_01/package", ARCHIVE), current)
        saves.mkdir()
        (saves / "sav.dat").write_bytes(b"existing save")
        other = "archive/pc/mod/unrelated.archive.xl"
        safe(game, other).write_bytes(b"existing external mod")
        plan = dict(before=[r for r in before if r["path"] == ARCHIVE], after=[r for r in after if r["path"] == ARCHIVE],
                    required_files=[row(game, other)], ifp_files=[], archivexl_files=[], preferences=[],
                    saved_files=transaction.snapshot(saves), archive_environment=transaction.archive_environment(game))
        guard = lambda: None
        interrupt = case == "interruption after replacement"
        try:
            transaction.install(plan, game, saves, PACKAGE, recovery, guard, fail_after=1 if interrupt else None)
        except RuntimeError as error:
            require(interrupt and str(error) == "Fixture interruption after replacement 1", str(error))
        else:
            require(not interrupt, "Expected interruption")
            if case == "unknown target drift":
                current.write_bytes(b"independent edit")
                try:
                    transaction.recover(plan, game, saves, recovery, guard)
                except RuntimeError as error:
                    require("Unknown target drift" in str(error) and current.read_bytes() == b"independent edit", str(error))
                else:
                    raise RuntimeError("Unexpected recovery over drift")
            else:
                transaction.recover(plan, game, saves, recovery, guard)
        if case != "unknown target drift":
            verify_rows(game, plan["before"])
        verify_rows(recovery / "old", plan["before"])
        transaction.verify_protected(plan, game, saves)
        require(not list(game.rglob(".ptfr_seat_*")), "Temporary file left in fixture")
    write(FIXTURES, {"status": "PASS", "verification_sha256": sha(QA), "cases": cases})
    print("Installation, interruption and rollback fixtures passed.")


def proofs():
    files = [QA, FIXTURES, HERE / "manage.py", HERE / "verify_bindings.py", HERE / "probe_case.py",
             HERE / "capture_case.py", HERE / "findings.json", HERE / "build.ps1", HERE / "inputs.ps1", HERE / "providers.ps1",
             PREVIOUS / "verify_villa.py", PREVIOUS / "trace.py", Path(transaction.__file__), Path(sys.modules[external.__module__].__file__)]
    return {p.name: sha(p) for p in files}


def prepare():
    transaction.closed()
    before, after, deps = candidate()
    verify_rows(GAME, before)
    fx = read(FIXTURES)
    require(fx["status"] == "PASS" and fx["verification_sha256"] == sha(QA), "Recovery fixtures do not match")
    require(not any(p.exists() for p in (PLAN, RECOVERY, INSTALLED)), "Fresh plan required")
    fixed = {k: deps[k] for k in ("required_files", "archivexl_files", "ifp_files")}
    for rows in fixed.values():
        verify_rows(GAME, rows)
    plan = dict(baseline=BASE_SHA, before=before, after=after, proofs=proofs(), providers=providers(installed=False),
                archive_environment=transaction.archive_environment(GAME), external=external(GAME, {r["path"] for r in before}),
                preferences=[row(GAME, r["path"]) for r in deps["preferences_at_install"]],
                saved_files=transaction.snapshot(SAVES), **fixed)
    transaction.closed()
    write(PLAN, plan)
    print(f"Prepared closed-game installation {sha(PLAN)}")


def live(action, plan_sha):
    transaction.closed()
    require(len(plan_sha) == 64 and sha(PLAN) == plan_sha, "Plan digest mismatch")
    before, after, _ = candidate()
    plan = read(PLAN)
    require(plan["baseline"] == BASE_SHA and plan["before"] == before and plan["after"] == after and plan["proofs"] == proofs(),
            "The approved installation inputs changed")
    managed = {r["path"] for r in before}

    def check_external():
        require(external(GAME, managed) == plan["external"], "External mod drift")

    def check_installed():
        check_external()
        result = providers(installed=True)
        transaction.closed()
        return result

    if action == "recover":
        require(read(RECOVERY / "prepared.json")["paths"] == [ARCHIVE] and not (RECOVERY / "recovered.json").exists(), "No recovery pending")
        plan["saved_files"] = transaction.snapshot(SAVES)
        plan["preferences"] = [row(GAME, r["path"]) for r in plan["preferences"]]
        transaction.recover(plan, GAME, SAVES, RECOVERY, transaction.closed)
        write(RECOVERY / "recovered.json", {"status": "RESTORED_PREDECESSOR_VERIFIED"})
        return
    if action == "install":
        check_external()
        require(providers(installed=False) == plan["providers"], "Predecessor provider drift")
        transaction.install(plan, GAME, SAVES, PACKAGE, RECOVERY, transaction.closed, verify_after=check_installed)
        print("Installed and verified the combined archive.")
        return
    verify_rows(GAME, after)
    transaction.verify_protected(plan, GAME, SAVES)
    result = check_installed()
    backup = [r for r in before if r["path"] == ARCHIVE]
    verify_rows(RECOVERY / "old", backup)
    receipt = read(RECOVERY / "installed.json")
    require(receipt["status"] == "INSTALLED_VERIFIED" and receipt["changed_paths"] == [ARCHIVE], "Unexpected installation receipt")
    if not INSTALLED.exists():
        prior, rows = read(BASE), {r["path"]: r for r in after}
        write(INSTALLED, dict(status="INSTALLED_VERIFIED", recorded_utc=datetime.now(timezone.utc).isoformat(),
              game_root=str(GAME), save_root=str(SAVES), predecessor_manifest=str(BASE), predecessor_manifest_sha256=BASE_SHA,
              core_files=[rows[r["path"]] for r in prior["core_files"]], recap_companion=[rows[r["path"]] for r in prior["recap_companion"]],
              changed_paths=[ARCHIVE], plan_sha256=plan_sha, verification_sha256=sha(QA), providers=result,
              installation_receipt=str(RECOVERY / "installed.json"), receipt_sha256=sha(RECOVERY / "installed.json"),
              rollback_backup=str(RECOVERY / "old"), verified_backups=backup, protected_files=receipt["protected_files"],
              save_files_preserved=len(plan["saved_files"]), external_mod_files_preserved=len(plan["external"]),
              gameplay="PENDING", game_launches=0, save_writes=0))
    final = read(INSTALLED)
    require(final["receipt_sha256"] == sha(RECOVERY / "installed.json") and final["plan_sha256"] == plan_sha, "Receipt drift")
    print(f"Readback verified {len(after)} managed files, {len(plan['external'])} external files, {len(plan['saved_files'])} save files and the backup.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=("fixtures", "prepare", "install", "verify", "recover"))
    parser.add_argument("--plan-sha", default="")
    args = parser.parse_args()
    if args.action == "fixtures":
        fixture()
    elif args.action == "prepare":
        prepare()
    else:
        live(args.action, args.plan_sha)
