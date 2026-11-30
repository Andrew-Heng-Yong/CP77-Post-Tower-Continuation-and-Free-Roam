"""Compile the base with its required frameworks, then with the player's registered scripts."""
import json
from pathlib import Path
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
WORK = HERE / "work"
sys.path.insert(0, str(ROOT / "prealpha/misty_rooftop_seat_20261117_01"))
from build import GAME, compiler_sources, read, safe, sha, verify_rows, write

BASE = ROOT / "prealpha/computer_net_20261125_01"
CORE = BASE / "work/package_01/package"
ADAPTER = "r6/scripts/PTFR_Anywhere/Anywhere.reds"
FRAMEWORKS = ("red4ext/plugins/ArchiveXL/", "red4ext/plugins/Codeware/", "red4ext/plugins/TweakXL/")


def compile_set(folder, sources, cache_inputs, compiler):
    cache, scripts = folder / "cache", folder / "scripts"
    cache.mkdir(parents=True, exist_ok=False)
    inventory = {}
    for name, file in sorted(sources.items()):
        dest = safe(scripts, name)
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(file, dest)
        inventory[name] = sha(file)
        assert sha(dest) == inventory[name]
    for path, digest in cache_inputs.items():
        shutil.copyfile(path, cache / path.name)
        assert sha(cache / path.name) == digest
    paths = folder / "compile_paths.txt"
    paths.write_bytes(b"")
    resultfile = cache / "compiled.redscripts"
    result = subprocess.run([compiler, "-compile", scripts, "-compilePathsFile", paths, "-customCacheDir", cache,
                             "-outputCacheFile", resultfile, cache / "final.redscripts"], cwd=folder,
                            capture_output=True, encoding="utf-8", errors="replace", timeout=180,
                            creationflags=subprocess.CREATE_NO_WINDOW)
    log = result.stdout + result.stderr
    (folder / "compile.log").write_text(log, encoding="utf-8")
    if result.returncode or "Compilation complete" not in log or not resultfile.is_file():
        raise RuntimeError(log[-4200:])
    write(folder / "sources.json", inventory)
    return dict(sources=len(inventory), inventory_sha256=sha(folder / "sources.json"), compiled_sha256=sha(resultfile))


def main():
    assert sha(BASE / "installed_manifest.json") == "3E5E4CFFF98126BBAD2C4AAA09D7FA201C156E183C9DFD850EBF9F184CF93156"
    base = read(BASE / "installed_manifest.json")
    verify_rows(CORE, base["core_files"] + base["recap_companion"])
    registered = compiler_sources()
    registry = safe(GAME, "r6/logs/redscript_rCURRENT.log").read_text(encoding="utf-8-sig")
    lines = [Path(l.strip()) for l in registry.splitlines() if l.strip().lower().endswith(".reds")]
    assert "Compilation complete" in registry and set(registered.values()) == {
        p if p.is_absolute() else GAME / "r6/scripts" / p for p in lines}
    current = {name: sha(f) for name, f in registered.items()}
    required = {name: f for name, f in registered.items() if name.startswith(FRAMEWORKS)}
    assert all(any(p.startswith(prefix) for p in required) for prefix in FRAMEWORKS)
    bundle = {v["path"]: safe(CORE, v["path"]) for v in base["core_files"] if v["path"].endswith(".reds")}
    selected = (WORK / "selected.txt").read_text().strip()
    bundle[ADAPTER] = safe(WORK, selected + "/payload/" + ADAPTER)
    assert ADAPTER not in registered and sha(bundle[ADAPTER]) == sha(HERE / "Anywhere.reds")
    aux = {safe(GAME, "r6/cache/" + name): sha(safe(GAME, "r6/cache/" + name))
           for name in ("final.redscripts", "final.redscripts.ts")}
    compiler = safe(GAME, "engine/tools/scc.exe")
    proofs = {}
    for name, inputs in (("base_only", required | bundle), ("installed_stack", registered | bundle)):
        proofs[name] = compile_set(WORK / "compile" / name, inputs, aux, compiler)
    assert {name: sha(f) for name, f in compiler_sources().items()} == current
    assert all(sha(f) == digest for f, digest in aux.items())
    write(WORK / "compile_checks.json", dict(status="PASS", compiler_sha256=sha(compiler), adapter_sha256=sha(bundle[ADAPTER]),
                                             caches={f.name: digest for f, digest in aux.items()}, cases=proofs))
    print(json.dumps({name: row["sources"] for name, row in proofs.items()}))


if __name__ == "__main__":
    main()
