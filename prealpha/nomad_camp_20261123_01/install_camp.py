"""Guarded two-file camp update and file-only recovery."""
import argparse
from datetime import datetime, timezone
import os
from pathlib import Path
import shutil
import stat
import sys

from inputs import DEPOT, HERE, WORK, provider_inventory
from verify import BASE, PACKAGE, run_ps
from build import ARCHIVE, EXE, EXE_SHA, GAME, XL, plain, read, row, safe, sha, verify_rows, write
import deploy as transaction
sys.path.insert(0, str(HERE.parent/"kerry_driveway_20261120_01"))
from manage_test import external_mod_files, require

CHANGED = (ARCHIVE, XL)
transaction.CHANGED = CHANGED
DEPENDENCIES = HERE.parent/"tower_startup_recap_20261119_01/installed_manifest.json"
BASE_SHA = "68047E16978357E716891B44F472A5A86B134E29160AC86B1A36F68CBD654C36"
DEPENDENCIES_SHA = "9E3F58722FF81DCF2850F942A9F6A26F290123B6481F31DC4A6D5D7CCDDCED9C"
SAVES = Path(r"C:\Users\Ayong\Saved Games\CD Projekt Red\Cyberpunk 2077")
PLAN = WORK/"installation_plan_02.json"
RECOVERY = WORK/"installation_02"
QA = HERE/"verification.json"
FIXTURES = HERE/"rollback_fixtures.json"
INSTALLED = HERE/"installed_manifest.json"


def external(game, managed):
    files = [r for r in external_mod_files(game) if r["path"] not in managed]
    for prefix in ("r6/scripts","r6/tweaks","bin/x64/plugins","red4ext/plugins"):
        for folder, dirs, names in os.walk(safe(game,prefix), followlinks=False):
            for name in dirs[:] + names:
                p = Path(folder)/name
                relative = p.relative_to(game).as_posix()
                info = p.lstat()
                if info.st_file_attributes & stat.FILE_ATTRIBUTE_REPARSE_POINT:
                    # Some plugin log names are symlinks. Snapshot the link itself.
                    require(relative not in managed, "Unexpected link at a managed path")
                    files.append({"path":relative,"reparse_tag":info.st_reparse_tag,"link":os.readlink(p)})
                    if name in dirs:
                        dirs.remove(name)
                elif name in names and relative not in managed:
                    files.append(row(game,relative))
    return sorted(files,key=lambda r:r["path"])


def proofs():
    return {p.name:sha(p) for p in (QA,FIXTURES,HERE/"install_camp.py",HERE/"capture.ps1",
                                    HERE/"registrations.ps1",HERE/"inputs.py",HERE/"verify.py",Path(transaction.__file__))}


def candidate():
    require(sha(BASE) == BASE_SHA and sha(DEPENDENCIES) == DEPENDENCIES_SHA, "Predecessor manifest drift")
    prior, deps, qa = read(BASE),read(DEPENDENCIES),read(QA)
    require(qa["status"] == "PASS" and qa["baseline_manifest"] == BASE_SHA and
            (qa["packed"]["preserved"],qa["packed"]["members"]) == (1779,1780) and
            (Path(deps["game_root"]),Path(deps["save_root"])) == (GAME,SAVES), "Unqualified candidate")
    for name,digest in qa["inputs"].items():
        require(sha(safe(HERE,name)) == digest, f"Evidence changed: {name}")
    before = prior["core_files"]+prior["recap_companion"]
    after = [row(PACKAGE,r["path"]) for r in before]
    require(len(prior["core_files"])==51 and len(prior["recap_companion"])==2 and
            len({r["path"] for r in before})==53 and len(after)==53, "Unexpected managed inventory")
    require([r for r in after if r["path"] in CHANGED] == qa["changed"], "Candidate bytes changed")
    require({r["path"] for r,n in zip(before,after) if (r["sha256"],r["bytes"]) != (n["sha256"],n["bytes"])}
            == set(CHANGED), "Unexpected replacement set")
    require(sha(safe(GAME,EXE))==EXE_SHA, "Game executable drift")
    return before,after,deps


