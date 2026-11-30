"""Build the perk equipment update over the staged autosave and setup log build."""

import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "misty_rooftop_seat_20261117_01"))
import build

BASE = HERE.parent / "cyberware_optics_20261119_01/installed_manifest.json"
BASE_SHA = "68352A133FD2BAC9EFAC0CAF771C398B55BC60F7D809DEB993818517A510E1A1"
DONOR = HERE.parent / "tower_setup_autosave_20261119_01/candidate_01"
DONOR_SHA = "B669ABD05E2B0AAC1DA836C07DF87D238C20FBD40B4856FBEDE6909E8D865D79"
SCRIPTS = "r6/scripts/PTFR_Consolidated/"
EDITED = {SCRIPTS + f"PTFR_RestrictionsR{i}.reds" for i in (1, 2, 3)}


def compile_scripts(package, core, output):
    inputs = build.compiler_sources()
    registry = build.safe(build.GAME, "r6/logs/redscript_rCURRENT.log")
    log = registry.read_text(encoding="utf-8-sig")
    registered = {(build.GAME / "r6/scripts" / s.strip()).resolve() for s in log.splitlines() if s.strip().lower().endswith(".reds")}
    if "Compilation complete" not in log or registered != set(inputs.values()):
        raise ValueError("Registered script inventory changed")
    original = {name: build.sha(path) for name, path in inputs.items()}
    expected = {r["path"]: r["sha256"] for r in core if r["path"].endswith(".reds")}
    if not expected.keys() <= inputs.keys():
        raise ValueError("A staged core script is missing from registration")
    scripts = output / "scripts"
    staged = {}
    for name, path in inputs.items():
        target = build.safe(scripts, name)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(build.safe(package, name) if name in expected else path, target)
        staged[name] = build.sha(target)
        if staged[name] != expected.get(name, original[name]):
            raise ValueError(f"Wrong compile input {name}")
    cache = output / "cache"
    cache.mkdir()
    compiler = build.safe(build.GAME, "engine/tools/scc.exe")
    auxiliary = {registry: build.sha(registry), compiler: build.sha(compiler)}
    for name in ("final.redscripts", "final.redscripts.ts"):
        path = build.safe(build.GAME, "r6/cache/" + name)
        auxiliary[path] = build.sha(path)
        shutil.copyfile(path, cache / name)
        if build.sha(cache / name) != auxiliary[path]:
            raise ValueError("Compiler cache input changed")
    paths = output / "compile_paths.txt"
    paths.write_bytes(b"")
    image = cache / "compiled.redscripts"
    run = subprocess.run([compiler, "-compile", scripts, "-compilePathsFile", paths, "-customCacheDir", cache,
                          "-outputCacheFile", image, cache / "final.redscripts"], cwd=output, capture_output=True,
                         encoding="utf-8", errors="replace", timeout=180, creationflags=subprocess.CREATE_NO_WINDOW)
    messages = run.stdout + run.stderr
    (output / "scc.log").write_text(messages, encoding="utf-8")
    if run.returncode or "Compilation complete" not in messages or not image.is_file():
        raise RuntimeError(messages[-5000:])
    if build.compiler_sources() != inputs or any(build.sha(inputs[n]) != h for n, h in original.items()):
        raise ValueError("Registered inputs drifted during compilation")
    if any(build.sha(p) != h for p, h in auxiliary.items()):
        raise ValueError("Compiler inputs changed")
    proof = {"status": "PASS", "registered_sources": len(registered), "installed": original, "compiled": staged,
             "auxiliary": {str(p): h for p, h in auxiliary.items()}, "compiled_sha256": build.sha(image)}
    build.write(output / "assessment.json", proof)
    return proof


def main():
    if build.sha(BASE) != BASE_SHA or build.sha(DONOR / "core_manifest.json") != DONOR_SHA:
        raise ValueError("Wrong installed or staged predecessor")
    base = build.read(BASE)
    donor = build.read(DONOR / "core_manifest.json")
    if donor["baseline_sha256"] != BASE_SHA or build.sha(build.safe(build.GAME, build.EXE)) != build.EXE_SHA:
        raise ValueError("Unexpected installed build")
    protected = base["core_files"] + base["required_files"] + base["archivexl_files"] + base["ifp_files"]
    build.verify_rows(build.GAME, protected)
    build.verify_rows(DONOR / "package", donor["core_files"])
    candidate = HERE / "candidate_01"
    if candidate.exists():
        raise FileExistsError(candidate)
    work = HERE / "work" / ("stage_" + sys.argv[1])
    work.mkdir(parents=True, exist_ok=False)
    package = work / "payload/package"
    rows = []
    for row in donor["core_files"]:
        name = row["path"]
        source = build.safe(HERE, "source/" + Path(name).name) if name in EDITED else build.safe(DONOR / "package", name)
        target = build.safe(package, name)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, target)
        rows.append(build.row(package, name))
    changes = sorted(n["path"] for o, n in zip(donor["core_files"], rows, strict=True) if o != n)
    if set(changes) != EDITED:
        raise ValueError("Unexpected differences from the staged parent")
    proof = compile_scripts(package, rows, work / "compile")
    fixture = HERE / "test_refunds.mjs"
    run = subprocess.run(["node", str(fixture)], cwd=HERE, capture_output=True, encoding="utf-8", timeout=60)
    log = run.stdout + run.stderr
    (work / "fixtures.log").write_text(log, encoding="utf-8")
    passed = [line[5:] for line in run.stdout.splitlines() if line.startswith("PASS ")]
    if run.returncode or not passed or not run.stdout.rstrip().endswith(f"{len(passed)} fixture groups passed"):
        raise RuntimeError(log[-3500:])
    build.verify_rows(build.GAME, protected)
    build.verify_rows(DONOR / "package", donor["core_files"])
    build.verify_rows(package, rows)
    if "--check" in sys.argv[2:]:
        print(f"Compiled {proof['registered_sources']} registered REDscript sources.")
        return
    build.write(package.parent / "core_manifest.json", {
        "status": "STAGED_OFFLINE", "baseline_sha256": BASE_SHA, "predecessor_candidate_sha256": DONOR_SHA,
        "changed_paths": changes, "core_files": rows, "registered_sources": proof["registered_sources"],
        "compile_assessment_sha256": build.sha(work / "compile/assessment.json"), "gameplay": "pending",
        "fixture_sha256": build.sha(fixture), "passed_fixture_groups": passed,
        "game_writes": 0, "save_writes": 0,
    })
    package.parent.rename(candidate)
    build.verify_rows(candidate / "package", rows)
    print(f"Staged {len(rows)} files with {proof['registered_sources']} registered REDscript sources.")


if __name__ == "__main__":
    if len(sys.argv) < 2 or not sys.argv[1].isdecimal() or sys.argv[2:] not in ([], ["--check"]):
        raise SystemExit("Supply a fresh numeric stage attempt and optional --check.")
    main()
