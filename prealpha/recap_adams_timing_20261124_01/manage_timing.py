"""Install, verify or recover the single reviewed recap archive."""
import argparse
from datetime import datetime, timezone
import json
from pathlib import Path
import shutil
import subprocess
import sys

from timing import BASE_SHA, DEPOT, HERE, PREVIOUS, WORK, require
from verify_timing import PACKAGE, QA
from build import ARCHIVE, EXE, EXE_SHA, GAME, read, row, safe, sha, verify_rows, write

sys.path.insert(0, str(PREVIOUS))
from install_camp import external
import deploy as transaction

transaction.CHANGED = (ARCHIVE,)
BASE = PREVIOUS / "installed_manifest.json"
DEPS = HERE.parent / "tower_startup_recap_20261119_01/installed_manifest.json"
FIXTURES = HERE / "rollback_fixtures.json"
PLAN = WORK / "installation_plan.json"
RECOVERY = WORK / "installation"
INSTALLED = HERE / "installed_manifest.json"
SAVES = Path(r"C:\Users\Ayong\Saved Games\CD Projekt Red\Cyberpunk 2077")
PWSH = Path(r"C:\Users\Ayong\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\powershell\pwsh.exe")
QA_SHA = "CDF0F5D81963D796D90E84C493C9AA8CF34F2F5B100DB84CAC66BB858C46694A"
DEPS_SHA = "9E3F58722FF81DCF2850F942A9F6A26F290123B6481F31DC4A6D5D7CCDDCED9C"


def candidate():
    require((sha(BASE), sha(DEPS), sha(QA)) == (BASE_SHA, DEPS_SHA, QA_SHA), "Candidate or manifest drift")
    prior, deps, qa = read(BASE), read(DEPS), read(QA)
    require((Path(prior["game_root"]), Path(prior["save_root"])) == (GAME, SAVES) and
            (Path(deps["game_root"]), Path(deps["save_root"])) == (GAME, SAVES), "Unexpected installation roots")
    before = prior["core_files"] + prior["recap_companion"]
    after = [row(PACKAGE, r["path"]) for r in before]
    require(len(prior["core_files"]) == 51 and len(prior["recap_companion"]) == 2 and
            len({r["path"] for r in before}) == 53 and qa["status"] == "PASS" and qa["baseline_manifest"] == BASE_SHA and
            [b for a,b in zip(before,after) if a != b] == qa["changed"] and
            [r["path"] for r in qa["changed"]] == [ARCHIVE], "Wrong managed change set")
    require(sha(safe(GAME, EXE)) == EXE_SHA, "Game executable changed")
    return before, after, deps


def live_providers(after):
    qa = read(QA)
    captured = WORK / "inputs/providers.json"
    require(sha(captured) == qa["provider_inventory_sha256"], "Original provider proof changed")
    expected = read(captured)
    if after:
        item, = (r for r in expected["members"] if r["depot"] == DEPOT)
        item["sha256"] = qa["packed"]["after"]
        item["bytes"] = (WORK / "package_01/packed.inkanim").stat().st_size
    check = subprocess.run([PWSH, "-NoProfile", "-File", HERE / "capture.ps1", "-CheckOnly"],
                           capture_output=True, check=True, timeout=120, encoding="utf-8",
                           creationflags=subprocess.CREATE_NO_WINDOW)
    require(json.loads(check.stdout) == expected, "Installed VO, scene or animation providers changed")
    return {"archives": expected["archives"], "matches": len(expected["members"]), "depot": DEPOT,
            "animation": next(r["sha256"] for r in expected["members"] if r["kind"] == "recap")}


def fixtures():
    before, after, _ = candidate()
    changed_before = [r for r in before if r["path"] == ARCHIVE]
    changed_after = [r for r in after if r["path"] == ARCHIVE]
    cases = ("install and restore", "interruption after replacement", "unknown target drift")
    for case in cases:
        root = WORK / "rollback_fixtures" / case
        root.mkdir(parents=True, exist_ok=False)
        game, saves, recovery = (root / p for p in ("game", "saves", "recovery"))
        target = safe(game, ARCHIVE)
        target.parent.mkdir(parents=True)
        shutil.copyfile(safe(PREVIOUS / "work/package_01/package", ARCHIVE), target)
        saves.mkdir()
        (saves / "sav.dat").write_bytes(b"fixture save")
        marker = "archive/pc/mod/other.archive.xl"
        safe(game, marker).write_bytes(b"fixture external file")
        local = dict(before=changed_before, after=changed_after, required_files=[row(game, marker)],
                     ifp_files=[], archivexl_files=[], preferences=[], saved_files=transaction.snapshot(saves),
                     archive_environment=transaction.archive_environment(game))
        guard = lambda: None
        interrupt = case == "interruption after replacement"
        try:
            transaction.install(local, game, saves, PACKAGE, recovery, guard, fail_after=1 if interrupt else None)
        except RuntimeError as err:
            require(interrupt and str(err) == "Fixture interruption after replacement 1", str(err))
        else:
            require(not interrupt, "Expected an injected failure")
            if case == "unknown target drift":
                target.write_bytes(b"independent fixture edit")
                try:
                    transaction.recover(local, game, saves, recovery, guard)
                except RuntimeError as err:
                    require("Unknown target drift" in str(err) and target.read_bytes() == b"independent fixture edit", str(err))
                else:
                    raise ValueError("Unknown archive was overwritten")
            else:
                transaction.recover(local, game, saves, recovery, guard)
        if case != "unknown target drift":
            verify_rows(game, changed_before)
        verify_rows(recovery / "old", changed_before)
        transaction.verify_protected(local, game, saves)
        require(not list(game.rglob(".ptfr_seat_*")), "Temporary archive left in fixture")
    write(FIXTURES, {"status": "PASS", "verification_sha256": QA_SHA, "cases": cases})
    print("Passed installation, interruption and rollback fixtures")


