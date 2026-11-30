"""Deploy the staged recap and recover only its exact files if interrupted."""
import argparse
import os
import shutil
import tempfile
from datetime import datetime, timezone
from pathlib import Path

from stage_recap import ADDED, BASE, BASE_SHA, CHANGED, HERE, PLUGIN, baseline, build
import deploy as tx

ROOT = HERE / "candidate_01"
PACKAGE = ROOT / "package"
CORE = ROOT / "core_manifest.json"
OUT = HERE / "work/install_01"
PLAN = OUT / "install_plan.json"
RECOVERY = OUT / "recovery"
INSTALLED = HERE / "installed_manifest.json"

def need(test, message):
    if not test:
        raise RuntimeError(message)

def inputs():
    base, core = baseline(), build.read(CORE)
    need(core["baseline_sha256"] == BASE_SHA and core["status"] == "STAGED_OFFLINE", "Wrong candidate")
    need(build.sha(ROOT/"verification.json") == core["verification_sha256"] and build.read(ROOT/"verification.json")["status"]=="PASS", "Qualification changed")
    proof_path = Path(core["compile_assessment"])
    proof = build.read(proof_path)
    need(build.sha(proof_path) == core["compile_sha256"] and proof["status"]=="PASS" and
         build.sha(proof_path.parent/"cache/compiled.redscripts")==proof["compiled_sha256"], "Compilation changed")
    old = {r["path"]:r for r in base["core_files"]}
    new = {r["path"]:r for r in core["core_files"]}
    need(old.keys()==new.keys() and len(old)==51 and {k for k in old if old[k]!=new[k]}==set(CHANGED), "Unexpected core delta")
    need({r["path"] for r in core["recap_companion"]}==set(ADDED), "Unexpected plugin delta")
    need(build.sha(build.safe(build.GAME,build.EXE))==build.EXE_SHA, "Game binary changed")
    build.verify_rows(PACKAGE, core["core_files"]+core["recap_companion"])
    return base, core, dict(proof, auxiliary_inputs=proof["auxiliary"])

def plugin_folder(game):
    return build.safe(game, PLUGIN.rstrip("/"))

def publish_plugin(game, package, rows, guard):
    target = plugin_folder(game)
    need(not target.exists(), "An existing startup recap plugin already occupies the target")
    build.plain(target.parent)
    target.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix=".ptfr_recap_", dir=target.parent) as tmp:
        incoming = Path(tmp)/"PTFR_StartupRecap"
        incoming.mkdir()
        for row in rows:
            src = build.safe(package,row["path"])
            dst = incoming/src.name
            shutil.copyfile(src,dst)
            need(build.sha(dst)==row["sha256"], "Plugin staging drift")
        guard()
        build.plain(target)
        need(not target.exists(), "Plugin target appeared")
        os.rename(incoming, target)

def withdraw_plugin(game, rows):
    target = plugin_folder(game)
    if not target.exists(): return
    need({p.name for p in target.iterdir()}=={Path(r["path"]).name for r in rows}, "Unrecognized files inside recap plugin directory")
    build.verify_rows(game, rows)
    for row in rows: build.safe(game,row["path"]).unlink()
    target.rmdir()

def recover(plan, game, saves, backup, guard):
    guard()
    old = {r["path"]:r for r in plan["before"]}
    new = {r["path"]:r for r in plan["after"]}
    build.verify_rows(backup/"old", [old[name] for name in CHANGED])
    for name in CHANGED:
        need(build.row(game,name) in (old[name],new[name]), f"Unknown changes to {name}")
    if plugin_folder(game).exists():
        build.verify_rows(game,plan["companion"])
        need({p.name for p in plugin_folder(game).iterdir()} == {Path(n).name for n in ADDED}, "Unexpected companion content")
    for name in reversed(CHANGED):
        if build.row(game,name)==new[name]:
            tx.replace(build.safe(backup/"old",name),build.safe(game,name),new[name],old[name],guard)
    guard()
    withdraw_plugin(game,plan["companion"])
    build.verify_rows(game,plan["before"])
    tx.verify_protected(plan,game,saves)

