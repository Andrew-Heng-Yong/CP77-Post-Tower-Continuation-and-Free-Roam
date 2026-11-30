"""Guard the one-file driveway test installation and file rollback."""
import argparse
from datetime import datetime, timezone
import json
from pathlib import Path
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
PREVIOUS = HERE.parent/"kerry_villa_stability_20261120_01"
sys.path.insert(0,str(HERE.parent/"kerry_driveway_20261120_01"))
import manage_test as tx

PACKAGE = HERE/"work/package_01"
PROOF = HERE/"verification.json"
FIXTURES = HERE/"rollback_fixtures.json"
BACKUP = HERE/"work/installation"
PWSH = Path.home()/".cache/codex-runtimes/codex-primary-runtime/dependencies/native/powershell/pwsh.exe"


def inputs():
    manifest = PREVIOUS/"installed_manifest.json"
    tx.require(tx.sha(manifest)=="40805090D353CC9B877B7FF25A3BD96CA9D38EFE889D190B4DD4DD67D89ECCA8","Predecessor changed")
    tx.require(tx.sha(PROOF)=="92301AF6D7140A6901500540DC1ABBC4022BED08719F51A61ACCD2844DFA899A","Verification changed")
    previous, proof = tx.read(manifest), tx.read(PROOF)
    before, = [v for v in previous["core_files"] if v["path"]==tx.ARCHIVE]
    new=tx.row(PACKAGE,tx.ARCHIVE)
    pack=proof["package"]
    tx.require(proof["status"]=="VERIFIED_GATE_TEST" and new["sha256"]==pack["archive"] and
               before["sha256"]==pack["baseline"] and pack["preserved"]==1778,"Unqualified candidate")
    return previous,proof,before,new


def fixtures():
    _,proof,before,new=inputs()
    root=HERE/"work/fixtures_01"
    root.mkdir(exist_ok=False)
    cases=("installation and rollback","interrupted verification","unrecognized replacement")
    for case in cases:
        game,saves,recovery=(root/case/v for v in ("game","saves","recovery"))
        dest=tx.safe(game,tx.ARCHIVE)
        dest.parent.mkdir(parents=True)
        shutil.copyfile(tx.safe(PREVIOUS/"work/pack_01",tx.ARCHIVE),dest)
        (dest.parent/"external.archive").write_bytes(b"other mod")
        saves.mkdir()
        (saves/"sav.dat").write_bytes(b"existing progress")
        preservation=(tx.snapshot(saves),tx.external_mod_files(game))

        def guard():
            pass

        def verify():
            if case==cases[1]:
                raise RuntimeError("fixture interruption")

        try:
            tx.install_one(game,tx.safe(PACKAGE,tx.ARCHIVE),recovery,before,new,guard,verify)
        except RuntimeError as err:
            tx.require(case==cases[1] and str(err)=="fixture interruption",str(err))
        else:
            tx.require(case!=cases[1],"Missing interruption")
            if case==cases[2]:
                dest.write_bytes(b"later unknown build")
                try:
                    tx.restore_one(game,recovery/"baseline.archive",before,new,guard)
                except RuntimeError as err:
                    tx.require("Unknown archive drift" in str(err) and dest.read_bytes()==b"later unknown build",str(err))
                else:
                    raise RuntimeError("Unknown file was overwritten")
            else:
                tx.restore_one(game,recovery/"baseline.archive",before,new,guard)
        if case!=cases[2]:
            tx.verify_rows(game,[before])
        tx.require(tx.sha(recovery/"baseline.archive")==before["sha256"] and (tx.snapshot(saves),tx.external_mod_files(game))==preservation,
                   "Fixture preservation failed")
    tx.write(FIXTURES,{"status":"PASS","cases":cases,"baseline":before["sha256"],"candidate":new["sha256"],"saved_listener":proof["saved_listener"]})
    print("Passed installation, interrupted verification and changed-file rollback fixtures")