def fixture():
    before,after,_=candidate()
    cases=("complete and recover","interruption after archive","interruption after registration","unknown target drift")
    for i,name in enumerate(cases):
        root=WORK/"rollback_fixtures"/name
        root.mkdir(parents=True,exist_ok=False)
        game,saves,recovery=(root/x for x in ("game","saves","recovery"))
        for p in CHANGED:
            target=safe(game,p);target.parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(safe(GAME,p),target)
        other=game/"archive/pc/mod/fixture.xl";other.write_bytes(b"external fixture")
        saves.mkdir();(saves/"sav.dat").write_bytes(b"unmodified fixture save")
        local={"before":[r for r in before if r["path"] in CHANGED],"after":[r for r in after if r["path"] in CHANGED],
               "required_files":[row(game,"archive/pc/mod/fixture.xl")],"ifp_files":[],"archivexl_files":[],"preferences":[],
               "archive_environment":transaction.archive_environment(game),"saved_files":transaction.snapshot(saves)}
        guard=lambda: None
        if i in (1,2):
            try:
                transaction.install(local,game,saves,PACKAGE,recovery,guard,fail_after=i)
            except RuntimeError as err:
                require(str(err)==f"Fixture interruption after replacement {i}",str(err))
            else:
                raise AssertionError("Expected injected interruption")
        else:
            transaction.install(local,game,saves,PACKAGE,recovery,guard)
            if i==3:
                safe(game,XL).write_bytes(b"unrelated fixture edit")
                try:
                    transaction.recover(local,game,saves,recovery,guard)
                except RuntimeError as err:
                    require("Unknown target drift" in str(err) and safe(game,XL).read_bytes()==b"unrelated fixture edit",str(err))
                    verify_rows(game,[r for r in local["after"] if r["path"]==ARCHIVE])
                else:
                    raise AssertionError("Recovery overwrote an unknown target")
            else:
                transaction.recover(local,game,saves,recovery,guard)
        if i!=3:
            verify_rows(game,local["before"])
        transaction.verify_protected(local,game,saves)
        verify_rows(recovery/"old",local["before"])
        require(not list(game.rglob(".ptfr_seat_*")),"Replacement temporary file left behind")
    write(FIXTURES,{"status":"PASS","cases":cases,"matched_candidate":sha(QA)})
    print("Verified two-file replacement, file recovery, interruption at each replacement and unknown drift refusal.")


def source_state(after, staged=False):
    qa=read(QA)
    args=["-ExpectedOwner",qa["packed"]["owner"]] if after else []
    scanned=run_ps("capture.ps1","-CheckOnly",*args,*(["-Staged"] if staged else []))
    added=[r for r in scanned["members"] if r["label"]=="owner"]
    old=read(WORK/"inputs/providers.json")
    original=provider_inventory(r for r in scanned["members"] if r["label"]!="owner")
    wanted=[{"depot":DEPOT,"archive":Path(ARCHIVE).name,"sha256":qa["packed"]["owner"],"label":"owner","matches":[]}] if after else []
    require(old["archives"]==scanned["archives"] and original==provider_inventory(old["members"])
            and added==wanted,"Resource provider drift")
    require(run_ps("registrations.ps1",*(["-Installed"] if after and not staged else []))==qa["registration"],"Quest registration drift")
    return {"archives":scanned["archives"],"matches":len(scanned["members"]),"private_providers":added}


def prepare():
    transaction.closed()
    before,after,deps=candidate()
    verify_rows(GAME,before)
    require(read(FIXTURES)["status"]=="PASS" and read(FIXTURES)["matched_candidate"]==sha(QA),"Missing rollback proof")
    require(not RECOVERY.exists() and not INSTALLED.exists(),"Deployment already exists")
    source_state(False)
    staged=source_state(True,staged=True)
    fixed=deps["required_files"]+deps["archivexl_files"]+deps["ifp_files"]
    verify_rows(GAME,fixed)
    plan={"before":before,"after":after,"baseline":BASE_SHA,"changed":list(CHANGED),"proofs":proofs(),
          "staged_providers":staged,"required_files":deps["required_files"],"archivexl_files":deps["archivexl_files"],"ifp_files":deps["ifp_files"],
          "preferences":[row(GAME,r["path"]) for r in deps["preferences_at_install"]],
          "archive_environment":transaction.archive_environment(GAME),"saved_files":transaction.snapshot(SAVES),
          "external":external(GAME,{r["path"] for r in before})}
    transaction.closed()
    write(PLAN,plan)
    print("Verified installation plan "+sha(PLAN))


