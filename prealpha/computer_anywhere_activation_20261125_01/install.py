"""Publish the optional two-file add-on. All game writes use exclusive new paths."""
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
from uuid import uuid4

HERE = Path(__file__).resolve().parent
WORK = HERE / "work"
NET = HERE.parent / "computer_net_20261125_01"
sys.path.insert(0, str(NET))
from manage import PWSH, SAVES, external
from build import GAME, plain, read, row, safe, sha, verify_rows, write
from deploy import closed, snapshot

ARCHIVE = "archive/pc/mod/PTFR_ComputerAnywhere_Compat.archive"
PATHS = (ARCHIVE, ARCHIVE + ".xl")
QA = HERE / "verification.json"
FIXTURES = HERE / "rollback_fixtures.json"
RECEIPT = HERE / "installed.json"
RECOVERY = WORK / "installation"


def require(value, message):
    if not value:
        raise RuntimeError(message)


def candidate():
    require(sha(NET / "installed_manifest.json") == "3E5E4CFFF98126BBAD2C4AAA09D7FA201C156E183C9DFD850EBF9F184CF93156", "Tower manifest changed")
    author_receipt = HERE.parent / "computer_anywhere_20261125_01/installed.json"
    require(sha(author_receipt) == "679D7B1892DC918DF1C484DEA4DFF44B5062A277BE0CBF13A0DD8ADE952E7EAA", "Different external installation")
    tower, mods, proof = read(NET / "installed_manifest.json"), read(author_receipt), read(QA)
    require(Path(tower["game_root"]) == Path(mods["game_root"]) == GAME and Path(tower["save_root"]) == SAVES, "Installation root mismatch")
    selected = (WORK / "selected_build.txt").read_text().strip()
    require(proof["status"] == "PASS" and selected == proof["build"] and proof["saved_evidence_sha256"] == sha(WORK / "saved.json"), "Incomplete QA")
    payload = safe(WORK, selected + "/payload")
    rows = proof["package"]
    require(tuple(r["path"] for r in rows) == PATHS and {f.relative_to(payload).as_posix() for f in payload.rglob("*") if f.is_file()} == set(PATHS), "Unexpected candidate files")
    verify_rows(payload, rows)
    managed = tower["core_files"] + tower["recap_companion"]
    deps = mods["files"] + [r for r in mods["dependencies"] if r["path"].startswith(("archive/pc/mod/", "red4ext/"))]
    require(len(managed) == 53 and len(mods["files"]) == 8, "Different baseline")
    verify_rows(GAME, managed + deps)
    return payload, rows, managed, deps


def providers(installed):
    args = [PWSH, "-NoProfile", "-File", HERE / "providers.ps1"]
    if installed:
        args.append("-Installed")
    result = subprocess.run(args, capture_output=True, text=True, encoding="utf-8", errors="replace",
                            creationflags=subprocess.CREATE_NO_WINDOW, timeout=180)
    require(result.returncode == 0, result.stderr or result.stdout)
    return json.loads(result.stdout)


def identity(path):
    stat = path.stat()
    require(stat.st_ino != 0, "File identity unavailable")
    return [stat.st_dev, stat.st_ino]


def publish(game, payload, rows, journal, guard, *, interrupt_after=0):
    require(sys.platform == "win32", "Requires Windows no-overwrite rename")
    guard()
    require(all(not os.path.lexists(safe(game, r["path"])) for r in rows), "An add-on path already exists")
    for i, r in enumerate(rows, 1):
        dest = safe(game, r["path"])
        tmp = safe(game, f"archive/pc/mod/.ptfr-tablet-{uuid4().hex}.tmp")
        guard()
        with tmp.open("xb") as target:
            intent = dict(path=r["path"], temporary=tmp.relative_to(game).as_posix(), identity=identity(tmp), sha256=r["sha256"])
            try:
                write(journal / f"intent-{i}.json", intent)
            except Exception:
                target.close()
                tmp.unlink()
                raise
            with safe(payload, r["path"]).open("rb") as source:
                shutil.copyfileobj(source, target)
            target.flush()
            os.fsync(target.fileno())
        require(sha(tmp) == r["sha256"], "Staged copy differs")
        guard()
        os.rename(tmp, dest)
        require(identity(dest) == intent["identity"], "Published file identity changed")
        if i == interrupt_after:
            raise InterruptedError("Fixture interruption")


def recover(game, journal, guard):
    intents = [read(p) for p in sorted(journal.glob("intent-*.json"), reverse=True)]
    targets = []
    for intent in intents:
        require(intent["path"] in PATHS, "Unexpected recovery target")
        temp = Path(intent["temporary"])
        require(temp.parent.as_posix() == "archive/pc/mod" and temp.name.startswith(".ptfr-tablet-") and temp.suffix == ".tmp", "Unexpected recovery staging file")
        dest, staged = safe(game, intent["path"]), safe(game, intent["temporary"])
        for path in (dest, staged):
            if path.exists():
                require(identity(path) == intent["identity"] and (path == staged or sha(path) == intent["sha256"]),
                        "Independent change at " + str(path))
                targets.append((path, intent))
    for path, intent in targets:
        guard()
        require(identity(path) == intent["identity"] and (path.name.endswith(".tmp") or sha(path) == intent["sha256"]),
                "File changed during recovery")
        path.unlink()