def providers(proof, installed):
    pack=proof["package"]
    expected=json.loads(json.dumps(proof["providers"]))
    wanted=pack["new_owner"] if installed else pack["old_owner"]
    owner, = [r for r in expected["members"] if r["label"]=="owner"]
    owner["sha256"]=wanted
    process=subprocess.run([str(PWSH),"-NoProfile","-File",str(HERE/"providers.ps1"),"-OwnerHash",wanted],
                           capture_output=True,text=True,timeout=150,creationflags=subprocess.CREATE_NO_WINDOW)
    tx.require(process.returncode==0,process.stderr or process.stdout)
    result=json.loads(process.stdout)
    tx.require(result==expected,"Installed villa resource providers changed")
    return result


def live(action):
    tx.closed()
    previous,proof,before,new=inputs()
    fixture=tx.read(FIXTURES)
    tx.require(fixture["status"]=="PASS" and fixture["baseline"]==before["sha256"] and fixture["candidate"]==new["sha256"],"Wrong recovery fixture")
    tx.require(tx.sha(tx.BASE)=="9E3F58722FF81DCF2850F942A9F6A26F290123B6481F31DC4A6D5D7CCDDCED9C","Protection baseline changed")
    base=tx.read(tx.BASE)
    game,saves=Path(base["game_root"]),Path(base["save_root"])
    tx.require(tx.sha(tx.safe(game,tx.EXE))==tx.EXE_SHA,"Game executable changed")
    others=[v for v in previous["core_files"]+previous["recap_companion"] if v["path"]!=tx.ARCHIVE]
    tx.verify_rows(game,others)
    actual=tx.row(game,tx.ARCHIVE)
    tx.require(actual in ([before,new] if action=="restore" else [before]),"Unexpected live archive")
    captured=tx.capture(game,saves,base)
    counts={k:len(v) for k,v in captured.items()}
    providers(proof,actual==new)
    tx.closed()
    if action=="check":
        print("Closed-game preflight passed",counts)
        return

    def preservation():
        tx.verify_rows(game,others)
        tx.require(tx.capture(game,saves,base)==captured,"A save or external file changed")
        tx.closed()

    if action=="restore":
        tx.restore_one(game,BACKUP/"baseline.archive",before,new,tx.closed)
        preservation()
        providers(proof,False)
        print("Restored and verified the 12:20 build",counts)
        return
    receipt=HERE/"installed_manifest.json"
    tx.require(not receipt.exists(),"Already installed and recorded")

    def installed():
        scanned=providers(proof,True)
        preservation()
        tx.write(receipt,{"status":"INSTALLED_GATE_TEST_VERIFIED","recorded_utc":datetime.now(timezone.utc).isoformat(),
                          "core_files":[new if r["path"]==tx.ARCHIVE else r for r in previous["core_files"]],
                          "recap_companion":previous["recap_companion"],"installed_archive_sha256":tx.sha(tx.safe(game,tx.ARCHIVE)),
                          "backup":"work/installation/baseline.archive","backup_sha256":tx.sha(BACKUP/"baseline.archive"),
                          "predecessor_manifest_sha256":tx.sha(PREVIOUS/"installed_manifest.json"),
                          "baseline_manifest_sha256":tx.sha(tx.BASE),"verification_sha256":tx.sha(PROOF),"fixture_sha256":tx.sha(FIXTURES),
                          "preservation_counts":counts,"other_managed_files":len(others),"changed_paths":[tx.ARCHIVE],"providers":scanned})

    tx.install_one(game,tx.safe(PACKAGE,tx.ARCHIVE),BACKUP,before,new,tx.closed,installed)
    print("Installed and verified the driveway test",counts)


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("action",choices=("fixtures","check","install","restore"))
    action=parser.parse_args().action
    if action=="fixtures":
        fixtures()
    else:
        live(action)
