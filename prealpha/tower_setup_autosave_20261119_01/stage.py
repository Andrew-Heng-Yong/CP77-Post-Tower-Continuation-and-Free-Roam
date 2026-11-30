"""Stage setup autosave suppression on the verified setup debug build."""

import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "misty_rooftop_seat_20261117_01"))
import build

BASE = HERE.parent / "cyberware_optics_20261119_01/installed_manifest.json"
BASE_SHA = "68352A133FD2BAC9EFAC0CAF771C398B55BC60F7D809DEB993818517A510E1A1"
BASE_CORE_SHA = "82F0C4D2276116A53705A3424684B83A3187935CB4BF22741832548D43D95FA4"
DONOR = HERE.parent / "tower_setup_debug_log_20261119_01/candidate_01"
DONOR_SHA = "D123A60AE3525A00D7C798ACF976AE8985C36009654FB6DEAE8B33DD9C4B766E"
REDS = "r6/scripts/PTFR_Consolidated/PTFR_LoadingCoverLC1.reds"
LUA = "bin/x64/plugins/cyber_engine_tweaks/mods/PTFR_PreAlpha/init.lua"


def main():
    if build.sha(BASE) != BASE_SHA:
        raise RuntimeError("Installed optics manifest changed")
    base = build.read(BASE)
    core = Path(base["core_manifest"])
    if build.sha(core) != BASE_CORE_SHA or build.read(core)["core_files"] != base["core_files"]:
        raise RuntimeError("Wrong installed core")
    protected = base["required_files"] + base["archivexl_files"] + base["ifp_files"]
    build.verify_rows(build.GAME, base["core_files"] + protected)
    if build.sha(build.safe(build.GAME, build.EXE)) != build.EXE_SHA:
        raise RuntimeError("Unexpected native game version")

    manifest_path = DONOR / "core_manifest.json"
    if build.sha(manifest_path) != DONOR_SHA:
        raise RuntimeError("Staged setup debug manifest changed")
    donor = build.read(manifest_path)
    before = donor["core_files"]
    if donor["baseline_sha256"] != BASE_SHA or donor["changed_paths"] != [REDS]:
        raise RuntimeError("Wrong staged parent")
    build.verify_rows(DONOR / "package", before)

    sources = {name: build.safe(HERE, "source/" + Path(name).name) for name in (REDS, LUA)}
    work = HERE / "work/stage_01"
    work.mkdir(parents=True, exist_ok=False)
    compile_path = work / "compile/assessment.json"
    build.REDS = REDS
    result = build.compile_overlay(sources[REDS], compile_path.parent)
    build.verify_rows(build.GAME, base["core_files"] + protected)
    build.verify_rows(DONOR / "package", before)

    candidate = HERE / "candidate_01"
    candidate.mkdir(exist_ok=False)
    package = candidate / "package"
    rows = []
    for previous in before:
        name = previous["path"]
        target = build.safe(package, name)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(sources.get(name) or build.safe(DONOR / "package", name), target)
        actual = build.row(package, name)
        if (actual != previous) != (name in sources):
            raise RuntimeError(f"Unexpected staged change: {name}")
        rows.append(actual)
    build.verify_rows(package, rows)
    build.write(candidate / "core_manifest.json", {
        "status": "STAGED_OFFLINE",
        "baseline_sha256": BASE_SHA,
        "installed_candidate_sha256": BASE_CORE_SHA,
        "predecessor_candidate_sha256": DONOR_SHA,
        "core_files": rows,
        "changed_paths": list(sources),
        "compile_assessment_sha256": build.sha(compile_path),
        "registered_sources": result["registered_sources"],
        "gameplay": "pending",
        "game_writes": 0,
        "save_writes": 0,
    })
    print(f"Staged {len(rows)} Core files and compiled {result['registered_sources']} sources.")


if __name__ == "__main__":
    main()