def fixtures():
    payload, rows, _, _ = candidate()
    names = ["complete and restore", "interrupt after archive", "interrupt after registration",
             "preserve third-party edit", "refuse occupied path"]
    for index, name in enumerate(names):
        root = WORK / "rollback" / str(index)
        game, journal = root / "game", root / "journal"
        safe(game, "archive/pc/mod").mkdir(parents=True, exist_ok=False)
        journal.mkdir()
        if index == 4:
            safe(game, PATHS[1]).write_bytes(b"existing file")
        try:
            publish(game, payload, rows, journal, lambda: None, interrupt_after=index if index in (1, 2) else 0)
        except InterruptedError:
            require(index in (1, 2), name)
        except RuntimeError as exc:
            require(index == 4 and "already exists" in str(exc), str(exc))
        else:
            require(index in (0, 3), name)
            verify_rows(game, rows)
        if index == 3:
            safe(game, PATHS[0]).write_bytes(b"independent change")
            try:
                recover(game, journal, lambda: None)
            except RuntimeError as exc:
                require("Independent change" in str(exc), str(exc))
            else:
                raise AssertionError(name)
            require(safe(game, PATHS[0]).read_bytes() == b"independent change" and safe(game, PATHS[1]).is_file(), name)
        else:
            recover(game, journal, lambda: None)
            require(not safe(game, PATHS[0]).exists() and safe(game, PATHS[1]).exists() == (index == 4), name)
    write(FIXTURES, dict(status="PASS", cases=names, verification_sha256=sha(QA), installer_sha256=sha(Path(__file__))))
    print(f"Verified {len(names)} installation and recovery cases.")


def install():
    closed()
    require(not RECEIPT.exists(), "Installation receipt already exists")
    payload, rows, managed, deps = candidate()
    tests = read(FIXTURES)
    require(tests["status"] == "PASS" and tests["verification_sha256"] == sha(QA)
            and tests["installer_sha256"] == sha(Path(__file__)), "Recovery checks changed")
    require(all(not os.path.lexists(safe(GAME, path)) for path in PATHS), "Existing add-on destination")
    pre = providers(False)
    require(pre == read(QA)["archive_checks"], "Pre-install resource inventory changed")
    protected = {r["path"] for r in managed} | set(PATHS)
    saves, other = snapshot(SAVES), external(protected)
    closed()
    plain(RECOVERY)
    RECOVERY.mkdir(exist_ok=False)
    write(RECOVERY / "before.json", dict(saves=saves, external=other, managed=managed, dependencies=deps,
                                         anticipated_files=rows, protected_game_root=str(GAME)))
    try:
        publish(GAME, payload, rows, RECOVERY, closed)
        verify_rows(GAME, managed + deps + rows)
        post = providers(True)
        require(post == (pre | {"archives": pre["archives"] + 1, "member_matches": pre["member_matches"] + 2}), "Installed provider delta differs")
        require(snapshot(SAVES) == saves and external(protected) == other, "Save or external installation changed")
        closed()
        receipt = dict(status="INSTALLED_VERIFIED", utc=datetime.now(timezone.utc).isoformat(), game_root=str(GAME),
                       files=rows, verification_sha256=sha(QA), rollback_fixtures_sha256=sha(FIXTURES),
                       sources={"tower":sha(NET / "installed_manifest.json"), "computer":sha(HERE.parent / "computer_anywhere_20261125_01/installed.json")},
                       providers=post, managed_verified=len(managed), external_preserved=len(other), save_files_preserved=len(saves),
                       recovery=str(RECOVERY.relative_to(HERE)), before_sha256=sha(RECOVERY / "before.json"),
                       game_launches=0, save_writes=0, gameplay="awaiting tablet on post-Tower H10 entry")
        write(RECEIPT, receipt)
    except Exception:
        recover(GAME, RECOVERY, closed)
        raise
    print(f"Installed and verified two add-on files. Preserved {len(managed)} Tower files, {len(other)} external files and links, and {len(saves)} save files.")


def rollback():
    closed()
    receipt = read(RECEIPT)
    require(receipt["status"] == "INSTALLED_VERIFIED" and Path(receipt["game_root"]) == GAME and
            receipt["before_sha256"] == sha(RECOVERY / "before.json"), "Receipt mismatch")
    verify_rows(GAME, receipt["files"])
    recover(GAME, RECOVERY, closed)
    require(all(not safe(GAME, p).exists() for p in PATHS), "Incomplete file recovery")
    write(RECOVERY / "rolled_back.json", {"receipt_sha256": sha(RECEIPT), "save_writes": 0})


if __name__ == "__main__":
    {"fixtures": fixtures, "install": install, "rollback": rollback}[sys.argv[1]]()
