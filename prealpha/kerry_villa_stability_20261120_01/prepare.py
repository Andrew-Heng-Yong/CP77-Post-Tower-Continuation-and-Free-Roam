"""Bind native villa loot placements and change only their cooked range floats."""
import argparse
import ctypes
import hashlib
import itertools
import json
import math
from pathlib import Path
import struct
import sys
import zlib


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
WORK = HERE / "work"
PREVIOUS = HERE.parent / "kerry_villa_scene_20261120_01"
DRIVEWAY = HERE.parent / "kerry_driveway_20261120_01"
sys.path.insert(0, str(DRIVEWAY))
from assess import fnv64, trigger_outline

TEMPLATE = r"base\gameplay\loot\shard_cases\shard_case_container.ent"
VILLA = (r"$/03_night_city/c_westbrook/north_oaks/loc_q108_kerrys_villa_prefabIKUFJJA/"
         r"loc_q108_kerrys_villa_gameplay_prefabP4GEGUI/loc_q108_kerrys_villa_loot_prefab5GRI3ZI/")
SECTORS = {f"exterior_{cell}_3_0.streamingsector" for cell in ("1_17", "2_16", "2_17")}
FAULT_ID = 0x79C3D86F973F67F7
OBSERVER = (125, 1094, 204)
BLOCK_HASHES = {"236BA312845C9CB306403C271D45AC23769E3DC667709FEFAADD427DB4C3B3AD",
                "FFBB3A24909C5451527F40A15C802EBD42292A1C2553B3DAFAEFE32866929C64"}


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def sha(path):
    with path.open("rb") as source:
        return hashlib.file_digest(source, "sha256").hexdigest().upper()


def document(path):
    return read(path)["Data"]["RootChunk"]


def property_shape():
    path, = (DRIVEWAY / "work/providers").rglob("quest_a0d9d95e675f2f21.streamingsector.json")
    r = document(path)
    node = r["nodes"][4]["Data"]
    assert node["debugName"]["$value"] == "{dlc6_apart_kerry_villa_tr_apartment}"
    setup, = (n for n in r["nodeData"]["Data"] if int(n["nodeIdx"]) == 4)
    return trigger_outline(node, setup)


def blocks():
    folder = HERE.parent / "misty_rooftop_lift_20261117_01/work/native_01"
    result = {}
    for p in folder.glob("*/base/worlds/03_night_city/_compiled/default/blocks/all.streamingblock.json"):
        result[sha(p.with_suffix(""))] = document(p)["descriptors"]
    assert set(result) == BLOCK_HASHES
    return result


def inventory():
    polygon, height = property_shape()
    lower = [min(x for x, y in polygon), min(y for x, y in polygon), height[0]]
    upper = [max(x for x, y in polygon), max(y for x, y in polygon), height[1]]
    case_point = (164.38136, 1061.79211, 207.49986)
    around_case = {TEMPLATE}
    around_villa = set()
    for descriptors in blocks().values():
        for d in descriptors:
            box, depot = d["streamingBox"], d["data"]["DepotPath"]["$value"]
            prefab = str(d["questPrefabNodeRef"]["$value"]).lower()
            if (all(box["Min"][k]-1 <= v <= box["Max"][k]+1 for k, v in zip("XYZ", case_point))
                    or ("kerry" in prefab and ("villa" in prefab or "mansion" in prefab))):
                around_case.add(depot)
            if all(box["Min"][k] <= hi+1 and box["Max"][k] >= lo-1 for k, lo, hi in zip("XYZ", lower, upper)):
                around_villa.add(depot)
    source = PREVIOUS / "work/repair_01/source"
    around_case.update(str(p.relative_to(source)).replace("/", "\\") for p in source.rglob("*.streamingsector"))
    for name, entries in [("world_targets", around_case), ("grounds_targets", around_villa-around_case)]:
        path = WORK / (name + ".txt")
        contents = "\n".join(sorted(entries)) + "\n"
        if path.exists():
            assert path.read_text() == contents
        else:
            path.write_text(contents)
        print(name, len(entries))


