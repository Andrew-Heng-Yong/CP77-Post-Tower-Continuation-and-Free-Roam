"""Install the verified Voodoo Treasure archive and preserve a file-only rollback."""
from argparse import ArgumentParser
from datetime import datetime, timezone
import json
from pathlib import Path
import shutil
import subprocess
import sys

from verify_quest import ARCHIVE, BASE, BASE_SHA, BOOT, GAME, HERE, PACK, PACKAGE, QA, REMOTE, read, require, row, safe, sha, write
from build import EXE, EXE_SHA, verify_rows
import deploy as transaction
sys.path.insert(0,str(HERE.parent/"nomad_camp_20261123_01"))
from install_camp import external

transaction.CHANGED = (ARCHIVE,)
DEPS = HERE.parent/"tower_startup_recap_20261119_01/installed_manifest.json"
DEPS_SHA = "9E3F58722FF81DCF2850F942A9F6A26F290123B6481F31DC4A6D5D7CCDDCED9C"
SAVES = Path(r"C:\Users\Ayong\Saved Games\CD Projekt Red\Cyberpunk 2077")
PWSH = Path(r"C:\Users\Ayong\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\powershell\pwsh.exe")
PLAN = HERE/"work/installation_plan.json"
RECOVERY = HERE/"work/installation"
FIXTURES = HERE/"rollback_fixtures.json"
INSTALLED = HERE/"installed_manifest.json"


def candidate():
    require(sha(BASE)==BASE_SHA and sha(DEPS)==DEPS_SHA and sha(safe(GAME,EXE))==EXE_SHA,"Baseline or game version drift")
    prior, deps, qa = read(BASE), read(DEPS), read(QA)
    for m in (prior,deps):
        require((Path(m["game_root"]),Path(m["save_root"]))==(GAME,SAVES),"Installation roots changed")
    for path,digest in qa["inputs"].items():
        require(sha(Path(path))==digest,"Changed verification input " + path)
    before = prior["core_files"] + prior["recap_companion"]
    after = [row(PACKAGE,r["path"]) for r in before]
    changes = [b for a,b in zip(before,after,strict=True) if a!=b]
    require(qa["status"]=="PASS" and qa["baseline_manifest"]==BASE_SHA and qa["changed"]==changes and
            [r["path"] for r in changes]==[ARCHIVE] and len(before)==len({r["path"] for r in before})==53 and
            {r["path"] for r in after}=={p.relative_to(PACKAGE).as_posix() for p in PACKAGE.rglob("*") if p.is_file()} and
            qa["packed"]==read(PACK/"readback.json") and qa["packed"]["archive"]==changes[0]["sha256"] and
            (qa["packed"]["members"],qa["packed"]["unchanged_members"])==(1781,1779), "Unverified archive or package")
    return before,after,deps


def providers(installed):
    packed=read(QA)["packed"]
    expected=packed["providers"]
    if installed:
        expected[BOOT]["sha256"]=packed["wrapper"]
        expected[REMOTE]={"archive":ARCHIVE,"sha256":packed["remote_body"]}
    run=subprocess.run([PWSH,"-NoProfile","-File",HERE/"providers.ps1"],check=True,capture_output=True,
                       encoding="utf-8",timeout=180,creationflags=subprocess.CREATE_NO_WINDOW)
    result=json.loads(run.stdout)
    require(result=={"archives":packed["archives"],"providers":expected},"Voodoo provider drift")
    return result


def fixtures():
    before,after,_=candidate()
    original=[r for r in before if r["path"]==ARCHIVE]
    replacement=[r for r in after if r["path"]==ARCHIVE]
    cases=("install and restore","interrupted replacement","independently changed target")
    for case in cases:
        root=HERE/"work/rollback_fixtures"/case
        root.mkdir(parents=True,exist_ok=False)
        game,saves,recovery=(root/p for p in ("game","saves","recovery"))
        target=safe(game,ARCHIVE)
        target.parent.mkdir(parents=True)
        shutil.copyfile(safe(BASE.parent/"work/package_01/package",ARCHIVE),target)
        saves.mkdir()
        (saves/"sav.dat").write_bytes(b"untouched save")
        other="archive/pc/mod/external.xl"
        safe(game,other).write_bytes(b"untouched mod")
        plan=dict(before=original,after=replacement,required_files=[row(game,other)],ifp_files=[],archivexl_files=[],
                  preferences=[],saved_files=transaction.snapshot(saves),archive_environment=transaction.archive_environment(game))
        guard=lambda:None
        interrupt=case=="interrupted replacement"
        try:
            transaction.install(plan,game,saves,PACKAGE,recovery,guard,fail_after=1 if interrupt else None)
        except RuntimeError as error:
            require(interrupt and str(error)=="Fixture interruption after replacement 1",str(error))
        else:
            require(not interrupt,"Interruption did not occur")
            if case=="independently changed target":
                target.write_bytes(b"independent edit")
                try:
                    transaction.recover(plan,game,saves,recovery,guard)
                except RuntimeError as error:
                    require("Unknown target drift" in str(error) and target.read_bytes()==b"independent edit",str(error))
                else:
                    raise RuntimeError("Recovery replaced independently changed bytes")
            else:
                transaction.recover(plan,game,saves,recovery,guard)
        if case!="independently changed target":
            verify_rows(game,original)
        verify_rows(recovery/"old",original)
        transaction.verify_protected(plan,game,saves)
    write(FIXTURES,dict(status="PASS",verification_sha256=sha(QA),cases=cases))
    print("Three archive replacement and recovery fixtures passed.")


