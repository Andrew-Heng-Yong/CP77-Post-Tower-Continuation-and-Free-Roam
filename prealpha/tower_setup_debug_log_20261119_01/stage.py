"""Stage the loading-cover diagnostics against the verified installed beta."""

import shutil
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "misty_rooftop_seat_20261117_01"))
import build

BASE = HERE.parent / "cyberware_optics_20261119_01/installed_manifest.json"
BASE_SHA = "68352A133FD2BAC9EFAC0CAF771C398B55BC60F7D809DEB993818517A510E1A1"
BASE_CORE_SHA = "82F0C4D2276116A53705A3424684B83A3187935CB4BF22741832548D43D95FA4"
REDS = "r6/scripts/PTFR_Consolidated/PTFR_LoadingCoverLC1.reds"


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

    source = build.safe(HERE, "source/" + Path(REDS).name)
    work = HERE / "work/stage_01"
    work.mkdir(parents=True, exist_ok=False)
    compile_path = work / "compile/assessment.json"
    build.REDS = REDS
    result = build.compile_overlay(source, compile_path.parent)

    candidate = HERE / "candidate_01"
    candidate.mkdir(exist_ok=False)
    package = candidate / "package"
    rows = []
    for previous in base["core_files"]:
        name = previous["path"]
        target = build.safe(package, name)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source if name == REDS else build.safe(build.GAME, name), target)
        actual = build.row(package, name)
        if (actual != previous) != (name == REDS):
            raise RuntimeError(f"Unexpected staged change: {name}")
        rows.append(actual)
    build.verify_rows(build.GAME, base["core_files"] + protected)
    build.verify_rows(package, rows)
    build.write(candidate / "core_manifest.json", {
        "status": "STAGED_OFFLINE",
        "baseline_sha256": BASE_SHA,
        "predecessor_candidate_sha256": BASE_CORE_SHA,
        "core_files": rows,
        "changed_paths": [REDS],
        "compile_assessment_sha256": build.sha(compile_path),
        "registered_sources": result["registered_sources"],
        "gameplay": "pending",
        "game_writes": 0,
        "save_writes": 0,
    })
    print(f"Staged {len(rows)} Core files and compiled {result['registered_sources']} sources.")


if __name__ == "__main__":
    main()
