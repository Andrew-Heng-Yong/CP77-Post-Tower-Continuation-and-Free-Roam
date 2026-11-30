"""Compile the bar-occupancy adoption for saves made inside the opening."""
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
PRIOR = HERE.parent / "raymond_bar_reentry_20261119_01"
sys.path.insert(0, str(HERE.parent / "misty_rooftop_seat_20261117_01"))
import build

S29 = "r6/scripts/PTFR_Consolidated/PTFR_SideJobsS29.reds"
FACT = "PTFRS29_mq040_biosculpt_BarPresence"
BASE_SHA = "7ADB4D7045D6C97DC4C0D0101DAE429D6F87C58705E7CE1BB63F9547A29AF746"
CORE_SHA = "5EF52EE81DE307DA33D3FD7DC42BCEC4D2BDB3468F83EBB0E7AE9227A673EDBE"


def baseline():
    receipt = PRIOR / "installed_manifest.json"
    core = PRIOR / "candidate_01/core_manifest.json"
    if build.sha(receipt) != BASE_SHA or build.sha(core) != CORE_SHA:
        raise ValueError("Unrecognized Raymond installation")
    manifest = build.read(receipt)
    if manifest["core_manifest_sha256"] != CORE_SHA or manifest["core_files"] != build.read(core)["core_files"]:
        raise ValueError("Donor and installed manifest disagree")
    build.verify_rows(build.GAME, manifest["core_files"])
    build.verify_rows(PRIOR / "candidate_01/package", manifest["core_files"])
    return manifest


def overlay():
    original = PRIOR / "candidate_01/package" / S29
    if build.sha(original) != "A5DC5088695B352599FBEF28108569CF094C362CD704305581C49277F09DCCFA":
        raise ValueError("Unexpected S29 source")
    source = original.read_bytes()
    anchor = b'    if hidden && this.Own(5, "Finished") == 0 && this.Fact("mq040_active") == 1 {'
    if source.count(anchor) != 1 or FACT.encode() in source:
        raise ValueError("Unexpected opening stage guard")
    newline = b"\r\n" if b"\r\n" in source else b"\n"
    fragment = (HERE / "adopt_inside.reds.inc").read_text().rstrip() + "\n"
    return source.replace(anchor, fragment.encode().replace(b"\n", newline) + anchor)


if __name__ == "__main__":
    baseline()
    work = HERE / "work"
    source = work / "runtime_01" / Path(S29).name
    source.parent.mkdir(parents=True, exist_ok=False)
    source.write_bytes(overlay())
    build.REDS = S29
    assessment = build.compile_overlay(source, work / "compile_01")
    print("Compiled", assessment["registered_sources"], "registered sources.")
