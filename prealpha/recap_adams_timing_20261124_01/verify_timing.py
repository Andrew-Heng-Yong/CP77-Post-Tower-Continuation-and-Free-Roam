"""Check every cue from the packed animation against the decoded recordings."""
from copy import deepcopy

from timing import BASE_SHA, DEPOT, GUARD_MS, HERE, OLD_ANIMATION, PREVIOUS, SPEAKERS, WORK, events, require, schedule
from build import ARCHIVE, read, row, sha, write

PACK = WORK / "package_01"
PACKAGE = PACK / "package"
QA = HERE / "verification.json"


def verify():
    prior = read(PREVIOUS / "installed_manifest.json")
    managed = prior["core_files"] + prior["recap_companion"]
    actual = sorted(p.relative_to(PACKAGE).as_posix() for p in PACKAGE.rglob("*") if p.is_file())
    require(len(managed) == 53 and actual == sorted(r["path"] for r in managed), "Staged file inventory mismatch")
    changed = [row(PACKAGE, r["path"]) for r in managed if row(PACKAGE, r["path"]) != r]
    require(len(changed) == 1 and changed[0]["path"] == ARCHIVE, "Unexpected managed changes")
    pack = read(PACK / "readback.json")
    require(pack["members"] == 1780 and pack["other_members_preserved"] == 1779 and pack["depot"] == DEPOT and
            pack["archive"] == changed[0]["sha256"] and pack["before"] == OLD_ANIMATION and
            sha(WORK / "cook_01/roundtrip.inkanim") == OLD_ANIMATION and
            pack["after"] == sha(WORK / "cook_01/arasaka.inkanim") == sha(PACK / "packed.inkanim"), "Archive proof mismatch")
    before = read(WORK / "inputs/arasaka.inkanim.json")
    packed = read(PACK / "packed.inkanim.json")
    restored = deepcopy(packed)
    rows = schedule()
    require(rows == read(WORK / "timing.json"), "Decoded timeline changed")
    old_events, new_events = events(before), events(packed)
    require(len(new_events) == len(old_events) == len(rows), "Cue count changed")
    proof, gaps = [], []
    for i, (old, new, control, cue) in enumerate(zip(old_events, new_events, events(restored), rows, strict=True)):
        require(new["VOLine"] == cue["voice"] and SPEAKERS[new["speakerName"]] == cue["speaker"] and
                abs(1000 * new["startTime"] - cue["start_ms"]) < 0.01, "Packed VO identity or timing mismatch")
        control["startTime"] = old["startTime"]
        proof.append(dict(cue=i+1, **cue))
        if i == 0:
            require(new["startTime"] == old["startTime"] == 0, "Opening moved")
            continue
        prev = rows[i-1]
        interval = 1000 * (new["startTime"] - new_events[i-1]["startTime"])
        old_interval = 1000 * (old["startTime"] - old_events[i-1]["startTime"])
        decoded_ms = 1000 * prev["decoded_frames"] / prev["rate"]
        require(interval - decoded_ms > GUARD_MS - 0.01, "Decoded recordings overlap or lose their guard")
        if old_interval >= decoded_ms + GUARD_MS:
            require(abs(interval - old_interval) < 0.01, "An already separated pair was retimed")
        else:
            require(interval - decoded_ms < GUARD_MS + 1.01, "Excess delay on a repaired interval")
        gap_offset = cue["signal_start_ms"] - prev["signal_end_ms"]
        gaps.append(dict(cue=i+1, from_speaker=prev["speaker"], to_speaker=cue["speaker"],
                         old_clip_gap_ms=round(old_interval - decoded_ms), new_clip_gap_ms=round(interval - decoded_ms),
                         old_signal_gap_ms=round(old_interval + gap_offset), new_signal_gap_ms=round(interval + gap_offset)))
    require(restored["Data"] == before["Data"], "An animation field other than the VO starts changed")
    require([g["cue"] for g in gaps if g["old_signal_gap_ms"] < 0] == [2,4] and
            all(g["new_signal_gap_ms"] > 0 for g in gaps), "English overlap regression")
    return dict(status="PASS", baseline_manifest=BASE_SHA, language="en-us", guard_ms=GUARD_MS,
                signal_measurement="10 ms windows, RMS at or above -55 dBFS", timing=proof, handoffs=gaps,
                final_decoded_end_ms=rows[-1]["start_ms"] + rows[-1]["clip_ms"],
                providers=read(WORK / "inputs/providers.json")["archives"], provider_inventory_sha256=sha(WORK / "inputs/providers.json"),
                packed=pack, changed=changed, gameplay="PENDING")


if __name__ == "__main__":
    report = verify()
    write(QA, report)
    print("Verified the packed schedule against all nine decoded clips.")
    for item in report["handoffs"]:
        if item["from_speaker"] == "Stanley" and item["to_speaker"] == "Adams":
            print(f"Cue {item['cue']} signal gap {item['old_signal_gap_ms']} -> {item['new_signal_gap_ms']} ms")
