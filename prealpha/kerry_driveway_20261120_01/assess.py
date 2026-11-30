"""Recheck the two driveway observations against the actual save and cooked trigger shapes."""

import base64
import hashlib
import json
import math
from pathlib import Path
import re
import struct
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
ASSETS = HERE / "work/providers"
sys.path.insert(0, str(ROOT / "tools"))
from inspect_native_crash import Dump

SCENE = r"towercontinued\housing_h1\native\kerry_services.scene"
MIRROR = r"towercontinued\relationship_mirrors\m20.scene"


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def fnv64(name):
    key = 0xCBF29CE484222325
    for byte in name.encode():
        key = ((key ^ byte) * 0x100000001B3) & 0xffffffffffffffff
    return key


def walk(item):
    if isinstance(item, dict):
        yield item
        for value in item.values():
            yield from walk(value)
    elif isinstance(item, list):
        for value in item:
            yield from walk(value)


def trigger_outline(node, placement):
    """Cooked AreaShapeOutline buffer: count, local XYZW vertices and vertical height."""
    raw = base64.b64decode(node["outline"]["Data"]["buffer"], validate=True)
    count, = struct.unpack_from("<I", raw)
    assert len(raw) == 8 + 16 * count
    height, = struct.unpack_from("<f", raw, len(raw) - 4)
    transform, scale = placement["transform"], placement["scale"]
    rotation, origin = transform["orientation"], transform["position"]
    assert rotation["i"] == rotation["j"] == 0
    angle = 2 * math.atan2(rotation["k"], rotation["r"])
    cos, sin = math.cos(angle), math.sin(angle)
    vertices, elevations = [], []
    for x, y, z, w in struct.iter_unpack("<4f", raw[4:-4]):
        assert w == 1
        x, y = x * scale["X"], y * scale["Y"]
        vertices.append((origin["X"] + cos*x - sin*y, origin["Y"] + sin*x + cos*y))
        elevations.append(origin["Z"] + z*scale["Z"])
    assert len(set(elevations)) == 1
    return vertices, (elevations[0], elevations[0] + height*scale["Z"])


def measure(point, outline, height):
    x, y, z = point
    crossings, distances = 0, []
    for (u, v), (a, b) in zip(outline, outline[1:] + outline[:1]):
        dx, dy = a - u, b - v
        t = max(0, min(1, ((x-u)*dx + (y-v)*dy) / (dx*dx+dy*dy)))
        distances.append(math.hypot(x-u-t*dx, y-v-t*dy))
        if (v > y) != (b > y) and x < u + dx*(y-v)/dy:
            crossings += 1
    inside_xy = bool(crossings % 2)
    return {"inside_xy": inside_xy, "inside_z": height[0] <= z <= height[1],
            "horizontal_distance_to_edge_m": round(min(distances), 2)}