def load_plan(digest):
    require(len(digest)==64 and sha(PLAN)==digest,"Wrong installation plan")
    p=read(PLAN)
    before,after,_=candidate()
    require(p["before"]==before and p["after"]==after and p["changed"]==list(CHANGED)
            and p["proofs"]==proofs() and p["baseline"]==BASE_SHA,"Installation inputs changed")
    return p


def check_external(plan):
    require(external(GAME,{r["path"] for r in plan["before"]})==plan["external"],"External mod files changed")


def live(action,digest):
    transaction.closed()
    plan=load_plan(digest)
    if action=="recover":
        # This action restores only the two installed files. Snapshot present saves and preferences.
        require(read(RECOVERY/"prepared.json")["paths"]==list(CHANGED) and not (RECOVERY/"recovered.json").exists(),
                "Recovery unavailable")
        plan["saved_files"]=transaction.snapshot(SAVES)
        plan["preferences"]=[row(GAME,r["path"]) for r in plan["preferences"]]
        transaction.recover(plan,GAME,SAVES,RECOVERY,transaction.closed)
        write(RECOVERY/"recovered.json",{"status":"RESTORED_PREDECESSOR_VERIFIED"})
        return
    if action=="install":
        check_external(plan)
        source_state(False)
        def verify_after():
            require(source_state(True)==plan["staged_providers"],"Live providers differ from the tested overlay")
            check_external(plan)
            transaction.closed()
        transaction.install(plan,GAME,SAVES,PACKAGE,RECOVERY,transaction.closed,verify_after=verify_after)
        print("Installed both files and verified their native resource providers and protected files.")
        return
    verify_rows(GAME,plan["after"])
    transaction.verify_protected(plan,GAME,SAVES)
    check_external(plan)
    providers=source_state(True)
    backups=[r for r in plan["before"] if r["path"] in CHANGED]
    verify_rows(RECOVERY/"old",backups)
    receipt=read(RECOVERY/"installed.json")
    require(receipt["status"]=="INSTALLED_VERIFIED" and receipt["changed_paths"]==list(CHANGED),"Missing live receipt")
    if not INSTALLED.exists():
        prior=read(BASE)
        by_path={r["path"]:r for r in plan["after"]}
        write(INSTALLED,{"status":"INSTALLED_VERIFIED","recorded_utc":datetime.now(timezone.utc).isoformat(),
              "game_root":str(GAME),"save_root":str(SAVES),"predecessor_manifest":str(BASE),"predecessor_manifest_sha256":BASE_SHA,
              "core_files":[by_path[r["path"]] for r in prior["core_files"]],
              "recap_companion":[by_path[r["path"]] for r in prior["recap_companion"]],
              "changed_paths":list(CHANGED),"plan_sha256":digest,"verification_sha256":sha(QA),
              "installation_receipt":str(RECOVERY/"installed.json"),"receipt_sha256":sha(RECOVERY/"installed.json"),
              "rollback_backup":str(RECOVERY/"old"),"verified_backups":backups,"save_files_preserved":len(plan["saved_files"]),
              "protected_files":receipt["protected_files"],"external_mod_files_preserved":len(plan["external"]),
              "providers":providers,"gameplay":"PENDING","game_launches":0,"save_writes":0})
    final=read(INSTALLED)
    require(final["plan_sha256"]==digest and final["receipt_sha256"]==sha(RECOVERY/"installed.json"),"Receipt drift")
    print(f'Independent readback verified {len(plan["after"])} managed files, {len(plan["external"])} external mod files, '
          f'{len(plan["saved_files"])} save files, and both backup copies.')


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("action",choices=("fixtures","prepare","install","verify","recover"))
    parser.add_argument("--plan-sha",default="")
    args=parser.parse_args()
    if args.action=="fixtures":
        fixture()
    elif args.action=="prepare":
        prepare()
    else:
        live(args.action,args.plan_sha)
