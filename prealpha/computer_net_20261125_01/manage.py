"""Install or restore the checked Net tab lookup with the game and launcher closed."""
import argparse
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import shutil
import stat
import subprocess
import sys

from stage import (ARCHIVE, BASE, BASE_SHA, COMPILE, EXE, EXE_SHA, GAME, HERE, PACKAGE, PREV_PACKAGE, QA,
                   SCRIPT, WORK, read, require, row, safe, sha, verify_rows, write)
from dependencies import ENVIRONMENT, PREVIOUS_DEPS, PREVIOUS_SHA
import deploy as transaction
sys.path.append(str(HERE.parent / "kerry_driveway_20261120_01"))
from manage_test import external_mod_files

transaction.CHANGED = (SCRIPT,)
SAVES = Path(r"C:\Users\Ayong\Saved Games\CD Projekt Red\Cyberpunk 2077")
PWSH = Path(r"C:\Users\Ayong\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\powershell\pwsh.exe")
PLAN = WORK / "installation_plan.json"
RECOVERY = WORK / "installation"
INSTALLED = HERE / "installed_manifest.json"
FIXTURES = HERE / "rollback_fixtures.json"
PROVIDERS = WORK / "providers_02/providers.json"
COMPILE_PROOF = COMPILE / "assessment.json"


def candidate():
    require(sha(BASE) == BASE_SHA and sha(PREVIOUS_DEPS) == PREVIOUS_SHA and sha(safe(GAME, EXE)) == EXE_SHA, "Changed pinned inputs")
    prior, deps, qa = read(BASE), read(ENVIRONMENT), read(QA)
    for manifest in (prior, deps):
        require((Path(manifest["game_root"]), Path(manifest["save_root"])) == (GAME, SAVES), "Installation roots changed")
    before = prior["core_files"] + prior["recap_companion"]
    after = [row(PACKAGE, r["path"]) for r in before]
    changed = [a for b, a in zip(before, after, strict=True) if a != b]
    require(qa["status"] == "PASS" and qa["baseline_manifest"] == BASE_SHA and qa["changed"] == changed and
            len(before) == len({r["path"] for r in before}) == 53 and [r["path"] for r in changed] == [SCRIPT] and
            {r["path"] for r in after} == {f.relative_to(PACKAGE).as_posix() for f in PACKAGE.rglob("*") if f.is_file()}
            and qa["archive"] == sha(safe(PACKAGE, ARCHIVE)) and qa["compile_proof"] == sha(COMPILE_PROOF)
            and qa["compiled_readback"] == sha(COMPILE / "compiled.script") and qa["compiled_sources"] == deps["registered_sources"]
            and deps["previous_manifest_sha256"] == PREVIOUS_SHA
            and qa["provider_readback"] == sha(PROVIDERS), "Unverified candidate")
    return before, after, deps


def sources(which):
    # The registry log may be renewed by another game session with the same inputs.
    from build import compiler_sources
    proof = read(COMPILE_PROOF)
    live = compiler_sources()
    require({name: sha(p) for name, p in live.items()} == proof[which], "Active compiler source drift")
    registry = safe(GAME, "r6/logs/redscript_rCURRENT.log")
    lines = registry.read_text(encoding="utf-8-sig").splitlines()
    names = [Path(line.strip()) for line in lines if line.strip().lower().endswith(".reds")]
    resolved = {p if p.is_absolute() else GAME / "r6/scripts" / p for p in names}
    require(resolved == set(live.values()) and any("Compilation complete" in line for line in lines),
            "Active script registry changed")
    for name, digest in proof["auxiliary_inputs"].items():
        file = Path(name)
        if file != registry:
            require(sha(safe(GAME, file.relative_to(GAME).as_posix())) == digest, "Compiler or base cache drift")


def providers():
    result = subprocess.run([PWSH, "-NoProfile", "-File", HERE / "capture.ps1", "-CheckOnly"],
                            capture_output=True, encoding="utf-8", timeout=120, check=True, creationflags=subprocess.CREATE_NO_WINDOW)
    require(json.loads(result.stdout) == read(PROVIDERS), "Current Net page providers differ from the offline checks")


