"""Replace only the driveway trial archive, with a verified path back to that trial."""

import argparse
from datetime import datetime, timezone
from pathlib import Path
import shutil
import sys

HERE = Path(__file__).resolve().parent
TRIAL = HERE.parent / "kerry_driveway_20261120_01"
sys.path.insert(0, str(TRIAL))
import manage_test as tx

PACK = HERE / "work/repair_01"
RECOVERY = HERE / "work/installation"
FIXTURES = HERE / "rollback_fixtures.json"
VERIFY = HERE / "verification.json"
REPAIR_SHA = "4C1F5055345F6B0F5E69AA01AEE45039E89D8B161B8D43C31045CCA7115D10CB"


def inputs():
    base, _, trial = tx.inputs()
    proof = tx.read(VERIFY)
    repaired = tx.row(PACK, tx.ARCHIVE)
    tx.require(tx.sha(TRIAL / "installed_test.json") == "30E61B9E2DD68B2F8C5CA00751CCCBE1F69CB16A47CB93ED29AC7C95760D85BD"
               and tx.read(TRIAL / "installed_test.json")["installed_archive"] == trial, "Unexpected trial receipt")
    tx.require(proof["status"] == "OFFLINE_VERIFIED" and proof["retained_nodes"] == 44
               and repaired["sha256"] == proof["archive"]["candidate"] == REPAIR_SHA
               and proof["archive"]["hold"] == trial["sha256"] and proof["archive"]["preserved_vs_release"] == 1775,
               "Unverified repair candidate")
    return base, trial, repaired


def fixtures():
    _, trial, repaired = inputs()
    root = HERE / "work/rollback_fixtures"
    root.mkdir(exist_ok=False)
    cases = ["restore the working trial", "interrupt after replacement", "refuse unrelated modification"]
    for case in cases:
        game, saves, recovery = (root / case / name for name in ("game", "saves", "recovery"))
        target = tx.safe(game, tx.ARCHIVE)
        target.parent.mkdir(parents=True)
        shutil.copyfile(tx.safe(tx.HOLD, tx.ARCHIVE), target)
        external = target.parent / "unrelated.archive"
        external.write_bytes(b"fixture external mod")
        saves.mkdir()
        (saves / "sav.dat").write_bytes(b"fixture game progress")
        protected = (tx.external_mod_files(game), tx.snapshot(saves))
        def guard():
            pass
        def verify():
            tx.verify_rows(game, [repaired])
            if case == cases[1]:
                raise RuntimeError("fixture interruption")
        try:
            tx.install_one(game, tx.safe(PACK, tx.ARCHIVE), recovery, trial, repaired, guard, verify)
        except RuntimeError as error:
            tx.require(case == cases[1] and str(error) == "fixture interruption", str(error))
        else:
            tx.require(case != cases[1], "Expected fixture interruption")
            if case == cases[2]:
                target.write_bytes(b"new unrecognized data")
                try:
                    tx.restore_one(game, recovery / "baseline.archive", trial, repaired, guard)
                except RuntimeError as error:
                    tx.require("Unknown archive drift" in str(error) and target.read_bytes() == b"new unrecognized data", str(error))
                else:
                    raise RuntimeError("Overwrote unrecognized bytes")
            else:
                tx.restore_one(game, recovery / "baseline.archive", trial, repaired, guard)
        if case != cases[2]:
            tx.verify_rows(game, [trial])
        tx.require((tx.external_mod_files(game), tx.snapshot(saves)) == protected, "Fixture preservation failed")
    tx.write(FIXTURES, {"status": "PASS", "candidate": REPAIR_SHA, "rollback": trial["sha256"], "cases": cases})
    print("Three repair installation and rollback fixtures passed")


def live(action):
    tx.closed()
    base, trial, repaired = inputs()
    fixture = tx.read(FIXTURES)
    tx.require(fixture["status"] == "PASS" and fixture["candidate"] == REPAIR_SHA and fixture["rollback"] == trial["sha256"], "Missing recovery fixtures")
    game, saves = Path(base["game_root"]), Path(base["save_root"])
    tx.require(tx.sha(tx.safe(game, tx.EXE)) == tx.EXE_SHA, "Different game executable")
    others = [r for r in base["core_files"] + base["recap_companion"] if r["path"] != tx.ARCHIVE]
    tx.verify_rows(game, others)
    current = tx.row(game, tx.ARCHIVE)
    tx.require(current in ([trial, repaired] if action == "restore" else [trial]), "Unexpected installed archive")
    preserved = tx.capture(game, saves, base)
    counts = {k: len(v) for k, v in preserved.items()}
    if action == "check":
        print("Repair preflight passed", counts)
        return

    def verify():
        tx.verify_rows(game, others)
        tx.require(tx.capture(game, saves, base) == preserved, "Save or external mod changed during transaction")

    if action == "restore":
        tx.restore_one(game, RECOVERY / "baseline.archive", trial, repaired, tx.closed)
        verify()
        if not (HERE / "restored_trial.json").exists():
            tx.write(HERE / "restored_trial.json", {"status": "WORKING_TRIAL_RESTORED", "archive": trial, **counts})
    else:
        receipt = HERE / "installed_manifest.json"
        tx.require(not receipt.exists(), "Repair installation already recorded")
        def installed():
            verify()
            tx.write(receipt, {"status": "INSTALLED_VERIFIED", "recorded_utc": datetime.now(timezone.utc).isoformat(),
                "core_files": [repaired if r["path"] == tx.ARCHIVE else r for r in base["core_files"]],
                "recap_companion": base["recap_companion"], "baseline_manifest_sha256": tx.sha(tx.BASE),
                "preceding_test_sha256": trial["sha256"], "backup": "work/installation/baseline.archive",
                "backup_sha256": tx.sha(RECOVERY / "baseline.archive"), "verification_sha256": tx.sha(VERIFY),
                "fixture_sha256": tx.sha(FIXTURES), "installed_archive_sha256": tx.sha(tx.safe(game, tx.ARCHIVE)),
                "preservation_counts": counts, "changed_paths": [tx.ARCHIVE]})
        tx.install_one(game, tx.safe(PACK, tx.ARCHIVE), RECOVERY, trial, repaired, tx.closed, installed)
    print(action, "verified", counts)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=("fixtures", "check", "install", "restore"))
    action = parser.parse_args().action
    if action == "fixtures":
        fixtures()
    else:
        live(action)
