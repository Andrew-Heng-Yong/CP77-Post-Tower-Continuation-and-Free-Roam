"""Install the two user-downloaded Anywhere ZIPs as verified, additive game files."""
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import sys
from zipfile import ZipFile

HERE=Path(__file__).resolve().parent
WORK=HERE/"work"
PAYLOAD=WORK/"payload"
DOWNLOADS=Path.home()/"Downloads"
TOWER=HERE.parent/"computer_net_20261125_01/installed_manifest.json"
TOWER_SHA="3E5E4CFFF98126BBAD2C4AAA09D7FA201C156E183C9DFD850EBF9F184CF93156"
sys.path.insert(0,str(HERE.parent/"misty_rooftop_seat_20261117_01"))
from build import GAME,compiler_sources,read,row,safe,sha,verify_rows,write
from deploy import closed

ARCHIVES={
    "Computer Anywhere 12520 2.2.1 2026-09-12T02-13Z hF7PF47Wt.zip":(
        "C74B6E95CE7FE072BC94B05C2E2306C6C6029DE6DDFD1E55DEB63FDA8083D9F5",
        ("archive/pc/mod/ComputerAnywhere.archive","archive/pc/mod/ComputerAnywhere.archive.xl",
         "r6/tweaks/ComputerAnywhere.yaml","r6/scripts/liftcheck.reds")),
    "Radial Menu Upgrade for Anywhere mods 26764 1.3.1 2026-10-27T02-38Z psSjsvvho.zip":(
        "0DE7C3B1EB01A59CC6BBF1B3EE9BE5A289A42DD5B3732B68517AC35EE36AF3EF",
        ("archive/pc/mod/#AnywhereLogic.archive","archive/pc/mod/#AnywhereLogic.archive.xl",
         "r6/tweaks/AnywhereLogic/AnywhereLogic.yaml","r6/scripts/AnywhereLogic/AnywhereLogic.reds")),
}
PLAN=WORK/"plan.json"
CHECK=WORK/"providers.json"
RECEIPT=HERE/"installed.json"


def require(value,message):
    if not value:
        raise RuntimeError(message)


def tower_files():
    require(sha(TOWER)==TOWER_SHA,"Different Tower baseline")
    tower=read(TOWER)
    require(Path(tower["game_root"])==GAME,"Different game installation")
    return tower["core_files"]+tower["recap_companion"]


def zip_rows(stage=False):
    result=[]
    for filename,(digest,wanted) in ARCHIVES.items():
        package=safe(DOWNLOADS,filename)
        require(sha(package)==digest,"Changed downloaded ZIP: "+filename)
        with ZipFile(package) as archive:
            members=[m for m in archive.infolist() if not m.is_dir()]
            require(sorted(m.filename for m in members)==sorted(wanted),"Unexpected ZIP members")
            for m in members:
                data=archive.read(m)  # verifies this member's CRC
                expected=dict(path=m.filename,bytes=len(data),sha256=hashlib.sha256(data).hexdigest().upper())
                if stage:
                    file=safe(PAYLOAD,m.filename)
                    file.parent.mkdir(parents=True,exist_ok=True)
                    with file.open("xb") as output:
                        output.write(data)
                result.append(expected)
    require(len(result)==len({r["path"].casefold() for r in result})==8,"Duplicate target")
    return result