def transaction(plan, game, saves, package, backup, guard, fault=0, after=None):
    guard()
    build.verify_rows(game,plan["before"])
    build.verify_rows(package,plan["after"]+plan["companion"])
    tx.verify_protected(plan,game,saves)
    need(not plugin_folder(game).exists(), "Plugin destination is occupied")
    backup.mkdir(parents=True,exist_ok=False)
    old = {r["path"]:r for r in plan["before"]}
    new = {r["path"]:r for r in plan["after"]}
    for name in CHANGED:
        dst = build.safe(backup/"old",name)
        dst.parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(build.safe(game,name),dst)
    build.verify_rows(backup/"old",[old[n] for n in CHANGED])
    build.write(backup/"prepared.json",{"old":[old[n] for n in CHANGED],"new":[new[n] for n in CHANGED],"added":plan["companion"]})
    try:
        publish_plugin(game,package,plan["companion"],guard)
        if fault==1: raise InterruptedError("fixture")
        for index,name in enumerate(CHANGED,2):
            tx.replace(build.safe(package,name),build.safe(game,name),old[name],new[name],guard)
            if fault==index: raise InterruptedError("fixture")
        guard()
        build.verify_rows(game,plan["after"]+plan["companion"])
        tx.verify_protected(plan,game,saves)
        if after: after()
        build.write(backup/"installed.json",dict(status="INSTALLED_VERIFIED",core_files=len(plan["after"]),
                    companion_files=len(plan["companion"]),save_files_preserved=len(plan["saved_files"]),
                    protected_files=len({r["path"] for k in ("required_files","archivexl_files","ifp_files","preferences") for r in plan[k]}),
                    protected_archive_providers=len(plan["archive_environment"]["archives"]), changed_paths=list(CHANGED+ADDED)))
    except Exception:
        recover(plan,game,saves,backup,guard)
        build.write(backup/"recovered.json",{"status":"RESTORED_PREDECESSOR_VERIFIED"})
        raise

def fixture_checks(base,core):
    tests=[]
    for fault in range(len(CHANGED)+2):
        test = OUT/"fixtures"/str(fault)
        game, saves, backup = (test/d for d in ("game","saves","recovery"))
        old=[r for r in base["core_files"] if r["path"] in CHANGED]
        new=[r for r in core["core_files"] if r["path"] in CHANGED]
        for r in old:
            dst=build.safe(game,r["path"]); dst.parent.mkdir(parents=True,exist_ok=True)
            shutil.copyfile(build.safe(build.GAME,r["path"]),dst)
        saves.mkdir(); (saves/"sentinel").write_bytes(b"unchanged save fixture")
        config=dict(before=old,after=new,companion=core["recap_companion"],required_files=[],archivexl_files=[],
                    ifp_files=[],preferences=[],archive_environment=tx.archive_environment(game),saved_files=tx.snapshot(saves))
        try: transaction(config,game,saves,PACKAGE,backup,lambda:None,fault=fault)
        except InterruptedError:
            need(fault>0 and build.read(backup/"recovered.json")["status"]=="RESTORED_PREDECESSOR_VERIFIED","Recovery fixture failed")
        else:
            need(fault==0,"Expected interruption")
            recover(config,game,saves,backup,lambda:None)
        build.verify_rows(game,old)
        need(not plugin_folder(game).exists(),"Plugin remained after recovery")
        tests.append("install_and_rollback" if not fault else f"interrupt_after_{fault}")
    build.write(OUT/"fixture_results.json",dict(status="PASS",cases=tests))

