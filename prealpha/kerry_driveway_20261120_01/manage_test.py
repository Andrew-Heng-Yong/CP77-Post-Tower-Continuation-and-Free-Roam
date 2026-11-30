"""Install or restore the single, verified driveway diagnostic archive."""

import argparse
from datetime import datetime, timezone
import os
from pathlib import Path
import shutil
import sys

HERE = Path(__file__).resolve().parent
PREVIOUS = HERE.parent / "tower_startup_recap_20261119_01"
sys.path.insert(0, str(HERE.parent / "misty_rooftop_seat_20261117_01"))
from build import ARCHIVE, EXE, EXE_SHA, plain, read, row, safe, sha, verify_rows, write
from deploy import closed, replace, snapshot

BASE = PREVIOUS / "installed_manifest.json"
OLD = "A557791C2E1A42691A6158F97DEBC7AC6FC65A60ACF07F7A4EA8DDEABF9D3BD2"
TEST = "77702C7FB13CF464C5B5A1F163FFF834801D5677A7CFF0C07FD24AC01F19B784"
SAVE = "45E53F9DCEF6C3D098D6329527AAB46ED16E9491FCA91A1697F5A5931DE210BE"
HOLD = HERE / "work/hold_01"
RECOVERY = HERE / "work/installation"
FIXTURES = HERE / "rollback_fixtures.json"


def require(value, message):
    if not value:
        raise RuntimeError(message)


def inputs():
    require(sha(BASE) == "9E3F58722FF81DCF2850F942A9F6A26F290123B6481F31DC4A6D5D7CCDDCED9C", "Baseline changed")
    base = read(BASE)
    proof = read(HERE / "test_readback.json")
    before, = (r for r in base["core_files"] if r["path"] == ARCHIVE)
    after = row(HOLD, ARCHIVE)
    require(before["sha256"] == proof["before"] == OLD and after["sha256"] == proof["after"] == TEST
            and proof["fixture_save"] == SAVE and proof["raw_changed_byte_offsets"] == list(range(7793, 7798))
            and proof["other_members_preserved"] == 1775, "Unqualified driveway test")
    return base, before, after


def external_mod_files(game):
    files = []
    for name in ("archive/pc/mod", "mods", "r6/cache/modded"):
        root = safe(game, name)
        for folder, dirs, names in os.walk(root, followlinks=False):
            for dirname in dirs:
                plain(Path(folder) / dirname)
            for filename in names:
                path = Path(folder) / filename
                plain(path)
                relative = path.relative_to(game).as_posix()
                if relative != ARCHIVE:
                    files.append(row(game, relative))
    return sorted(files, key=lambda r: r["path"])


def capture(game, saves, base):
    fixed = {r["path"]: r for group in ("required_files", "archivexl_files", "ifp_files") for r in base[group]}
    verify_rows(game, fixed.values())
    for entry in base["preferences_at_install"]:
        fixed[entry["path"]] = row(game, entry["path"])
    return {"protected": list(fixed.values()), "external": external_mod_files(game), "saves": snapshot(saves)}


def install_one(game, source, backup, before, after, guard, verify):
    guard()
    plain(backup)
    backup.mkdir(exist_ok=False)
    target = safe(game, ARCHIVE)
    require(row(game, ARCHIVE) == before and sha(source) == after["sha256"], "Unexpected archive before installation")
    original = backup / "baseline.archive"
    shutil.copyfile(target, original)
    require(sha(original) == before["sha256"], "Rollback copy failed verification")
    try:
        replace(source, target, before, after, guard)
        guard()
        verify_rows(game, [after])
        verify()
    except Exception:
        restore_one(game, original, before, after, guard)
        raise


def restore_one(game, original, before, after, guard):
    guard()
    plain(original)
    require(sha(original) == before["sha256"], "Rollback copy changed")
    target = safe(game, ARCHIVE)
    current = row(game, ARCHIVE)
    if current == after:
        replace(original, target, after, before, guard)
    elif current != before:
        raise RuntimeError("Unknown archive drift, restoration refused")
    verify_rows(game, [before])