def unpack_first_buffer(raw, library):
    assert raw[:4] == b"CR2W" and struct.unpack_from("<I", raw, 4)[0] == 195
    table, count, crc = struct.unpack_from("<3I", raw, 40+5*12)
    assert zlib.crc32(raw[table:table+24*count]) == crc
    buffer_offset, packed_size, size, stored_crc = struct.unpack_from("<4I", raw, table+8)
    packed = raw[buffer_offset:buffer_offset+packed_size]
    assert zlib.crc32(packed) == stored_crc and size % 144 == 0
    if packed_size == size:
        return packed
    assert packed[:4] == b"KARK" and struct.unpack_from("<I", packed, 4)[0] == size
    # The input is the original cooked node setup array. Only decompression is needed.
    decoder = library.OodleLZ_Decompress
    ptr, length, flag = ctypes.c_void_p, ctypes.c_ssize_t, ctypes.c_int
    decoder.argtypes = [ptr, length, ptr, length, flag, flag, flag, ptr, length, ptr, ptr, ptr, length, flag]
    decoder.restype = length
    result = ctypes.create_string_buffer(size)
    assert decoder(packed[8:], packed_size-8, result, size, 1, 0, 0, None, 0, None, None, None, 0, 3) == size
    return result.raw


def replace_first_buffer(raw, changed):
    # Use the normal uncompressed CR2W buffer representation. All other buffers and
    # the original serialized object bodies are copied byte for byte.
    table, count, _ = struct.unpack_from("<3I", raw, 40+5*12)
    start, old_size, original_mem, _ = struct.unpack_from("<4I", raw, table+8)
    assert len(changed) == original_mem and struct.unpack_from("<I", raw, 24)[0] == start
    result = bytearray(raw[:start] + changed + raw[start+old_size:])
    delta = len(changed)-old_size
    struct.pack_into("<I", result, table+12, len(changed))
    struct.pack_into("<I", result, table+20, zlib.crc32(changed))
    for i in range(1, count):
        at = table+24*i+8
        offset, = struct.unpack_from("<I", raw, at)
        assert offset >= start+old_size
        struct.pack_into("<I", result, at, offset+delta)
    struct.pack_into("<I", result, 28, len(result))
    struct.pack_into("<I", result, 40+5*12+8, zlib.crc32(result[table:table+24*count]))
    struct.pack_into("<I", result, 32, 0xDEADBEEF)
    struct.pack_into("<I", result, 32, zlib.crc32(result[:160]))
    return result


def paths_in(node):
    if isinstance(node, dict):
        if node.get("$type") == "TweakDBID":
            yield node["$value"]
        for val in node.values():
            yield from paths_in(val)
    elif isinstance(node, list):
        for val in node:
            yield from paths_in(val)


def placements(resource, corners):
    refs = {fnv64(v["$value"].replace("#","")): v["$value"] for v in resource["nodeRefs"] if v["$storage"] == "string"}
    selected = []
    for idx, setup in enumerate(resource["nodeData"]["Data"]):
        number = int(setup["nodeIdx"])
        node = resource["nodes"][number]["Data"]
        if node.get("entityTemplate", {}).get("DepotPath", {}).get("$value") != TEMPLATE:
            continue
        gid = int(setup["globalNodeId"]["hash"])
        path = refs.get(gid, "")
        if not path.startswith(VILLA):
            continue
        position = tuple(setup["streamingRefPoint"][k] for k in "XYZ")
        assert all(abs(setup["transform"]["position"][k]-a) < 0.01 for k, a in zip("XYZ", position))
        assert setup["streamingDistance"] == 50 and node["$type"] == "worldEntityNode"
        # The maximum over the extruded polygon is attained at a corner. Leave
        # 2 m for rounded observer positions, then round up to a 5 m increment.
        furthest = max(math.dist(position, v) for v in corners)
        new_distance = math.ceil((furthest+2)/5)*5
        assert 50 < new_distance <= 150
        item, = {v for v in paths_in(node["instanceData"]) if isinstance(v,str) and v.startswith("Items.")}
        selected.append({"instance": idx, "node": number, "id": str(gid), "node_ref": path, "item": item,
                         "position": position, "old": 50, "new": new_distance, "max_distance": round(furthest, 3)})
    return selected


