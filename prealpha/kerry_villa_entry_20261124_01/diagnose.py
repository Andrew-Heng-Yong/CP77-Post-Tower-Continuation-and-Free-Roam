"""Relate the preserved walk-in crash to the saved controller and current cooked villa geometry."""

import json
import math
import re
import struct

from verify_villa import HERE, INPUTS, WORK, read, require, sha, write
from assess import fnv64, measure, trigger_outline
from capture import OUT
from trace import Dump, Image


def diagnose():
    inventory = read(OUT / "inventory.json")
    require(all(sha(OUT / name) == digest for name, digest in inventory.items()), "Captured incident drift")
    save = read(WORK / "save.json")
    require(save["sha256"] == inventory["report/attch/sav.dat"], "Save evidence mismatch")
    metadata = read(OUT / "report/attch/metadata.9.json")["Data"]["metadata"]
    require(metadata["name"] == "AutoSave-10" and metadata["timestampString"] == "14:04:20, 24.11.2026", "Unexpected fixture")
    require(all(save["facts"][k] == 1 for k in ("PTFRH1_Ready", "PTFRH1_kerry_ScopeIssued", "sq028_kerry_friend"))
            and save["facts"]["PTFRH1_kerry_ServiceActive"] is None and not any(save["scene_header_keys"].values())
            and {"route": "1/64078/3", "node": 3} in save["handlers"], "Unexpected saved villa owner")
    engine = next((OUT / "report/attch").glob("*.txt")).read_text(encoding="utf-8-sig")
    observer = json.loads(re.search(r'"Streaming/LastObserverPosition@[^"]+":"([^"]+)"', engine)[1])
    require(observer == [144,1071,204], "Crash observer drift")
    geometry, devices = {}, {}
    wanted = {"dlc6_apart_kerry_villa_tr_apartment": "villa", "mirror_tr_kerrys_villa": "mirror"}
    anchor_names = {"dlc6_apart_kerry_villa_apartment_scene_stash": "stash", "dlc6_apart_kerry_invis_wardrobe": "wardrobe"}
    for sector_name in ("area", "mirror_area"):
        world = read(WORK / "geometry" / f"{sector_name}.streamingsector.json")["Data"]["RootChunk"]
        for placement in world["nodeData"]["Data"]:
            node = world["nodes"][int(placement["nodeIdx"])]["Data"]
            name = node["debugName"]["$value"].strip("{}")
            if name in wanted:
                require(node["$type"] == "worldTriggerAreaNode" and wanted[name] not in geometry, "Ambiguous trigger")
                geometry[wanted[name]] = measure(observer, *trigger_outline(node, placement))
            if name in anchor_names:
                ref, = [r["$value"] for r in world["nodeRefs"] if r["$value"].endswith("/#" + name)]
                require(fnv64(ref.replace("#", "")) == int(placement["globalNodeId"]["hash"])
                        and node["$type"] == "worldEntityNode" and anchor_names[name] not in devices, "Device identity mismatch")
                position = [placement["transform"]["position"][axis] for axis in "XYZ"]
                devices[anchor_names[name]] = round(math.dist(observer, position), 2)
    require(geometry["villa"]["inside_xy"] and geometry["villa"]["inside_z"] and not geometry["mirror"]["inside_xy"]
            and devices["stash"] <= 32 < devices["wardrobe"], "Unexpected villa entry geometry")

    traces = read(WORK / "frames.json")
    frames = {k: [f["rva"] for f in trace["frames"]] for k, trace in traces.items()}
    require(all(f[:2] == [0x6A4D20, 0x273BAA] for f in frames.values()) and
            all(frames["new"][2] != frames[old][2] for old in ("gate_1", "gate_2")), "Unexpected call chain")
    image = Image()
    labels = {}
    try:
        for frame, location, label in [(3, 0x5470FA, "UI/Anim/ApplyValuesPerGroup"), (4, 0x547024, "UI/Anim/CalculateInterpolators")]:
            require(image.function(location) == image.function(frames["new"][frame] - 1), "Job label outside the captured function")
            code = image.pe.get_data(location, 7)
            require(code[:3] == bytes.fromhex("48 8d 15"), "Unrecognized label reference")
            address = location + 7 + struct.unpack_from("<i", code, 3)[0]
            require(image.pe.get_data(address, len(label) + 1) == label.encode() + bytes(1), "Game job label drift")
            labels[hex(frames["new"][frame])] = label
    finally:
        image.pe.close()
    dump = Dump(OUT / "report/Cyberpunk2077.dmp")
    try:
        details = dump.report()
        require(details["fault"].lower() == "cyberpunk2077.exe+0x6a4d20" and details["code"] == "0xc0000005", "Different fault")
        keys = {name: len(list(re.finditer(re.escape(struct.pack("<Q", fnv64(name))), dump.data)))
                for name in save["scene_header_keys"]}
    finally:
        dump.data.close()
        dump.file.close()
    expected = {r["depot"]: (3 if r["alias"] == "kerry" else 0) for r in read(INPUTS / "providers.json")["members"]
                if r["alias"] in {"kerry", "native", "mirror"}}
    require(keys == expected, "Unexpected captured resource keys")
    write(HERE / "findings.json", {"local_crash_time": "2026-11-24 14:04:51 America/Toronto",
          "user_observation": "Walking in, no prompt selected", "save": metadata["name"], "captured_save_sha256": save["sha256"],
          "save_time": metadata["timestampString"], "save_position": metadata["playerPosition"], "save_listener": "1/64078/3 node 3",
          "crash_observer": observer, "trigger_geometry": geometry, "distance_to_gate_devices_m": devices,
          "dump_sha256": inventory["report/Cyberpunk2077.dmp"], "exe_fault": details["fault"], "unwound_job_labels": labels,
          "previous_gate_fault_match": True, "upstream_job_differs": True, "captured_scene_key_counts": keys,
          "attribution": "The dump identifies UI animation scheduling. It does not identify a specific widget, prop, or source of the invalid state."})
    print("Matched AutoSave-10, the crash observer, the saved owner and the UI animation call frames.")


if __name__ == "__main__":
    diagnose()
