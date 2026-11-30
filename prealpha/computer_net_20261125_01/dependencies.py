"""Record the active framework versions and the existing, reviewed Atelier integration."""
from stage import BASE, COMPILE, GAME, HERE, WORK, read, require, row, safe, sha, write

PREVIOUS_DEPS=HERE.parent/"tower_startup_recap_20261119_01/installed_manifest.json"
PREVIOUS_SHA="9E3F58722FF81DCF2850F942A9F6A26F290123B6481F31DC4A6D5D7CCDDCED9C"
ENVIRONMENT=WORK/"dependencies.json"


def capture():
    require(sha(PREVIOUS_DEPS)==PREVIOUS_SHA,"Reference dependency list changed")
    previous=read(PREVIOUS_DEPS)
    require(previous["game_root"]==str(GAME) and previous["save_root"]==read(BASE)["save_root"],"Different installation roots")
    groups={name:[row(GAME,r["path"]) for r in previous[name]] for name in ("required_files","archivexl_files","ifp_files")}
    differences={}
    for group,rows in groups.items():
        for old,current in zip(previous[group],rows,strict=True):
            if (old["bytes"],old["sha256"])!=(current["bytes"],current["sha256"]):
                differences[current["path"]]={"previous":old["sha256"],"current":current["sha256"]}
    require(all(p.startswith(("red4ext/","bin/x64/plugins/cyber_engine_tweaks.asi")) for p in differences),
            "Changed dependency outside the observed framework updates")
    recent=max((GAME/"red4ext/logs").glob("red4ext-*.log"),key=lambda f:f.stat().st_mtime)
    loaded=[line.strip() for line in recent.read_text(encoding="utf-8-sig").splitlines() if "has been loaded" in line and
            any(("] "+name+" (version:") in line for name in ("ArchiveXL","Codeware","TweakXL"))]
    require(len(loaded)==3,"Current framework load not confirmed")
    data=dict(**groups,game_root=str(GAME),save_root=previous["save_root"],previous_manifest_sha256=PREVIOUS_SHA,
              changed_since_reference=differences,registered_sources=read(COMPILE/"assessment.json")["registered_sources"],
              framework_log=recent.name,framework_log_sha256=sha(recent),loaded=loaded,
              preferences_at_install=[row(GAME,r["path"]) for r in previous["preferences_at_install"]])
    write(ENVIRONMENT,data)
    print(f"Recorded current framework inputs, including {len(differences)} updated files.")


if __name__=="__main__":
    capture()
