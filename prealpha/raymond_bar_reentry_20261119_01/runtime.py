"""Apply the Raymond marker change to the exact installed S29 source and compile offline."""
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "misty_rooftop_seat_20261117_01"))
import build

S29 = "r6/scripts/PTFR_Consolidated/PTFR_SideJobsS29.reds"
S29_SHA = "09BB2406C53DD082E7956391194B7F9BFFB9499F89A9EC5573FE20BCCEDA0623"
PARENT = HERE.parent / "ncart_post_tower_20261118_01/candidate_01"


def overlay():
    original = PARENT / "package" / S29
    if build.sha(original) != S29_SHA or build.sha(build.GAME / S29) != S29_SHA:
        raise ValueError("Unexpected S29 baseline")
    source = original.read_bytes()
    newline = b"\r\n" if b"\r\n" in source else b"\n"
    marker = (HERE / "marker.reds.inc").read_text().rstrip() + "\n\n"
    marker = marker.encode().replace(b"\n", newline)
    declaration = b"  private func SetKirkOutsideBar("
    call = b"    this.PollKirkBarDistance();"
    restore = b"    this.SetKirkOutsideBar(false);" + newline + b"    let qs ="
    if source.count(declaration) != 1 or source.count(call) != 1 or source.count(restore) != 1:
        raise ValueError("Unexpected S29 insertion points")
    source = source.replace(declaration, b"  private let raymondMarkerSettled: Bool;" + newline + marker + declaration)
    source = source.replace(restore, b"    this.raymondMarkerSettled = false;" + newline + restore)
    return source.replace(call, call + newline + b"    this.SyncRaymondMarker();")


if __name__ == "__main__":
    out = HERE / "work/runtime_02" / Path(S29).name
    out.parent.mkdir(parents=True, exist_ok=True)
    new = overlay()
    if out.exists() and out.read_bytes() != new:
        raise ValueError("Previous runtime output differs")
    if not out.exists():
        with out.open("xb") as stream:
            stream.write(new)
    build.REDS = S29
    receipt = build.compile_overlay(out, HERE / "work/compile_02")
    print("Compiled S29 against", receipt["registered_sources"], "registered scripts")
