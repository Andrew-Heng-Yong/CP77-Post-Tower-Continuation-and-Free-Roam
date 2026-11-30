"""Verify the extracted add-on with the beta's compiler, decompiler and LuaJIT."""

from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import re
import subprocess
import sys


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / "release/v0.2.1-beta"))
import package_local as pkg

ADDON_REDS = "r6/scripts/PTFR_VirtualAtelier/VirtualAtelier.reds"
ADDON_LUA = "bin/x64/plugins/cyber_engine_tweaks/mods/PTFR_VirtualAtelier/init.lua"
ATELIER = "r6/scripts/virtual-atelier-full/SetupNewTab.reds"
ORIGINAL = ROOT / "prealpha/computer_overlay_co1/candidate_02/original/SetupNewTab.reds"
CORRECTED = ORIGINAL.parent.parent / "SetupNewTab.reds"
CLI = ROOT / "research/finalboards_dismissal/tooling/redscript-cli.exe"


def function_body(code, name):
    match = re.search(r"^  [^\n]*?\bfunc " + name + r"\([^\n]*\{\n(.*?)^  \}", code, re.M | re.S)
    pkg.require(match is not None, f"Missing compiled method: {name}")
    return match[1]


def run_checked(args, folder, log_name):
    result = subprocess.run(args, cwd=folder, capture_output=True, text=True, encoding="utf-8",
                            errors="replace", timeout=180, creationflags=subprocess.CREATE_NO_WINDOW)
    log = result.stdout + result.stderr
    pkg.create_file(folder / log_name, log.encode("utf-8"))
    pkg.require(result.returncode == 0, f"Tool failed. See {folder / log_name}\n{log[-1200:]}")
    return log


def compile_case(case, folder, game, unpacked, addon, base_rows, reference, compatibility):
    inputs = reference["compiled"]
    use_atelier = case in ("stock", "previous_manual_edit")
    game_sources = inputs if use_atelier else {
        n: h for n, h in inputs.items() if n in base_rows or n.startswith(pkg.FRAMEWORK_SOURCES)
    }
    scripts = folder / "scripts"
    for name, sha in game_sources.items():
        source = pkg.safe(unpacked if name in base_rows else game, name)
        if name == ATELIER:
            source, sha = ((ORIGINAL, compatibility["supported_original_sha256"]) if case == "stock" else
                           (CORRECTED, compatibility["patched_sha256"]))
        data = source.read_bytes()
        pkg.require(pkg.digest(data) == sha, f"Registered source drift: {name}")
        pkg.create_file(pkg.safe(scripts, name), data)
    pkg.create_file(pkg.safe(scripts, ADDON_REDS), pkg.safe(addon, ADDON_REDS).read_bytes())
    if case == "browser_extension_gate":
        # These two module declarations exercise redscript's compile-time condition.
        for module in ("VirtualAtelier.Core", "BrowserExtension.System"):
            pkg.create_file(scripts / (module + ".reds"), f"module {module}\n".encode())

    compiler = pkg.safe(game, "engine/tools/scc.exe")
    pkg.require(pkg.file_sha(compiler) == reference["auxiliary"][str(compiler)], "Compiler drift")
    cache = folder / "cache"
    for filename in ("final.redscripts", "final.redscripts.ts"):
        source = pkg.safe(game, "r6/cache/" + filename)
        if filename == "final.redscripts":
            pkg.require(pkg.file_sha(source) == reference["auxiliary"][str(source)], "Base cache drift")
        pkg.create_file(cache / filename, source.read_bytes())
    paths = folder / "paths.txt"
    pkg.create_file(paths, b"")
    result = cache / "compiled.redscripts"
    log = run_checked([compiler, "-compile", scripts, "-compilePathsFile", paths, "-customCacheDir", cache,
                       "-outputCacheFile", result, cache / "final.redscripts"], folder, "scc.log")
    pkg.require("Compilation complete" in log and not any(
        "PTFR_VirtualAtelier" in line and "[WARN" in line for line in log.splitlines()), "Add-on compile warning")
    readback = folder / "readback.script"
    run_checked([CLI, "decompile", "-i", result, "-o", readback], folder, "readback.log")
    code = readback.read_text(encoding="utf-8")
    gate = function_body(code, "UsesShopTab").strip()
    pkg.require(gate == ("return true;" if use_atelier else "return false;"), f"Wrong gate: {case}: {gate}")
    pkg.require(("func PTFRPopulateAtelierPage(" in code) == use_atelier, f"Wrong shop hook: {case}")
    if use_atelier:
        draw = function_body(code, "PTFRPopulateAtelierPage")
        terms = ('GetWidget(n"page")', 'GetWidget(n"Page")', "GetRootCompoundWidget()", "return false;",
                 "RemoveAllChildren()", "SpawnFromExternal(", "virtual_atelier_stores.inkwidget",
                 "AtelierStores:VirtualAtelier.UI.AtelierStoresListController", "return true;")
        order = [draw.index(term) for term in terms]
        pkg.require(order == sorted(order) and draw.count("SpawnFromExternal(") == 1, "Unexpected shop drawing")
        upstream = function_body(code, "PopulateAtelierView")
        pkg.require(('GetWidget(n"page/linkPanel/panel")' in upstream) == (case == "stock")
                    and upstream.count("SpawnFromExternal(") == 1
                    and "currentController" in code and ".PopulateAtelierView();" in code,
                    "Unexpected original Atelier path")
    return {"case": case, "sources": len(list(scripts.rglob("*.reds"))), "shop_hook": use_atelier,
            "compiled_sha256": pkg.file_sha(result)}


def test_lua(source):
    sys.path.insert(0, str(ROOT / "research/phase2b_p0/tooling/python"))
    from lupa.luajit21 import LuaRuntime
    lua = LuaRuntime()
    lua.execute("""
        function registerForEvent(event, cb) assert(event == 'onInit'); start = cb end
        function Override(class, name, cb)
          assert(class == 'WebPage' and name == 'PopulateAtelierView' and hook == nil)
          hook = cb
        end
    """)
    lua.execute(source.read_text(encoding="utf-8"))
    lua.execute("""
        start(); assert(hook == nil)
        PTFRAtelierCompatibility = { UsesShopTab = function() return false end }
        start(); assert(hook == nil)
        PTFRAtelierCompatibility.UsesShopTab = function() return true end
        start(); assert(type(hook) == 'function')
        for _, ready in ipairs({true, false}) do
          local draws, originals = 0, 0
          local page = { PTFRPopulateAtelierPage = function(self)
            draws = draws + 1; return ready
          end }
          hook(page, function() originals = originals + 1 end)
          assert(draws == 1 and originals == (ready and 0 or 1))
        end
    """)


def verify(work, game, unpacked, addon, rows, reference, compatibility):
    pkg.require(pkg.file_sha(CLI) == "CDCBED2E0C943322BBCBBAC4A9C62EF29ADC5620E4B0934F0D2A31A8282B5B62",
                "Decompiler drift")
    test_lua(pkg.safe(addon, ADDON_LUA))
    cases = ("stock", "previous_manual_edit", "without_atelier", "browser_extension_gate")
    base_rows = {r["path"] for r in rows if r["path"].endswith(".reds")}
    def run(case):
        return compile_case(case, work / case, game, unpacked, addon, base_rows, reference, compatibility)
    with ThreadPoolExecutor(max_workers=2) as pool:
        return {"compiles": list(pool.map(run, cases)), "cet_callback_fixtures": "PASS"}
