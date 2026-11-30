"""Stage the one-file housing change against the preceding installed package."""
from pathlib import Path
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
PREVIOUS = HERE.parent / "kerry_villa_walkin_20261124_02"
BASE = PREVIOUS / "installed_manifest.json"
BASE_SHA = "71C30B0DDB2CA677C2861165935FF8A30515634A72FBBE3B6C51D6D861EF3B20"
WORK = HERE / "work"
PACKAGE = WORK / "package_01/package"
PREV_PACKAGE = PREVIOUS / "work/package_01/package"
COMPILE = WORK / "compile_01"
SCRIPT = "r6/scripts/PTFR_Consolidated/PTFR_Housing.reds"
QA = HERE / "verification.json"
CLI = ROOT / "research/finalboards_dismissal/tooling/redscript-cli.exe"
sys.path.append(str(HERE.parent / "misty_rooftop_seat_20261117_01"))
import build as compiler
from build import ARCHIVE, EXE, EXE_SHA, GAME, read, row, safe, sha, verify_rows, write


def require(test, message):
    if not test:
        raise RuntimeError(message)


def render(original):
    newline = b"\r\n" if b"\r\n" in original else b"\n"
    def fragment(name):
        return (HERE / name).read_text(encoding="utf-8-sig").rstrip().encode().replace(b"\n", newline)
    state = b"  public static func Get(game: GameInstance) -> ref<HousingState> {"
    poll = b"    if this.HousingReadyForReveal() { HousingPurchaseUI.Tick(this.GetGameInstance()); }"
    require(original.count(state) == original.count(poll) == 1, "Housing source anchors changed")
    expanded = newline.join([b"    if this.HousingReadyForReveal() {",
                             b"      this.InitializeKerryFrontDoor();",
                             b"      HousingPurchaseUI.Tick(this.GetGameInstance());", b"    }"])
    state_edit = fragment("housing_state.reds") + newline * 2 + state
    trailer = newline + fragment("door.reds") + newline
    edited = original.replace(state, state_edit).replace(poll, expanded) + trailer
    require(edited.removesuffix(trailer).replace(expanded, poll).replace(state_edit, state) == original,
            "Changes extend beyond the three designated locations")
    return edited


def stage():
    require(sha(BASE) == BASE_SHA and sha(safe(GAME, EXE)) == EXE_SHA, "Changed baseline")
    prior = read(BASE)
    before = prior["core_files"] + prior["recap_companion"]
    require(len(before) == len({r["path"] for r in before}) == 53, "Unexpected managed inventory")
    verify_rows(GAME, before)
    verify_rows(PREV_PACKAGE, before)
    PACKAGE.mkdir(parents=True, exist_ok=False)
    for item in before:
        name = item["path"]
        src, dst = safe(PREV_PACKAGE, name), safe(PACKAGE, name)
        dst.parent.mkdir(parents=True, exist_ok=True)
        if name == SCRIPT:
            dst.write_bytes(render(src.read_bytes()))
        else:
            shutil.copyfile(src, dst)
    after = [row(PACKAGE, item["path"]) for item in before]
    require([a["path"] for b, a in zip(before, after, strict=True) if a != b] == [SCRIPT], "Unexpected change")
    compiler.REDS = SCRIPT
    proof = compiler.compile_overlay(safe(PACKAGE, SCRIPT), COMPILE)
    subprocess.run([CLI, "decompile", "-i", COMPILE / "cache/compiled.redscripts", "-o", COMPILE / "compiled.script"],
                   cwd=COMPILE, check=True, timeout=180, capture_output=True, creationflags=subprocess.CREATE_NO_WINDOW)
    print(f"Compiled and decompiled {proof['registered_sources']} registered script inputs.")


if __name__ == "__main__":
    stage()