def fixtures():
    _, before, after = inputs()
    root = HERE / "work/rollback_fixtures"
    root.mkdir(exist_ok=False)
    cases = ["install and restore", "interruption after replacement", "unknown archive drift"]
    for case in cases:
        game = root / case / "game"
        target = safe(game, ARCHIVE)
        target.parent.mkdir(parents=True)
        shutil.copyfile(PREVIOUS / "work/pack_02/zzzz_PTFR_Combined.archive", target)
        external = target.parent / "other.archive"
        external.write_bytes(b"external fixture")
        saves = root / case / "saves"
        saves.mkdir()
        (saves / "sav.dat").write_bytes(b"pre-test save")
        before_external, before_saves = external_mod_files(game), snapshot(saves)
        recovery = root / case / "recovery"

        def verify():
            if case == "interruption after replacement":
                raise RuntimeError("fixture interruption")

        guard = lambda: None
        try:
            install_one(game, safe(HOLD, ARCHIVE), recovery, before, after, guard, verify)
        except RuntimeError as error:
            require(case == "interruption after replacement" and str(error) == "fixture interruption", str(error))
        else:
            require(case != "interruption after replacement", "Expected interruption missing")
            if case == "unknown archive drift":
                target.write_bytes(b"unrelated edit")
                try:
                    restore_one(game, recovery / "baseline.archive", before, after, guard)
                except RuntimeError as error:
                    require("Unknown archive drift" in str(error) and target.read_bytes() == b"unrelated edit", str(error))
                else:
                    raise RuntimeError("Overwrote an unknown archive")
            else:
                restore_one(game, recovery / "baseline.archive", before, after, guard)
        if case != "unknown archive drift":
            verify_rows(game, [before])
        require(external_mod_files(game) == before_external and snapshot(saves) == before_saves, "Fixture collateral changes")
    write(FIXTURES, {"status": "PASS", "cases": cases, "before": OLD, "test": TEST})
    print("All three archive install and restoration fixtures passed")


def live(action):
    closed()
    base, before, after = inputs()
    game, saves = Path(base["game_root"]), Path(base["save_root"])
    require(sha(safe(game, EXE)) == EXE_SHA and read(FIXTURES)["test"] == TEST and read(FIXTURES)["status"] == "PASS", "Preflight mismatch")
    other = [r for r in base["core_files"] + base["recap_companion"] if r["path"] != ARCHIVE]
    verify_rows(game, other)
    current = row(game, ARCHIVE)
    require(current == before if action != "restore" else current in (before, after), "Different installed archive")
    preservation = capture(game, saves, base)
    if action != "restore":
        require(any(r["path"] == "AutoSave-1/sav.dat" and r["sha256"] == SAVE for r in preservation["saves"]), "AutoSave-1 changed")
    summary = {"protected_files": len(preservation["protected"]), "external_files": len(preservation["external"]),
               "save_files": len(preservation["saves"]), "other_installed_files": len(other)}
    if action == "check":
        print("Preflight passed", summary)
        return

    def verify():
        verify_rows(game, other)
        require(capture(game, saves, base) == preservation, "Save or protected mod drift during transaction")

    if action == "install":
        require(not (HERE / "installed_test.json").exists(), "Existing test installation receipt")

        def record_installation():
            verify()
            write(HERE / "installed_test.json", {"status": "TEMPORARY_TEST_INSTALLED", "recorded_utc": datetime.now(timezone.utc).isoformat(),
                  "installed_archive": row(game, ARCHIVE), "backup_sha256": sha(RECOVERY / "baseline.archive"),
                  "backup": "work/installation/baseline.archive", "changed_member": read(HERE / "test_readback.json")["depot"],
                  "fixture_save": SAVE, **summary})

        install_one(game, safe(HOLD, ARCHIVE), RECOVERY, before, after, closed, record_installation)
    else:
        restore_one(game, RECOVERY / "baseline.archive", before, after, closed)
        verify()
        receipt = HERE / "restored_test.json"
        if not receipt.exists():
            write(receipt, {"status": "BASELINE_RESTORED", "recorded_utc": datetime.now(timezone.utc).isoformat(),
                  "restored_archive": row(game, ARCHIVE), **summary})
    print(action, "verified", summary)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=("fixtures", "check", "install", "restore"))
    action = parser.parse_args().action
    if action == "fixtures":
        fixtures()
    else:
        live(action)