def external(managed):
    rows = [r for r in external_mod_files(GAME) if r["path"] not in managed]
    for root in ("r6/scripts", "r6/tweaks", "bin/x64/plugins", "red4ext/plugins"):
        for folder, directories, files in os.walk(safe(GAME, root), followlinks=False):
            for name in directories[:] + files:
                path = Path(folder) / name
                relative = path.relative_to(GAME).as_posix()
                info = path.lstat()
                if info.st_file_attributes & stat.FILE_ATTRIBUTE_REPARSE_POINT:
                    require(relative not in managed, "Linked managed path")
                    rows.append(dict(path=relative, reparse_tag=info.st_reparse_tag, link=os.readlink(path)))
                    if name in directories:
                        directories.remove(name)
                elif name in files and relative not in managed:
                    rows.append(row(GAME, relative))
    return sorted(rows, key=lambda r: r["path"])


def fixture():
    before, after, _ = candidate()
    cases = ("install and rollback", "interrupted replacement", "unrelated edit at target")
    for case in cases:
        parent = WORK / "fixtures" / case
        parent.mkdir(parents=True, exist_ok=False)
        game, saves, backup = [parent / n for n in ("game", "saves", "backup")]
        target = safe(game, SCRIPT)
        target.parent.mkdir(parents=True)
        shutil.copyfile(safe(PREV_PACKAGE, SCRIPT), target)
        saves.mkdir()
        (saves / "sav.dat").write_bytes(b"existing save")
        other = "archive/pc/mod/unrelated.archive.xl"
        safe(game, other).parent.mkdir(parents=True)
        safe(game, other).write_bytes(b"existing extra mod")
        plan = dict(before=[r for r in before if r["path"] == SCRIPT], after=[r for r in after if r["path"] == SCRIPT],
                    required_files=[row(game, other)], ifp_files=[], archivexl_files=[], preferences=[],
                    saved_files=transaction.snapshot(saves), archive_environment=transaction.archive_environment(game))
        guard = lambda: None
        if case == "interrupted replacement":
            try:
                transaction.install(plan, game, saves, PACKAGE, backup, guard, fail_after=1)
            except RuntimeError as exc:
                require(str(exc) == "Fixture interruption after replacement 1", str(exc))
            else:
                raise RuntimeError("Interruption missing")
        else:
            transaction.install(plan, game, saves, PACKAGE, backup, guard)
            if case == "unrelated edit at target":
                target.write_bytes(b"independent edit")
                try:
                    transaction.recover(plan, game, saves, backup, guard)
                except RuntimeError as exc:
                    require("Unknown target drift" in str(exc) and target.read_bytes() == b"independent edit", str(exc))
                else:
                    raise RuntimeError("Recovery overwrote an independent edit")
            else:
                transaction.recover(plan, game, saves, backup, guard)
        if case != "unrelated edit at target":
            verify_rows(game, plan["before"])
        verify_rows(backup / "old", plan["before"])
        transaction.verify_protected(plan, game, saves)
        require(not list(game.rglob(".ptfr_seat_*")), "Residual transaction file")
    write(FIXTURES, dict(status="PASS", verification_sha256=sha(QA), cases=cases))
    print("All three installation and recovery fixtures passed.")


def proofs():
    local = ("manage.py", "stage.py", "verify.py", "dependencies.py", "read_save.ps1", "capture.ps1",
             "browser.reds", "directory_gate.reds", "verification.json", "rollback_fixtures.json", "work/dependencies.json")
    shared = ("build", "deploy", "manage_test")
    return {p.name: sha(p) for p in [*(HERE / f for f in local), *(Path(sys.modules[m].__file__) for m in shared)]}