def prepare():
    tx.closed()
    base,core,proof=inputs()
    build.verify_rows(build.GAME,base["core_files"])
    tx.compare_sources(proof,"installed")
    prior = Path(base["installation_plan"])
    env = tx.archive_environment(build.GAME)
    need(build.sha(prior)==base["installation_plan_sha256"] and env==build.read(prior)["archive_environment"],"Provider inventory changed")
    need(not plugin_folder(build.GAME).exists(),"Plugin path already in use")
    OUT.mkdir(parents=True,exist_ok=False)
    fixture_checks(base,core)
    plan=dict(game_root=str(build.GAME),save_root=str(tx.SAVES),package_root=str(PACKAGE),
              core_sha256=build.sha(CORE),baseline_sha256=BASE_SHA,fixtures_sha256=build.sha(OUT/"fixture_results.json"),
              before=base["core_files"],after=core["core_files"],companion=core["recap_companion"],
              paths=list(CHANGED+ADDED),archive_environment=env,required_files=base["required_files"],
              archivexl_files=base["archivexl_files"],ifp_files=base["ifp_files"],
              preferences=[build.row(build.GAME,r["path"]) for r in base["preferences_at_install"]],saved_files=tx.snapshot(tx.SAVES))
    tx.verify_protected(plan,build.GAME,tx.SAVES)
    build.write(PLAN,plan)
    print(f"Prepared {build.sha(PLAN)}, {len(plan['saved_files'])} save files, five recovery cases passed")

def apply(action,digest):
    tx.closed()
    base,core,proof=inputs()
    plan=build.read(PLAN)
    need(build.sha(PLAN)==digest and plan["core_sha256"]==build.sha(CORE) and plan["baseline_sha256"]==BASE_SHA and
         (plan["game_root"],plan["save_root"],plan["package_root"])==(str(build.GAME),str(tx.SAVES),str(PACKAGE)) and
         plan["before"]==base["core_files"] and plan["after"]==core["core_files"] and plan["companion"]==core["recap_companion"]
         and plan["fixtures_sha256"]==build.sha(OUT/"fixture_results.json"),"Installation plan mismatch")
    if action=="rollback":
        recover(plan,build.GAME,tx.SAVES,RECOVERY,tx.closed)
        build.write(RECOVERY/"rolled_back.json",dict(status="RESTORED_PREDECESSOR_VERIFIED"))
        return
    if action=="install":
        tx.compare_sources(proof,"installed")
        transaction(plan,build.GAME,tx.SAVES,PACKAGE,RECOVERY,tx.closed,after=lambda:tx.compare_sources(proof,"compiled"))
    build.verify_rows(build.GAME,plan["after"]+plan["companion"])
    build.verify_rows(RECOVERY/"old",[r for r in plan["before"] if r["path"] in CHANGED])
    tx.compare_sources(proof,"compiled")
    tx.verify_protected(plan,build.GAME,tx.SAVES)
    receipt=RECOVERY/"installed.json"
    record=build.read(receipt)
    need(record["status"]=="INSTALLED_VERIFIED","Missing receipt")
    if not INSTALLED.exists():
        installed=dict(base,schema="PTFR_INSTALLED_STARTUP_RECAP_V1", core_epoch="STARTUP_RECAP",
              recorded_utc=datetime.now(timezone.utc).isoformat(),predecessor_manifest=str(BASE),predecessor_manifest_sha256=BASE_SHA,
              core_manifest=str(CORE),core_manifest_sha256=build.sha(CORE),core_files=core["core_files"],recap_companion=plan["companion"],
              required_files=base["required_files"]+plan["companion"],changed_paths=plan["paths"],
              compile_assessment=core["compile_assessment"],compile_assessment_sha256=core["compile_sha256"],
              verification=str(ROOT/"verification.json"),verification_sha256=core["verification_sha256"],
              installation_plan=str(PLAN),installation_plan_sha256=digest,installation_receipt=str(receipt),installation_receipt_sha256=build.sha(receipt),
              rollback_backup=str(RECOVERY/"old"),rollback_verified=True,preferences_at_install=plan["preferences"],
              save_files_preserved=record["save_files_preserved"],gameplay="PENDING_FIRST_LOAD_TEST")
        slots={r["path"]:r["sha256"] for r in plan["saved_files"]}
        for n in (2,13,16): installed[f"autosave_{n}_sha256"]=slots.get(f"AutoSave-{n}/sav.dat")
        build.write(INSTALLED,installed)
    need(build.read(INSTALLED)["installation_receipt_sha256"]==build.sha(receipt),"Manifest mismatch")
    print(record)

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("action",choices=("prepare","install","verify","rollback"))
    parser.add_argument("--plan-sha")
    args=parser.parse_args()
    if args.action=="prepare": prepare()
    else: apply(args.action,args.plan_sha)