def stage():
    dest = WORK / "sectors_01"
    dest.mkdir(exist_ok=False)
    polygon, height = property_shape()
    corners = [(*xy,z) for xy,z in itertools.product(polygon,height)]
    catalog = {}
    for folder in [WORK / "world_02", WORK / "world_03"]:
        report = read(folder / "inventory.json")
        assert report["archives"] == 137 and report["provider_candidates"] == report["resources_read"]
        for hit in report["hits"]:
            if not hit["depot"].endswith(".streamingsector"):
                continue
            catalog.setdefault(hit["depot"], []).append((folder, hit))
    library = ctypes.CDLL(str(Path(read(HERE.parent / "tower_startup_recap_20261119_01/installed_manifest.json")["game_root"])
                              / "bin/x64/oo2ext_7_win64.dll"))
    block_sources = blocks()
    saved = []
    rank = {"basegame_3_nightcity.archive": 0, "ep1_1_nightcity.archive": 1, "zzzz_PTFR_Combined.archive": 2}
    for depot, sources in sorted(catalog.items()):
        folder, hit = max(sources, key=lambda x: rank[x[1]["archive"]])
        raw_path = folder / Path(hit["archive"]).stem / depot
        resource = document(raw_path.with_suffix(".streamingsector.json"))
        rows = placements(resource, corners)
        if not rows:
            continue
        assert raw_path.name in SECTORS and {v[1]["archive"] for v in sources} == set(list(rank)[:2])
        assert sha(raw_path) == hit["sha256"] and hit["archive"] == "ep1_1_nightcity.archive"
        for descriptors in block_sources.values():
            desc, = [d for d in descriptors if d["data"]["DepotPath"]["$value"] == depot]
            box = desc["streamingBox"]
            assert all(box["Min"][k] <= value <= box["Max"][k] for c in corners for k,value in zip("XYZ",c))
        raw = raw_path.read_bytes()
        original = unpack_first_buffer(raw, library)
        assert len(original) == 144 * len(resource["nodeData"]["Data"])
        updated = bytearray(original)
        for row in rows:
            offset = 144*row["instance"]
            assert struct.unpack_from("<Q", original, offset+0x58)[0] == int(row["id"])
            assert struct.unpack_from("<f", original, offset+0x7C)[0] == row["old"]
            struct.pack_into("<f", updated, offset+0x7C, row["new"])
        output = dest / depot
        output.parent.mkdir(parents=True, exist_ok=True)
        output.write_bytes(replace_first_buffer(raw, updated))
        saved.append({"depot": depot, "native": hit["sha256"], "native_file": str(raw_path.relative_to(WORK)),
                      "candidate": sha(output), "rows": rows})
    assert {Path(s["depot"]).name for s in saved} == SECTORS
    rows = [r for s in saved for r in s["rows"]]
    assert len(rows) == len({r["id"] for r in rows}) == 18
    case, = (r for r in rows if int(r["id"]) == FAULT_ID)
    assert case["item"] == "Items.generic_kerry_negative_review_1_shard" and case["new"] == 110
    distance = math.dist(case["position"], OBSERVER)
    assert 50 < distance < 52
    output = {"sectors": saved, "case_distance_at_crash": distance, "corners": corners}
    (dest / "selection.json").write_text(json.dumps(output, indent=2))
    print(f"Prepared {len(rows)} villa placements in {len(saved)} sectors. Crash observer distance {distance:.3f} m.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=("inventory","stage"))
    args = parser.parse_args()
    inventory() if args.action == "inventory" else stage()
