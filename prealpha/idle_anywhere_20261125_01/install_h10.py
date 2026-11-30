"""Install or recover the separate two-file H10 add-on without changing either Anywhere mod."""
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import subprocess
import sys

from install import (GAME, HERE, WORK, PWSH, SAVES, baseline, closed, external, package, plain,
                     publish, read, recover, require, safe, sha, snapshot, verify_rows, write)

ARCHIVE = "archive/pc/mod/PTFR_IdleAnywhere_Compat.archive"
FILES = (ARCHIVE, ARCHIVE + ".xl")
QA = HERE / "h10_verification.json"
FIXTURES = HERE / "h10_rollback_fixtures.json"
RECEIPT = HERE / "h10_installed.json"
JOURNAL = WORK / "h10_installation"


def candidate():
    managed, downloaded = baseline(), package()
    source = HERE / "installed.json"
    qa = read(QA)
    require(qa["status"] == "PASS" and qa["download_receipt"] == sha(source) and
            qa["saved_evidence"] == sha(WORK / "saved.json") and read(source)["files"] + read(source)["reused"] == downloaded,
            "Source or fixture evidence changed")
    verify_rows(GAME, downloaded)
    require(qa["build"] == (WORK / "selected_h10.txt").read_text().strip() and
            qa["providers"] == read(WORK / "h10_providers.json"), "Different verified build")
    payload = safe(WORK, qa["build"] + "/payload")
    rows = qa["files"]
    require(tuple(r["path"] for r in rows) == FILES and
            {p.relative_to(payload).as_posix() for p in payload.rglob("*") if p.is_file()} == set(FILES),
            "Unexpected add-on payload")
    verify_rows(payload, rows)
    return payload, rows, managed, qa


def providers(installed):
    args = [PWSH, "-NoProfile", "-File", HERE / "h10_providers.ps1"]
    result = subprocess.run(args + (["-Installed"] if installed else []), capture_output=True, encoding="utf-8",
                            errors="replace", timeout=180, creationflags=subprocess.CREATE_NO_WINDOW)
    require(result.returncode == 0, result.stderr or result.stdout)
    return json.loads(result.stdout)


def fixtures():
    payload, rows, _, _ = candidate()
    names = ("complete", "first file interrupted", "second file interrupted", "independent edit", "occupied destination")
    for i, name in enumerate(names):
        root = WORK / "h10_rollback" / str(i)
        game, journal = root / "game", root / "journal"
        safe(game, "archive/pc/mod").mkdir(parents=True, exist_ok=False)
        journal.mkdir()
        if i == 4:
            safe(game, FILES[0]).write_bytes(b"occupied")
        try:
            publish(game, payload, rows, journal, lambda: None, interrupt_after=i if i in (1, 2) else 0)
        except InterruptedError:
            require(i in (1, 2), name)
        except RuntimeError as exc:
            require(i == 4 and "already exists" in str(exc), str(exc))
        else:
            require(i in (0, 3), name)
            verify_rows(game, rows)
        if i == 3:
            safe(game, FILES[0]).write_bytes(b"independent edit")
            try:
                recover(game, journal, FILES, lambda: None)
            except RuntimeError as exc:
                require("Independent change" in str(exc), str(exc))
            else:
                raise AssertionError(name)
            require(safe(game, FILES[0]).read_bytes() == b"independent edit" and safe(game, FILES[1]).exists(), name)
        else:
            recover(game, journal, FILES, lambda: None)
            require(safe(game, FILES[0]).exists() == (i == 4) and not safe(game, FILES[1]).exists(), name)
    write(FIXTURES, dict(status="PASS", cases=names, qa=sha(QA), transfer=sha(HERE / "install.py"), installer=sha(Path(__file__))))
    print("Five H10 installation and rollback fixtures passed.")


def install():
    closed()
    payload, rows, managed, qa = candidate()
    proof = read(FIXTURES)
    require(not RECEIPT.exists() and proof["status"] == "PASS" and proof["qa"] == sha(QA) and
            proof["transfer"] == sha(HERE / "install.py") and proof["installer"] == sha(Path(__file__)), "Fixture or receipt mismatch")
    require(all(not os.path.lexists(safe(GAME, p)) for p in FILES), "Destination already exists")
    pre = providers(False)
    require(pre == qa["providers"], "Current provider inventory differs")
    owned = {r["path"] for r in managed} | set(FILES)
    saves, other = snapshot(SAVES), external(owned)
    closed()
    plain(JOURNAL)
    JOURNAL.mkdir(exist_ok=False)
    write(JOURNAL / "before.json", dict(saves=saves, external=other, managed=managed))
    try:
        publish(GAME, payload, rows, JOURNAL, closed)
        verify_rows(GAME, rows)
        post = providers(True)
        require(post == pre | {"archives": pre["archives"] + 1, "member_matches": pre["member_matches"] + 1},
                "Installed archive or registration differs")
        candidate()
        require(snapshot(SAVES) == saves and external(owned) == other, "Save or other mod changed")
        closed()
        write(RECEIPT, dict(status="INSTALLED_VERIFIED", utc=datetime.now(timezone.utc).isoformat(),
                            game_root=str(GAME), files=rows, external_download_sha256=sha(HERE / "installed.json"),
                            qa=sha(QA), fixtures=sha(FIXTURES), providers=post, before_sha256=sha(JOURNAL / "before.json"),
                            managed_verified=len(managed), external_preserved=len(other), saves_preserved=len(saves),
                            save_writes=0, gameplay="awaiting the four idle actions on a post-Tower H10 visit"))
    except Exception:
        recover(GAME, JOURNAL, FILES, closed)
        raise
    print(f"Installed and verified the H10 add-on. Preserved {len(managed)} Tower files, {len(other)} external files and links, and {len(saves)} save files.")


def rollback():
    closed()
    receipt = read(RECEIPT)
    require(Path(receipt["game_root"]) == GAME and receipt["before_sha256"] == sha(JOURNAL / "before.json") and
            tuple(r["path"] for r in receipt["files"]) == FILES, "Rollback receipt mismatch")
    verify_rows(GAME, receipt["files"])
    recover(GAME, JOURNAL, FILES, closed)


if __name__ == "__main__":
    {"fixtures": fixtures, "install": install, "rollback": rollback}[sys.argv[1]]()
