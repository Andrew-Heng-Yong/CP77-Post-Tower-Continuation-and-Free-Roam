"""Compile the installed script inventory and stage the four private UI resources."""
import json
import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
WS = HERE.parents[1]
PREV = HERE.parent / "setup_perk_equipment_20261119_01"
sys.path.insert(0, str(HERE.parent))
from setup_perk_equipment_20261119_01.stage import build, compile_scripts

BASE = PREV / "installed_manifest.json"
BASE_SHA = "E84FE91030EA0592925A82EFB29B8008FED4B04BB8981F6BD970257A36FD2A0D"
SOURCE = PREV / "candidate_01/package"
SCRIPT = "r6/scripts/PTFR_Consolidated/PTFR_LoadingCoverLC1.reds"
TWEAK = "r6/tweaks/TowerContinued_PreAlpha.yaml"
PLUGIN = "red4ext/plugins/PTFR_StartupRecap/"
ADDED = (PLUGIN + "PTFR_StartupRecap.dll", PLUGIN + "LICENSES.txt")
CHANGED = (build.ARCHIVE, SCRIPT, TWEAK)
PACK = HERE / "work/pack_02"
TWEAK_TEXT = r'''
# First-load presentation selected by the pregame save controller.
InitLoadingScreen.PTFRArasakaRecap:
  $base: InitLoadingScreen.Ep1LoadingScreenAfterQ305a
  loadingScreenResource: towercontinued\ui\startup_recap\arasaka.inkwidget
  firstAnimLibraryName: ptfr_arasaka
  secondAnimLibraryName: ptfr_arasaka
  thirdAnimLibraryName: ptfr_arasaka
'''

def baseline():
    if build.sha(BASE) != BASE_SHA: raise ValueError("Unexpected installed baseline manifest")
    base = build.read(BASE)
    if build.sha(PREV / "candidate_01/core_manifest.json") != base["core_manifest_sha256"]: raise ValueError("Baseline candidate changed")
    build.verify_rows(SOURCE, base["core_files"])
    return base

def overlay():
    old = (SOURCE / SCRIPT).read_bytes()
    return old + b"\n" + (HERE / "StartupRecap.reds").read_bytes()

def compile_menu(attempt):
    root = HERE / "work" / ("compile_" + attempt)
    root.mkdir(exist_ok=False)
    package = root / "inputs"
    rows = []
    for row in baseline()["core_files"]:
        name = row["path"]
        if not name.endswith(".reds"): continue
        dest = package / name
        dest.parent.mkdir(exist_ok=True, parents=True)
        if name == SCRIPT: dest.write_bytes(overlay())
        else: shutil.copyfile(SOURCE / name, dest)
        rows.append(build.row(package, name))
    proof = compile_scripts(package, rows, root)
    print("Compiled", proof["registered_sources"], "registered scripts")

def stage(attempt):
    from verify import verify_media
    b = baseline()
    proof_path = HERE / "work" / ("compile_" + attempt) / "assessment.json"
    proof = build.read(proof_path)
    assert proof["compiled"][SCRIPT] == __import__("hashlib").sha256(overlay()).hexdigest().upper()
    media = verify_media()
    packed = build.read(PACK / "readback.json")
    assert packed["added"] == 4 and packed["preserved"] == 1772
    package = HERE / "candidate_01/package"
    package.mkdir(exist_ok=False, parents=True)
    names = [r["path"] for r in b["core_files"]]
    for name in names:
        dest = package / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        if name == SCRIPT: dest.write_bytes(overlay())
        elif name == TWEAK: dest.write_bytes((SOURCE / name).read_bytes() + TWEAK_TEXT.encode())
        elif name == build.ARCHIVE: shutil.copyfile(PACK / "zzzz_PTFR_Combined.archive", dest)
        else: shutil.copyfile(SOURCE / name, dest)
    (package / PLUGIN).mkdir(parents=True)
    shutil.copyfile(HERE / "work/native-build/PTFR_StartupRecap.dll", package / ADDED[0])
    sdk = WS / "research/framework_pr63_01/codeware/vendor/RED4ext.SDK"
    licenses = [(HERE / "work/lz4/lib/LICENSE").read_text(), (sdk / "LICENSE.md").read_text()]
    (package / ADDED[1]).write_text("\n\n".join(licenses), encoding="utf-8")
    rows = [build.row(package, n) for n in sorted(names+list(ADDED))]
    assert {r["path"] for r in rows if r not in b["core_files"]} == set(CHANGED + ADDED)
    verify = dict(status="PASS", media=media, archive=packed, registered_scripts=proof["registered_sources"],
                  saves=build.read(HERE/"work/save-check.json"))
    build.write(package.parent/"verification.json", verify)
    build.write(package.parent/"core_manifest.json", dict(status="STAGED_OFFLINE", baseline_sha256=BASE_SHA,
                core_files=[r for r in rows if r["path"] in names], recap_companion=[r for r in rows if r["path"] in ADDED],
                changed_paths=sorted(CHANGED), added_paths=sorted(ADDED),
                compile_assessment=str(proof_path), compile_sha256=build.sha(proof_path),
                verification_sha256=build.sha(package.parent/"verification.json")))
    print("Staged", len(rows), "files")

if __name__ == "__main__":
    {"compile":compile_menu, "stage":stage}[sys.argv[1]](sys.argv[2])
