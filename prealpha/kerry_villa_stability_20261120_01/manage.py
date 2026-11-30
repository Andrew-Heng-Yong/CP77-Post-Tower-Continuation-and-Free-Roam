"""Stage-tested, single-file installation and rollback of the villa streaming change."""
import argparse
from datetime import datetime, timezone
from pathlib import Path
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
PRIOR = HERE.parent / "kerry_villa_scene_20261120_01"
sys.path.insert(0,str(HERE.parent / "kerry_driveway_20261120_01"))
import manage_test as tx

BEFORE = "4C1F5055345F6B0F5E69AA01AEE45039E89D8B161B8D43C31045CCA7115D10CB"
AFTER = "ED02C104FB1F2164D0358EB70BC1BB1B12C5E0E9792492C7F51D0584743C16DF"
PROOF = HERE / "verification.json"
FIXTURES = HERE / "rollback_fixtures.json"
PACK = HERE / "work/pack_01"
RECOVERY = HERE / "work/installation"
PWSH = Path.home() / ".cache/codex-runtimes/codex-primary-runtime/dependencies/native/powershell/pwsh.exe"


def inputs():
    current_path = PRIOR / "installed_manifest.json"
    tx.require(tx.sha(current_path) == "115AB2EC87DD74D9AA1B4FA29E4295CB23DD8259976BF1BDE9F2E7590506067C",
               "Unexpected installed manifest")
    tx.require(tx.sha(PROOF) == "11B6A30EC3137D3CEBF12C6E3ADD96D5641EF3787490004C14717AE8EAD50237",
               "Unexpected packed and fixture-input readback")
    current, proof = tx.read(current_path), tx.read(PROOF)
    before, = (r for r in current["core_files"] if r["path"] == tx.ARCHIVE)
    after = tx.row(PACK,tx.ARCHIVE)
    tx.require(before["sha256"] == proof["before"] == BEFORE and after["sha256"] == proof["candidate"] == AFTER
               and proof["status"] == "PACKED_RANGE_VERIFIED" and proof["placements"] == 18 and len(proof["sectors"]) == 3,
               "Unqualified streaming change")
    return current,before,after


def fixtures():
    _,before,after = inputs()
    root = HERE/"work/fixtures_01"
    root.mkdir(exist_ok=False)
    cases = ["install and restore", "interrupted verification", "refuse changed live archive"]
    for name in cases:
        game,saves,backup = [root/name/part for part in ("game","saves","recovery")]
        dest = tx.safe(game,tx.ARCHIVE)
        dest.parent.mkdir(parents=True)
        shutil.copyfile(tx.safe(PRIOR/"work/repair_01",tx.ARCHIVE),dest)
        (dest.parent/"external.archive").write_bytes(b"unrelated fixture")
        saves.mkdir()
        (saves/"sav.dat").write_bytes(b"fixture progress")
        saved_state = tx.external_mod_files(game), tx.snapshot(saves)

        def guard():
            pass
        def verify():
            if name == cases[1]:
                raise RuntimeError("test interruption")
        try:
            tx.install_one(game,tx.safe(PACK,tx.ARCHIVE),backup,before,after,guard,verify)
        except RuntimeError as error:
            tx.require(name == cases[1] and str(error) == "test interruption",str(error))
        else:
            tx.require(name != cases[1], "Interruption was missed")
            if name == cases[2]:
                dest.write_bytes(b"unknown newer archive")
                try:
                    tx.restore_one(game,backup/"baseline.archive",before,after,guard)
                except RuntimeError as error:
                    tx.require("Unknown archive drift" in str(error) and dest.read_bytes() == b"unknown newer archive",str(error))
                else:
                    raise RuntimeError("Restore overwrote unknown bytes")
            else:
                tx.restore_one(game,backup/"baseline.archive",before,after,guard)
        if name != cases[2]:
            tx.verify_rows(game,[before])
        tx.require(tx.sha(backup/"baseline.archive")==BEFORE and saved_state==(tx.external_mod_files(game),tx.snapshot(saves)),
                   "Fixture preservation failed")
    tx.write(FIXTURES,{"status":"PASS","candidate":AFTER,"baseline":BEFORE,"cases":cases})
    print("Passed installation, recovery, and unexpected-file fixtures")


def providers(state):
    import json
    result = subprocess.run([str(PWSH),"-NoProfile","-File",str(HERE/"check_providers.ps1"),"-State",state],
                            capture_output=True,text=True,timeout=120,creationflags=subprocess.CREATE_NO_WINDOW)
    if result.returncode:
        raise RuntimeError(result.stderr or result.stdout)
    return json.loads(result.stdout)


def live(action):
    tx.closed()
    current,before,after = inputs()
    fixture = tx.read(FIXTURES)
    tx.require(fixture["status"]=="PASS" and fixture["candidate"]==AFTER and fixture["baseline"]==BEFORE,"Missing recovery proof")
    base = tx.read(tx.BASE)
    tx.require(tx.sha(tx.BASE)==current["baseline_manifest_sha256"],"Unexpected protection baseline")
    game,saves = Path(base["game_root"]),Path(base["save_root"])
    tx.require(tx.sha(tx.safe(game,tx.EXE))==tx.EXE_SHA,"Different game executable")
    others = [r for r in current["core_files"]+current["recap_companion"] if r["path"] != tx.ARCHIVE]
    tx.verify_rows(game,others)
    actual = tx.row(game,tx.ARCHIVE)
    tx.require(actual in ([before,after] if action=="restore" else [before]),"Unexpected current archive")
    preserved = tx.capture(game,saves,base)
    counts = {key:len(value) for key,value in preserved.items()}
    preflight = providers("Before" if actual==before else "After")
    tx.closed()
    if action=="check":
        print("Preflight passed",counts,preflight)
        return
    def check_preservation():
        tx.verify_rows(game,others)
        tx.require(tx.capture(game,saves,base)==preserved,"Save or external-file state changed")
        tx.closed()
    if action=="restore":
        tx.restore_one(game,RECOVERY/"baseline.archive",before,after,tx.closed)
        check_preservation()
        providers("Before")
        print("Restored and verified the previous villa build")
        return
    receipt = HERE/"installed_manifest.json"
    tx.require(not receipt.exists(),"Installation already recorded")
    def installed():
        scan = providers("After")
        check_preservation()
        tx.write(receipt,{"status":"INSTALLED_VERIFIED","recorded_utc":datetime.now(timezone.utc).isoformat(),
                 "core_files":[after if r["path"]==tx.ARCHIVE else r for r in current["core_files"]],
                 "recap_companion":current["recap_companion"],"baseline_manifest_sha256":tx.sha(PRIOR/"installed_manifest.json"),
                 "installed_archive_sha256":AFTER,"backup":"work/installation/baseline.archive",
                 "backup_sha256":tx.sha(RECOVERY/"baseline.archive"),"changed_paths":[tx.ARCHIVE],
                 "verification_sha256":tx.sha(PROOF),"fixture_sha256":tx.sha(FIXTURES),"preservation_counts":counts,
                 "native_providers_before":preflight,"sector_providers_after":scan})
    tx.install_one(game,tx.safe(PACK,tx.ARCHIVE),RECOVERY,before,after,tx.closed,installed)
    print("Installed and verified",counts)


if __name__ == "__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("action",choices=("fixtures","check","install","restore"))
    arg=parser.parse_args().action
    if arg=="fixtures":
        fixtures()
    else:
        live(arg)
