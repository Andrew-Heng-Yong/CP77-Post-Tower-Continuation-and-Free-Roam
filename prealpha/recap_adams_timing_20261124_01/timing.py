"""Measure the English recordings and extend only intervals that cut into a playing clip."""
from array import array
from math import ceil, sqrt
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
WORK = HERE / "work"
PREVIOUS = HERE.parent / "nomad_camp_20261123_01"
sys.path.insert(0, str(HERE.parent / "misty_rooftop_seat_20261117_01"))
from build import ARCHIVE, read, sha, write

BASE_SHA = "11A6E91DC5ACA01C60C854AC64EA932126EA453EE9BF2BF29019629F6F19F1C8"
OLD_ANIMATION = "A4D83E6F49E8EE7991276EF0826216DB35C1E7FBF202C4DDD1BB27C527DA6B9F"
SCENE_SHA = "A8A0E38D8BA90B4F35BFB879DAFDAEE51DBD6598194E4E561ED80004A9E98B37"
DEPOT = r"towercontinued\ui\startup_recap\arasaka.inkanim"
SPEAKERS = {"LocKey#34574": "Stanley", "LocKey#91556": "Adams"}
GUARD_MS = 20


def require(condition, message):
    if not condition:
        raise ValueError(message)


def events(document):
    sequences = document["Data"]["RootChunk"]["sequences"]
    track, = (s["Data"] for s in sequences if s["Data"]["name"]["$value"] == "vo_track")
    definition, = track["definitions"]
    require(not definition["Data"]["interpolators"], "Unexpected VO interpolator")
    return [e["Data"] for e in definition["Data"]["events"]]


def measure(entry, asset):
    inputs, pcm = WORK / "inputs", WORK / "pcm_01"
    filename = entry["file"]
    raw = (inputs / filename).read_bytes()
    require(entry["sha256"] == sha(inputs / filename) == asset["sha256"], "Voice provider drift")
    require(raw[:4] == b"RIFF" and raw[8:16] == b"WAVEfmt " and len(raw) == struct.unpack_from("<I", raw, 4)[0] + 8,
            "Unexpected Wwise RIFF structure")
    fmt_length, codec, channels, rate = struct.unpack_from("<IHHI", raw, 16)
    require((fmt_length, codec, rate, channels) == (66, 0xFFFF, entry["rate"], entry["channels"]) and rate == 48000,
            "Unexpected Wwise Vorbis format")
    declared_frames, = struct.unpack_from("<I", raw, 44)
    samples = array("f")
    samples.frombytes((pcm / Path(filename).with_suffix(".f32")).read_bytes())
    decoded_frames = int(entry["decoded_frames"])
    require(len(samples) == channels * decoded_frames and 0 <= decoded_frames - declared_frames <= 2048,
            "Decoded length differs from the Wwise sample count by more than one Vorbis block")
    # The decoded extent bounds even quiet tails. RMS is reported separately as a speech-timing cross-check.
    step = channels * (rate // 100)
    active = []
    for start in range(0, len(samples), step):
        window = samples[start:start + step]
        if sqrt(sum(s * s for s in window) / len(window)) >= 10 ** (-55 / 20):
            active.append(start // step * 10)
    require(bool(active), "Empty recording")
    return dict(wem_sha256=asset["sha256"], rate=rate, channels=channels, declared_frames=declared_frames,
                decoded_frames=decoded_frames, clip_ms=ceil(1000 * decoded_frames / rate),
                signal_start_ms=active[0], signal_end_ms=active[-1] + 10)


def schedule():
    inputs = WORK / "inputs"
    require(sha(PREVIOUS / "installed_manifest.json") == BASE_SHA, "Installed baseline changed")
    inventory = read(inputs / "providers.json")["members"]
    scene, = (r for r in inventory if r["kind"] == "scene")
    recap, = (r for r in inventory if r["kind"] == "recap")
    voices = {r["id"]: r for r in inventory if r["kind"] == "f"}
    require(len(inventory) == 11 and len(voices) == 9 and all(
        r["provider"] == "archive/pc/ep1/lang_en_voice.archive" for r in voices.values()), "Voice provider drift")
    require(scene["provider"] == "archive/pc/ep1/ep1_2_gamedata.archive" and scene["sha256"] == SCENE_SHA and
            recap["provider"] == ARCHIVE and recap["depot"] == DEPOT and
            sha(inputs / "arasaka.inkanim") == recap["sha256"] == OLD_ANIMATION, "Recap or cab-scene drift")
    cues = events(read(inputs / "arasaka.inkanim.json"))
    decoded = {Path(e["file"]).stem.split("_")[-1].upper(): e for e in read(WORK / "pcm_01/decoded.json")}
    require(len(cues) == 9 and set(voices) == set(decoded) == {e["VOLine"] for e in cues}, "Voice lineup changed")
    result = []
    for e in cues:
        line = e["VOLine"]
        require(e["$type"] == "inkanimPlayVOEvent", "Unknown event type")
        old = round(e["startTime"] * 1000)
        new = old
        if result:
            prev = result[-1]
            original_interval = old - prev["old_start_ms"]
            require(original_interval > 0, "Unordered VO events")
            new = prev["start_ms"] + max(original_interval, prev["clip_ms"] + GUARD_MS)
        result.append(dict(voice=line, speaker=SPEAKERS[e["speakerName"]], old_start_ms=old, start_ms=new,
                           **measure(decoded[line], voices[line])))
    return result


if __name__ == "__main__":
    rows = schedule()
    write(WORK / "timing.json", rows)
    for cue in rows:
        print(f"{cue['speaker']:7}  {cue['old_start_ms']:5} -> {cue['start_ms']:5} ms")