def compile_scripts(rows):
    files=compiler_sources()
    registry=safe(GAME,"r6/logs/redscript_rCURRENT.log").read_text(encoding="utf-8-sig")
    registered=[Path(line.strip()) for line in registry.splitlines() if line.strip().lower().endswith(".reds")]
    require("Compilation complete" in registry and
            {p if p.is_absolute() else GAME/"r6/scripts"/p for p in registered}==set(files.values()),
            "Installed compiler registry differs from source inventory")
    baseline={p:sha(f) for p,f in files.items()}
    for r in rows:
        if r["path"].endswith(".reds"):
            require(r["path"] not in files,"Existing script at "+r["path"])
            files[r["path"]]=safe(PAYLOAD,r["path"])
    compile_dir=WORK/"compile"
    scripts=compile_dir/"scripts"
    cache=compile_dir/"cache"
    cache.mkdir(parents=True,exist_ok=False)
    for name,src in files.items():
        dst=safe(scripts,name)
        dst.parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(src,dst)
    for name in ("final.redscripts","final.redscripts.ts"):
        shutil.copyfile(safe(GAME,"r6/cache/"+name),cache/name)
    paths=compile_dir/"compile_paths.txt"
    paths.write_bytes(b"")
    image=cache/"compiled.redscripts"
    compiler=safe(GAME,"engine/tools/scc.exe")
    args=[compiler,"-compile",scripts,"-compilePathsFile",paths,"-customCacheDir",cache,"-outputCacheFile",image,cache/"final.redscripts"]
    run=subprocess.run(args,cwd=compile_dir,capture_output=True,encoding="utf-8",errors="replace",
                       timeout=180,creationflags=subprocess.CREATE_NO_WINDOW)
    log=run.stdout+run.stderr
    (compile_dir/"scc.log").write_text(log,encoding="utf-8")
    require(run.returncode==0 and "Compilation complete" in log and image.is_file(),log[-2800:])
    return dict(installed_sources=baseline,total=len(files),compiled_sha256=sha(image))


def stage():
    verify_rows(GAME,tower_files())
    PAYLOAD.mkdir(parents=True,exist_ok=False)
    rows=zip_rows(stage=True)
    verify_rows(PAYLOAD,rows)
    require(all(not safe(GAME,r["path"]).exists() for r in rows),"An installation target is already in use")
    compiled=compile_scripts(rows)
    deps=[row(GAME,p) for p in (
        "archive/pc/mod/zDeceptiousQuestCore.archive","archive/pc/mod/zDeceptiousQuestCore.archive.xl",
        "red4ext/RED4ext.dll","red4ext/plugins/ArchiveXL/ArchiveXL.dll","red4ext/plugins/TweakXL/TweakXL.dll",
        "engine/tools/scc.exe","r6/cache/final.redscripts","r6/cache/final.redscripts.ts")]
    write(PLAN,dict(files=rows,compiled=compiled,dependencies=deps,tower_manifest=TOWER_SHA))
    print(f"Staged {len(rows)} files and compiled {compiled['total']} scripts.")


def check_assets():
    import re

    scan_file = WORK / "provider_scan.json"
    scan = read(scan_file)
    packed = {r["key"]: r for r in scan["packed"]}
    require(len(packed) == len(scan["packed"]), "Both downloads supply the same resource")
    by_name = {r["name"]: r["archive"] for r in packed.values()}
    for archive, block in scan["streaming_blocks"].items():
        require(by_name.get(block) == archive, "Missing registered streaming block")

    wheel = r"base\gameplay\gui\widgets\radial_wheel\radial_wheel.inkwidget"
    slot = r"base\quest\deceptious_quests\deceptious_quest_23.questphase"
    core_block = r"base\journal\deceptiousquestcore.streamingblock"
    core = "archive/pc/mod/zDeceptiousQuestCore.archive"
    native = 0
    for r in scan["existing"]:
        name, archive = r["name"], r["archive"]
        if archive == core and name in (slot, core_block):
            continue
        radial = name == wheel and archive == "archive/pc/content/basegame_1_engine.archive"
        localized = (re.fullmatch(r"base\\localization\\[a-z-]+\\subtitles\\open_world\\scenes\\playing_games_chat_005\.json", name)
                     and re.fullmatch(r"archive/pc/content/lang_[a-z-]+_text\.archive", archive))
        require(radial or localized, "Additional archive provider: " + str(r))
        native += 1
    require(all(sum(r["archive"] == core and r["name"] == name for r in scan["existing"]) == 1
                for name in (slot, core_block)), "Required quest core resources differ")
    require(by_name.get(slot) == "ComputerAnywhere.archive" and by_name.get(wheel) == "#AnywhereLogic.archive",
            "Required quest phase or wheel widget missing")
    require(all(ref["depot"] in by_name or ref["depot"] == core_block for ref in scan["refs"]),
            "Missing dependency for a download")
    for owner, expected_nodes in (("core", 3), ("computer", 12)):
        path = WORK / (owner + "_slot.questphase")
        source = next(r for r in (scan["existing"] if owner == "core" else scan["packed"]) if r["name"] == slot)
        require(sha(path) == source["sha256"], "Different extracted phase")
        graph = read(path.with_suffix(".questphase.json"))["Data"]["RootChunk"]["graph"]["Data"]
        require(len(graph["nodes"]) == expected_nodes, "Different quest core slot structure")

    write(CHECK, dict(status="PASS", scan_sha256=sha(scan_file), installed_archives=scan["installed_archives"],
                      new_package_members=len(packed), native_asset_overlaps=native,
                      shared_mod_resource=slot, streaming_blocks=scan["streaming_blocks"]))
    print(f"Checked {len(packed)} resources against {scan['installed_archives']} installed archives.")