def proofs():
    handoffs=HERE/"handoffs.json"
    checks=read(handoffs)
    require(checks["status"]=="PASS" and checks["verification_sha256"]==sha(QA),"Saved handoff checks do not match")
    sources=[QA,FIXTURES,handoffs,HERE/"check_handoffs.py",HERE/"manage.py",HERE/"providers.ps1",Path(transaction.__file__),Path(sys.modules[external.__module__].__file__)]
    return {str(path):sha(path) for path in sources}


def prepare():
    transaction.closed()
    before,after,deps=candidate()
    verify_rows(GAME,before)
    req=read(FIXTURES)
    require(req["status"]=="PASS" and req["verification_sha256"]==sha(QA),"No matching rollback verification")
    require(not any(p.exists() for p in (PLAN,RECOVERY,INSTALLED)),"Fresh installation plan required")
    fixed={k:deps[k] for k in ("required_files","archivexl_files","ifp_files")}
    for rows in fixed.values():
        verify_rows(GAME,rows)
    plan=dict(before=before,after=after,baseline=BASE_SHA,proofs=proofs(),providers=providers(False),
              archive_environment=transaction.archive_environment(GAME),external=external(GAME,{r["path"] for r in before}),
              preferences=[row(GAME,r["path"]) for r in deps["preferences_at_install"]],saved_files=transaction.snapshot(SAVES),**fixed)
    transaction.closed()
    write(PLAN,plan)
    print("Prepared installation "+sha(PLAN))


def apply(action,digest):
    transaction.closed()
    require(len(digest)==64 and sha(PLAN)==digest,"Invalid installation plan hash")
    before,after,_=candidate()
    plan=read(PLAN)
    require(plan["baseline"]==BASE_SHA and plan["before"]==before and plan["after"]==after and plan["proofs"]==proofs(),"Plan input drift")
    managed={r["path"] for r in before}
    def environment(installed):
        require(external(GAME,managed)==plan["external"],"External mod drift")
        result=providers(installed)
        transaction.closed()
        return result
    if action=="recover":
        require(read(RECOVERY/"prepared.json")["paths"]==[ARCHIVE] and not (RECOVERY/"recovered.json").exists(),"No pending recovery")
        plan["saved_files"]=transaction.snapshot(SAVES)
        plan["preferences"]=[row(GAME,r["path"]) for r in plan["preferences"]]
        transaction.recover(plan,GAME,SAVES,RECOVERY,transaction.closed)
        write(RECOVERY/"recovered.json",dict(status="RESTORED_PREDECESSOR_VERIFIED"))
        return
    if action=="install":
        require(environment(False)==plan["providers"],"Pre-install provider drift")
        transaction.install(plan,GAME,SAVES,PACKAGE,RECOVERY,transaction.closed,verify_after=lambda:environment(True))
        print("Installed and checked the archive.")
        return
    verify_rows(GAME,after)
    transaction.verify_protected(plan,GAME,SAVES)
    provider=environment(True)
    old=[r for r in before if r["path"]==ARCHIVE]
    verify_rows(RECOVERY/"old",old)
    receipt=read(RECOVERY/"installed.json")
    require(receipt["status"]=="INSTALLED_VERIFIED" and receipt["changed_paths"]==[ARCHIVE],"Recovery receipt drift")
    if not INSTALLED.exists():
        prior,items=read(BASE),{r["path"]:r for r in after}
        write(INSTALLED,dict(status="INSTALLED_VERIFIED",recorded_utc=datetime.now(timezone.utc).isoformat(),
              game_root=str(GAME),save_root=str(SAVES),predecessor_manifest=str(BASE),predecessor_manifest_sha256=BASE_SHA,
              core_files=[items[r["path"]] for r in prior["core_files"]],recap_companion=[items[r["path"]] for r in prior["recap_companion"]],
              changed_paths=[ARCHIVE],archive_source=str(PACK/"source"),archive_sha256=items[ARCHIVE]["sha256"],
              plan_sha256=digest,verification_sha256=sha(QA),providers=provider,
              installation_receipt=str(RECOVERY/"installed.json"),receipt_sha256=sha(RECOVERY/"installed.json"),
              rollback_backup=str(RECOVERY/"old"),verified_backups=old,protected_files=receipt["protected_files"],
              save_files_preserved=len(plan["saved_files"]),external_mod_files_preserved=len(plan["external"]),
              game_launches=0,save_writes=0,gameplay="PENDING"))
    reread=read(INSTALLED)
    require(reread["receipt_sha256"]==sha(RECOVERY/"installed.json") and reread["plan_sha256"]==digest,"Final receipt mismatch")
    print(f"Verified {len(after)} managed files, {len(plan['saved_files'])} save files, {len(plan['external'])} external files and rollback.")


if __name__=="__main__":
    parser=ArgumentParser()
    parser.add_argument("action",choices=("fixtures","prepare","install","verify","recover"))
    parser.add_argument("--plan-sha",default="")
    args=parser.parse_args()
    if args.action=="fixtures":
        fixtures()
    elif args.action=="prepare":
        prepare()
    else:
        apply(args.action,args.plan_sha)
