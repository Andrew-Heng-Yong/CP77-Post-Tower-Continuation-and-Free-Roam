"""Stage the narrow Keystone page lookup and compile the current registered script inputs."""
from pathlib import Path
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
WORK = HERE / "work"
PREVIOUS = HERE.parent / "voodoo_entry_20261124_01"
BASE = PREVIOUS / "installed_manifest.json"
BASE_SHA = "E6EFC9B44F2472936343B4400073C698A8B9C8480D279B88A5FF3F54A62B6B27"
PREV_PACKAGE = PREVIOUS / "work/package_03/package"
PACKAGE = WORK / "package_01/package"
COMPILE = WORK / "compile_01"
SCRIPT = "r6/scripts/PTFR_Consolidated/PTFR_Housing.reds"
QA = HERE / "verification.json"
PROVIDERS = WORK / "providers_02/providers.json"
CLI = ROOT / "research/finalboards_dismissal/tooling/redscript-cli.exe"
sys.path.append(str(HERE.parent / "misty_rooftop_seat_20261117_01"))
import build as compiler
from build import ARCHIVE, EXE, EXE_SHA, GAME, read, row, safe, sha, verify_rows, write


def require(value, message):
    if not value:
        raise RuntimeError(message)


def render(original):
    newline = b"\r\n" if b"\r\n" in original else b"\n"
    def fragment(name):
        return (HERE / name).read_text(encoding="utf-8-sig").rstrip().encode().replace(b"\n", newline)
    member = b"  public func Enforcing() -> Bool { return this.Tower()"
    browser = b"@wrapMethod(BrowserController)" + newline + b"private final func LoadWebPage("
    require(original.count(member) == original.count(browser) == 1, "Browser or Tower guard anchor changed")
    gate = fragment("directory_gate.reds") + newline + newline
    lookup = fragment("browser.reds") + newline + newline
    result = original.replace(member, gate + member).replace(browser, lookup + browser)
    require(result.replace(gate, b"").replace(lookup, b"") == original, "Unexpected source changes")
    return result


def stage():
    require(sha(BASE) == BASE_SHA and sha(safe(GAME, EXE)) == EXE_SHA, "Changed installed baseline")
    prior = read(BASE)
    before = prior["core_files"] + prior["recap_companion"]
    require(len(before) == len({r["path"] for r in before}) == 53, "Unexpected managed inventory")
    verify_rows(GAME, before)
    verify_rows(PREV_PACKAGE, before)
    PACKAGE.mkdir(parents=True, exist_ok=False)
    for r in before:
        src, dst = safe(PREV_PACKAGE, r["path"]), safe(PACKAGE, r["path"])
        dst.parent.mkdir(parents=True, exist_ok=True)
        if r["path"] == SCRIPT:
            dst.write_bytes(render(src.read_bytes()))
        else:
            shutil.copyfile(src, dst)
    changes = [r["path"] for r in before if row(PACKAGE, r["path"]) != r]
    require(changes == [SCRIPT], "Unexpected package diff")
    compiler.REDS = SCRIPT
    proof = compiler.compile_overlay(safe(PACKAGE, SCRIPT), COMPILE)
    subprocess.run([CLI, "decompile", "-i", COMPILE / "cache/compiled.redscripts", "-o", COMPILE / "compiled.script"],
                   cwd=COMPILE, check=True, timeout=180, capture_output=True, creationflags=subprocess.CREATE_NO_WINDOW)
    print(f"Compiled {proof['registered_sources']} sources and decompiled the candidate.")


if __name__ == "__main__":
    stage()