def install():
    from uuid import uuid4
    closed()
    plan=read(PLAN)
    checks=read(CHECK)
    require(not RECEIPT.exists() and checks["status"]=="PASS","Missing provider checks or already installed")
    require(sha(WORK/"provider_scan.json")==checks["scan_sha256"],"Changed provider evidence")
    require(plan["files"]==zip_rows() and plan["tower_manifest"]==TOWER_SHA,"Downloaded payload changed")
    verify_rows(GAME,tower_files()+plan["dependencies"])
    require({p:sha(src) for p,src in compiler_sources().items()}==plan["compiled"]["installed_sources"],"Compiler inputs changed")
    verify_rows(PAYLOAD,plan["files"])
    require(all(not safe(GAME,r["path"]).exists() for r in plan["files"]),"Target appeared after staging")
    require(plan["compiled"]["compiled_sha256"]==sha(WORK/"compile/cache/compiled.redscripts"),"Offline compile changed")
    # Publish each complete file with Windows' no-replacement rename. Roll back only
    # files created by this operation whose current bytes still match the package.
    published=[]
    try:
        for r in plan["files"]:
            dest=safe(GAME,r["path"])
            dest.parent.mkdir(parents=True,exist_ok=True)
            path=safe(GAME,dest.parent.relative_to(GAME).as_posix()+"/.anywhere-"+uuid4().hex+".tmp")
            try:
                with path.open("xb") as f, safe(PAYLOAD,r["path"]).open("rb") as src:
                    shutil.copyfileobj(src,f)
                require(sha(path)==r["sha256"],"Incomplete copy: "+r["path"])
                closed()
                os.rename(path,safe(GAME,r["path"]))
                published.append(r)
            finally:
                path.unlink(missing_ok=True)
        verify_rows(GAME,plan["files"]+tower_files()+plan["dependencies"])
        require({p:sha(src) for p,src in compiler_sources().items()}==
                (plan["compiled"]["installed_sources"]|{r["path"]:r["sha256"] for r in published if r["path"].endswith(".reds")}),
                "Installed scripts differ from compiled inputs")
        write(RECEIPT,dict(status="INSTALLED_VERIFIED",game_root=str(GAME),files=published,zip_sha256={k:v[0] for k,v in ARCHIVES.items()},
              dependencies=plan["dependencies"],compiled_scripts=plan["compiled"]["total"],compile_sha256=plan["compiled"]["compiled_sha256"],
              archive_checks=checks,tower_sha256=TOWER_SHA,overwritten_files=0,game_launches=0,save_writes=0))
    except Exception:
        for r in reversed(published):
            target=safe(GAME,r["path"])
            if target.is_file() and sha(target)==r["sha256"]:
                target.unlink()
        raise
    print(f"Verified all {len(published)} installed files against the two ZIPs.")


if __name__=="__main__":
    {"stage":stage,"check":check_assets,"install":install}[sys.argv[1]]()