def prepare():
    transaction.closed()
    before, after, deps = candidate()
    verify_rows(GAME, before)
    require(read(FIXTURES)["verification_sha256"] == sha(QA) and read(FIXTURES)["status"] == "PASS"
            and not any(p.exists() for p in (PLAN, RECOVERY, INSTALLED)), "Unverified fixtures or plan already exists")
    fixed = {k: deps[k] for k in ("required_files", "archivexl_files", "ifp_files")}
    for rows in fixed.values():
        verify_rows(GAME, rows)
    sources("source_before")
    providers()
    plan = dict(baseline=BASE_SHA, before=before, after=after, proofs=proofs(),
                archive_environment=transaction.archive_environment(GAME), external=external({r["path"] for r in before}),
                preferences=[row(GAME, r["path"]) for r in deps["preferences_at_install"]],
                saved_files=transaction.snapshot(SAVES), **fixed)
    transaction.closed()
    write(PLAN, plan)
    print(f"Prepared closed-game plan {sha(PLAN)}")


def live(action, digest):
    transaction.closed()
    require(len(digest) == 64 and sha(PLAN) == digest, "Wrong plan digest")
    before, after, _ = candidate()
    plan = read(PLAN)
    require(plan["baseline"] == BASE_SHA and plan["before"] == before and plan["after"] == after and plan["proofs"] == proofs(),
            "Installation inputs changed")
    managed = {r["path"] for r in before}

    def environment(which):
        sources(which)
        providers()
        require(external(managed) == plan["external"], "External mod inventory changed")
        transaction.closed()

    if action == "recover":
        require(read(RECOVERY / "prepared.json")["paths"] == [SCRIPT] and not (RECOVERY / "recovered.json").exists(), "No pending recovery")
        plan["saved_files"] = transaction.snapshot(SAVES)
        plan["preferences"] = [row(GAME, r["path"]) for r in plan["preferences"]]
        transaction.recover(plan, GAME, SAVES, RECOVERY, transaction.closed)
        write(RECOVERY / "recovered.json", dict(status="RESTORED_PREDECESSOR_VERIFIED"))
        return
    if action == "install":
        environment("source_before")
        transaction.install(plan, GAME, SAVES, PACKAGE, RECOVERY, transaction.closed,
                            verify_after=lambda: environment("source_after"))
        print("Installed and verified the Net tab fix.")
        return
    verify_rows(GAME, after)
    transaction.verify_protected(plan, GAME, SAVES)
    environment("source_after")
    old = [r for r in before if r["path"] == SCRIPT]
    verify_rows(RECOVERY / "old", old)
    receipt = read(RECOVERY / "installed.json")
    require(receipt["status"] == "INSTALLED_VERIFIED" and receipt["changed_paths"] == [SCRIPT], "Invalid transaction receipt")
    if not INSTALLED.exists():
        prior, qa, rows = read(BASE), read(QA), {r["path"]: r for r in after}
        write(INSTALLED, dict(status="INSTALLED_VERIFIED", recorded_utc=datetime.now(timezone.utc).isoformat(),
              game_root=str(GAME), save_root=str(SAVES), predecessor_manifest=str(BASE), predecessor_manifest_sha256=BASE_SHA,
              core_files=[rows[r["path"]] for r in prior["core_files"]], recap_companion=[rows[r["path"]] for r in prior["recap_companion"]],
              changed_paths=[SCRIPT], archive_source=qa["archive_source"], archive_sha256=qa["archive"],
              plan_sha256=digest, verification_sha256=sha(QA), compile_proof=sha(COMPILE_PROOF),
              installation_receipt=str(RECOVERY / "installed.json"), receipt_sha256=sha(RECOVERY / "installed.json"),
              rollback_backup=str(RECOVERY / "old"), verified_backups=old, protected_files=receipt["protected_files"],
              save_files_preserved=len(plan["saved_files"]), external_mod_files_preserved=len(plan["external"]),
              dependency_inventory=str(ENVIRONMENT), dependency_inventory_sha256=sha(ENVIRONMENT),
              game_launches=0, save_writes=0, gameplay="PENDING"))
    recorded = read(INSTALLED)
    require(recorded["receipt_sha256"] == sha(RECOVERY / "installed.json") and recorded["plan_sha256"] == digest, "Receipt drift")
    print(f"Verified {len(after)} managed files, {len(plan['external'])} external files, {len(plan['saved_files'])} saves/files and the rollback copy.")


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