def main():
    save = read(HERE / "save_readback.json")
    provider = read(ASSETS / "sources.json")
    assert provider["core_matches"] == 53 and provider["archives_read"] == 137
    scene = read(next(ASSETS.rglob("kerry_services.scene.json")))["Data"]["RootChunk"]
    deps = sorted({r["$value"] for r in walk(scene) if r.get("$type") == "ResourcePath"
                   and r.get("$storage") == "string" and r["$value"] != "None"})
    reports, points = [], {}
    for number in (1, 2):
        folder = ROOT / f"recovery/kerry_house_crash_20261120_0{number}/crash"
        attachment = next((folder / "attch").glob("*.txt")).read_text(encoding="utf-8-sig")
        observer = json.loads(re.search(r'"Streaming/LastObserverPosition@[^"]+":"([^"]+)"', attachment)[1])
        saved = read(folder / "attch/metadata.9.json")["Data"]["metadata"]["playerPosition"]
        points["save"] = [saved[axis] for axis in "XYZ"]
        points[f"crash_{number}"] = observer
        d = Dump(folder / "Cyberpunk2077.dmp")
        try:
            info = d.report()
            thread = str(info["thread"])
            assert re.search(rf'"SystemUpdate/DebugName@\d+#TID={thread}":"EntityAnimations/PreUpdateKick"', attachment)
            assert info["fault"].lower() == "cyberpunk2077.exe+0x6a4d20" and info["code"] == "0xc0000005"
            sha = hashlib.sha256(d.data).hexdigest().upper()
            marker = struct.pack("<Q", fnv64(SCENE))
            offsets, offset = [], d.data.find(marker)
            while offset >= 0:
                offsets.append(offset)
                offset = d.data.find(marker, offset+1)
            assert len(offsets) == 3
            matched = [p for p in deps if d.data.find(struct.pack("<Q", fnv64(p)),
                       max(0, offsets[0]-0x1400), offsets[0]+0x1400) >= 0]
            reports.append({"dump_sha256": sha, "engine_fault": info["fault"], "thread": info["thread"],
                            "job": "EntityAnimations/PreUpdateKick", "observer": observer,
                            "private_scene_key_hits": len(offsets),
                            "mirror_key_present": d.data.find(struct.pack("<Q", fnv64(MIRROR))) >= 0,
                            "scene_dependencies_near_key_in_dump": matched})
        finally:
            d.data.close()
            d.file.close()
        with (folder / "attch/sav.dat").open("rb") as stream:
            assert hashlib.file_digest(stream, "sha256").hexdigest().upper() == save["save_sha256"]

    geometry = {}
    for path in ASSETS.rglob("*.streamingsector.json"):
        res = read(path)["Data"]["RootChunk"]
        for placement in res["nodeData"]["Data"]:
            node = res["nodes"][int(placement["nodeIdx"])]["Data"]
            if node["$type"] != "worldTriggerAreaNode":
                continue
            vertices, height = trigger_outline(node, placement)
            name = node["debugName"]["$value"].strip("{}")
            geometry[name] = {"sector": path.name.removesuffix(".json"), "vertices": len(vertices),
                              "z_range": [round(v, 2) for v in height],
                              "positions": {k: measure(p, vertices, height) for k, p in points.items()}}
    property_area = geometry["dlc6_apart_kerry_villa_tr_apartment"]["positions"]
    mirror_area = geometry["mirror_tr_kerrys_villa"]["positions"]
    assert not property_area["save"]["inside_xy"] and all(property_area[k]["inside_xy"] and property_area[k]["inside_z"] for k in ("crash_1", "crash_2"))
    assert all(v["horizontal_distance_to_edge_m"] > 70 for v in mirror_area.values())
    assert save["facts"]["PTFRH1_kerry_ScopeIssued"] == save["facts"]["sq028_kerry_friend"] == 1
    assert save["facts"]["PTFRH1_kerry_ServiceActive"] is None and save["scene_instance_key_hits"][SCENE] == 0
    assert any(r["route"] == "1/64078/3" and r["node"] == 3 for r in save["registrations"])
    reachable_ids = {h["Data"]["nodeId"]["id"] for h in scene["sceneGraph"]["Data"]["graph"]}
    dangling = [n["nodeId"]["id"] for n in scene["notablePoints"] if n["nodeId"]["id"] not in reachable_ids]
    dep_index = read(HERE / "work/dependency_index/sources.json")
    result = {"reports": reports, "save_sha256": save["save_sha256"], "save_position": points["save"],
              "rounded_observer_separation_m": round(math.dist(points["crash_1"], points["crash_2"]), 2),
              "geometry": geometry, "providers": provider["hits"], "scene_dependencies_queried": len(deps),
              "direct_dependency_archive_hits": dep_index["hits"], "direct_dependency_missing": dep_index["missing"],
              "notable_points_with_missing_nodes": dangling}
    with (HERE / "crash_readback.json").open("x", encoding="utf-8") as output:
        json.dump(result, output, indent=2)
        output.write("\n")
    print("Verified both dumps, source save, three cooked trigger shapes and dependency readback")


if __name__ == "__main__":
    main()