def proofs():
    files = (FIXTURES, HERE / "manage_timing.py", HERE / "capture.ps1", Path(transaction.__file__),
             Path(sys.modules[external.__module__].__file__))
    return {p.name: sha(p) for p in files}


def prepare():
    transaction.closed()
    before, after, deps = candidate()
    verify_rows(GAME, before)
    fx = read(FIXTURES)
    require(fx["status"] == "PASS" and fx["verification_sha256"] == QA_SHA and
            not any(p.exists() for p in (PLAN, RECOVERY, INSTALLED)), "Fresh verified installation required")
    fixed = {k: deps[k] for k in ("required_files", "archivexl_files", "ifp_files")}
    for files in fixed.values():
        verify_rows(GAME, files)
    state = dict(before=before, after=after, proofs=proofs(), baseline=BASE_SHA, providers=live_providers(False),
                 external=external(GAME, {r["path"] for r in before}), archive_environment=transaction.archive_environment(GAME),
                 preferences=[row(GAME, r["path"]) for r in deps["preferences_at_install"]], saved_files=transaction.snapshot(SAVES), **fixed)
    transaction.closed()
    write(PLAN, state)
    print(f"Verified installation plan {sha(PLAN)}")


def live(action, digest):
    transaction.closed()
    before, after, _ = candidate()
    require(len(digest) == 64 and sha(PLAN) == digest, "Incorrect installation plan")
    state = read(PLAN)
    require(state["before"] == before and state["after"] == after and state["proofs"] == proofs() and
            state["baseline"] == BASE_SHA, "Installation inputs changed")

    def check_external():
        require(external(GAME, {r["path"] for r in before}) == state["external"], "External mods changed")

    def check_after():
        result = live_providers(True)
        check_external()
        transaction.closed()
        return result

    if action == "recover":
        require(read(RECOVERY / "prepared.json")["paths"] == [ARCHIVE] and not (RECOVERY / "recovered.json").exists(),
                "File recovery unavailable")
        state["saved_files"] = transaction.snapshot(SAVES)
        state["preferences"] = [row(GAME, r["path"]) for r in state["preferences"]]
        transaction.recover(state, GAME, SAVES, RECOVERY, transaction.closed)
        write(RECOVERY / "recovered.json", {"status": "RESTORED_PREDECESSOR_VERIFIED"})
        return
    if action == "install":
        check_external()
        require(live_providers(False) == state["providers"], "Original provider drift")
        transaction.install(state, GAME, SAVES, PACKAGE, RECOVERY, transaction.closed, verify_after=check_after)
        print("Installed the verified archive with a predecessor backup")
        return
    verify_rows(GAME, after)
    transaction.verify_protected(state, GAME, SAVES)
    providers = check_after()
    backups = [r for r in before if r["path"] == ARCHIVE]
    verify_rows(RECOVERY / "old", backups)
    receipt = read(RECOVERY / "installed.json")
    require(receipt["status"] == "INSTALLED_VERIFIED" and receipt["changed_paths"] == [ARCHIVE], "Wrong installation receipt")
    if not INSTALLED.exists():
        prior = read(BASE)
        by_path = {r["path"]: r for r in after}
        write(INSTALLED, dict(status="INSTALLED_VERIFIED", recorded_utc=datetime.now(timezone.utc).isoformat(),
              game_root=str(GAME), save_root=str(SAVES), predecessor_manifest=str(BASE), predecessor_manifest_sha256=BASE_SHA,
              core_files=[by_path[r["path"]] for r in prior["core_files"]], recap_companion=[by_path[r["path"]] for r in prior["recap_companion"]],
              changed_paths=[ARCHIVE], plan_sha256=digest, verification_sha256=QA_SHA, providers=providers,
              installation_receipt=str(RECOVERY / "installed.json"), receipt_sha256=sha(RECOVERY / "installed.json"),
              rollback_backup=str(RECOVERY / "old"), verified_backups=backups, protected_files=receipt["protected_files"],
              save_files_preserved=len(state["saved_files"]), external_mod_files_preserved=len(state["external"]),
              gameplay="PENDING", game_launches=0, save_writes=0))
    final = read(INSTALLED)
    require(final["plan_sha256"] == digest and final["receipt_sha256"] == sha(RECOVERY / "installed.json"), "Receipt drift")
    print(f"Independent readback verified {len(after)} managed files, {len(state['external'])} external mod files, "
          f"{len(state['saved_files'])} save files and the rollback backup")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=("fixtures", "prepare", "install", "verify", "recover"))
    parser.add_argument("--plan-sha", default="")
    args = parser.parse_args()
    if args.action == "fixtures":
        fixtures()
    elif args.action == "prepare":
        prepare()
    else:
        live(args.action, args.plan_sha)
