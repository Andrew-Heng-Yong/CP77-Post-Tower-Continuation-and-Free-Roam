"""Read the scene identity and player animation binding from the captured crash."""

import json
import math
import re
import struct
import sys

from capture_case import BASELINE, CAPTURE, HERE, PREVIOUS, REPORT, WORK, read, sha, write

sys.path[:0] = [str(PREVIOUS), str(HERE.parent / "kerry_driveway_20261120_01")]
from assess import fnv64
from trace import Dump, Image, unwind

SCENE = r"towercontinued\housing_h1\native\kerry_services.scene"
FINDINGS = HERE / "findings.json"


def observe():
    snapshot = read(CAPTURE / "inventory.json")
    assert snapshot["managed"] == 53 and snapshot["baseline_manifest"] == BASELINE
    assert all(sha(CAPTURE / name) == digest for name, digest in snapshot["files"].items())
    previous = read(PREVIOUS / "findings.json")
    metadata = read(CAPTURE / "report/attch/metadata.9.json")["Data"]["metadata"]
    assert metadata["name"] == "AutoSave-10" and previous["captured_save_sha256"] == snapshot["files"]["report/attch/sav.dat"]
    att = next((CAPTURE / "report/attch").glob("*.txt")).read_text(encoding="utf-8-sig")
    observer = json.loads(re.search(r'"Streaming/LastObserverPosition@[^"]+":"([^"]+)"', att)[1])
    assert observer == [148, 1072, 204]
    source = read(WORK / "assets/kerry.scene.json")["Data"]["RootChunk"]
    image = Image()
    dump = Dump(CAPTURE / "report/Cyberpunk2077.dmp")
    def integer(address, length):
        raw = dump.read(address, length)
        assert raw is not None and len(raw) == length
        return int.from_bytes(raw, "little")
    try:
        info = dump.report()
        frames = unwind(image, dump)["frames"]
        assert info["code"] == "0xc0000005" and info["fault"] == "Cyberpunk2077.exe+0x220bc2e"
        assert [f["rva"] for f in frames[:6]] == [0x220BC2E, 0x2CC401, 0x2CBF6C, 0x2CB91F, 0x2CB80B, 0x2C9F97]
        regs = frames[0]["regs"]
        ctx = regs["r8"]
        assert integer(ctx, 8) == fnv64(SCENE)
        requested = integer(regs["r9"], 4)
        cap, count = struct.unpack("<II", dump.read(ctx + 0x78, 8))
        assert (cap, count, requested) == (1, 1, 1)
        assert regs["rdx"] == integer(ctx + 0x70, 8) + requested * 16
        assert integer(frames[4]["regs"]["rbp"] - 0x20, 4) == 7

        # The caller passes this player definition to the animation-binding helper.
        # Match the field loaded there to this build's retained actor and its serialized lip-sync ID.
        assert image.pe.get_data(0x2C9F8E, 4) == bytes.fromhex("4d 8b 47 08")
        assert image.pe.get_data(0x128DB20, 7) == bytes.fromhex("44 8b 83 d8 00 00 00")
        player = integer(frames[5]["regs"]["r15"] + 8, 8)
        actor = integer(player, 4)
        assert source["playerActors"][0]["actorId"]["id"] == actor == 2
        assert source["playerActors"][0]["lipsyncAnimSet"]["id"] == integer(player + 0xD8, 4) == requested
    finally:
        dump.data.close()
        dump.file.close()
        image.pe.close()
    targets = read(HERE.parent / "kerry_villa_approach_20261120_01/verification.json")["targets"]
    stash = targets["dlc6_apart_kerry_villa_apartment_scene_stash"]["position"]
    write(FINDINGS, {"status": "MATCHED_PRIVATE_VILLA_PLAYER_LIPSYNC", "report": REPORT.name, "local_time": "2026-11-24 14:28:19 America/Toronto",
          "baseline_manifest_sha256": BASELINE, "save": metadata["name"], "save_sha256": previous["captured_save_sha256"],
          "dump_sha256": snapshot["files"]["report/Cyberpunk2077.dmp"], "fault": info["fault"], "scene": SCENE,
          "scene_sha256_at_crash": sha(WORK / "assets/kerry.scene"), "player_actor_id": actor, "resource_kind": 7,
          "requested_slot": requested, "live_slots": count, "live_capacity": cap,
          "observer": observer, "distance_to_previous_observer_m": round(math.dist(previous["crash_observer"], observer), 2),
          "distance_to_stash_m": round(math.dist(stash, observer), 2), "previous_fault": previous["exe_fault"]})
    print("The active scene is Kerry's private apartment. V requested lip-sync index 1 from a one-slot table.")


if __name__ == "__main__":
    observe()
