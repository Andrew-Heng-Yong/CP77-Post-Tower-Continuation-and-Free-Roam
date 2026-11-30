"""Verify the captured fault, packed placements, identities and range boundaries."""
import ctypes
import itertools
import json
import math
from pathlib import Path
import struct
import sys
import zlib

from prepare import (FAULT_ID, HERE, OBSERVER, PREVIOUS, ROOT, SECTORS, TEMPLATE, VILLA, WORK, document, fnv64,
                     property_shape, read, sha, unpack_first_buffer)

sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "research/finalboards_dismissal/tooling/python"))
from inspect_native_crash import Dump
import pefile


def crash_readback(exe):
    path = WORK / "capture/report/Cyberpunk2077.dmp"
    assert sha(path) == "FD40D925F473B022B7F3837E2BE723E30334F0BD6BDBB9CD289729E09C317DC6"
    assert sha(exe) == "D36E74C47592E9C656AE250078CB40B2BE63C782AF5BFBEFF2280D43E653FAB4"
    dump, image = Dump(path), pefile.PE(str(exe), fast_load=True)
    try:
        base, size, _ = next(m for m in dump.modules if m[2] == "Cyberpunk2077.exe")
        def q(addr):
            data = dump.read(addr, 8)
            if data is not None:
                return int.from_bytes(data, "little")
            assert base <= addr < base+size
            value = int.from_bytes(image.get_data(addr-base, 8), "little")
            pref = image.OPTIONAL_HEADER.ImageBase
            return value+base-pref if pref <= value < pref+size else value
        def check_type(vtable, name):
            getter = q(vtable)
            code = image.get_data(getter-base, 8)
            assert code[:3] == bytes.fromhex("488b05")
            descriptor = q(getter+7+struct.unpack_from("<i",code,3)[0])
            assert q(descriptor+0x18) == fnv64(name)
        state = dump.report()
        assert state["fault"] == "Cyberpunk2077.exe+0xb0c78a" and state["thread"] == 26616
        assert state["exception_parameters"] == ["0x0","0xffffffffffffffff"]
        owner, attachment, handle = [int(state["registers"][reg],16) for reg in ("rsi","rcx","rbx")]
        check_type(q(owner), "gameContainerObjectSingleItem")
        assert q(owner+0x48) == FAULT_ID and q(owner+0x60) == fnv64(TEMPLATE)
        item = "Items.generic_kerry_negative_review_1_shard"
        assert q(owner+0x2B0) == (len(item)<<32 | zlib.crc32(item.encode()))
        appearance = "shard_case_container_neokitsch_c"
        assert q(owner+0x50) == fnv64(appearance) and dump.read(owner+0x156,1) == b"\x06"
        parent = q(owner+0xB0)
        assert q(parent+0x40) == fnv64("entPlaceholderComponent")
        assert q(parent+0x78) == 0x600000006
        first = q(parent+0x70)
        assert handle == first+16 and q(handle) == attachment and q(attachment+0x30) == parent
        sibling = q(first)
        check_type(q(sibling), "entHardAttachment")
        assert q(sibling+0x30) == parent and q(attachment) == q(sibling)+4
        assert int(state["registers"]["rax"],16) == q(attachment)
        position = [n/131072 for n in struct.unpack("<3i",dump.read(parent+0xE0,12))]
        return {"thread":26616, "fault":state["fault"], "report_sha256":sha(path), "entity_status":"Uninitializing",
                "template":TEMPLATE, "entity_type":"gameContainerObjectSingleItem","appearance":appearance,"item":item,
                "global_id":str(FAULT_ID), "world_position":position, "last_observer":OBSERVER, "attachments":6,
                "attachment_index":1, "aligned_neighbour_type":"entHardAttachment", "dispatch_table_difference_bytes":4}
    finally:
        dump.data.close()
        dump.file.close()
        image.close()


def segments(data):
    assert struct.unpack_from("<I",data,28)[0] == len(data)
    header = bytearray(data[:160])
    (header_crc,) = struct.unpack_from("<I",header,32)
    struct.pack_into("<I",header,32,0xDEADBEEF)
    assert zlib.crc32(header) == header_crc
    table,count,crc = struct.unpack_from("<3I",data,100)
    assert zlib.crc32(data[table:table+24*count]) == crc
    rows = list(struct.iter_unpack("<6I",data[table:table+24*count]))
    for _,_,offset,n,_,stored in rows:
        assert zlib.crc32(data[offset:offset+n]) == stored
    return table,rows


def equivalent_values(left, right):
    if left == right:
        return True
    if isinstance(left, dict) and isinstance(right, dict) and left.keys() == right.keys():
        if left.get("$type") == right.get("$type") == "CName" and {left.get("$storage"),right.get("$storage")} == {"string","uint64"}:
            name, number = (left,right) if left["$storage"] == "string" else (right,left)
            return fnv64(name["$value"]) == int(number["$value"])
        return all(equivalent_values(left[k], right[k]) for k in left)
    if isinstance(left, list) and isinstance(right, list) and len(left) == len(right):
        return all(equivalent_values(a,b) for a,b in zip(left,right))
    return False


def verify_sector(entry, library, corners):
    native_path = WORK / entry["native_file"]
    packed_path = WORK / "pack_01/readback" / entry["depot"]
    assert sha(native_path) == entry["native"] and sha(packed_path) == entry["candidate"]
    before = document(native_path.with_suffix(".streamingsector.json"))
    after = document(packed_path.with_suffix(".streamingsector.json"))
    raw, new = native_path.read_bytes(), packed_path.read_bytes()
    table,left = segments(raw)
    table2,right = segments(new)
    assert table == table2 and len(left) == len(right)
    end = table+24*len(left)
    assert raw[160:table] == new[160:table] and raw[end:left[0][2]] == new[end:right[0][2]]
    assert raw[left[0][2]+left[0][3]:] == new[right[0][2]+right[0][3]:]
    assert all((a[0:2],a[3:]) == (b[0:2],b[3:]) for a,b in zip(left[1:],right[1:]))
    original = bytearray(unpack_first_buffer(raw, library))
    nodes = after["nodes"]
    refs = {fnv64(n["$value"].replace("#","")):n["$value"] for n in after["nodeRefs"] if n["$storage"]=="string"}
    by_id = {int(r["id"]):r for r in entry["rows"]}
    seen = set()
    for i, placement in enumerate(after["nodeData"]["Data"]):
        gid = int(placement["globalNodeId"]["hash"])
        if gid not in by_id:
            continue
        r = by_id[gid]
        assert gid not in seen and refs[gid] == r["node_ref"] and refs[gid].startswith(VILLA)
        seen.add(gid)
        assert i == r["instance"] and int(placement["nodeIdx"]) == r["node"]
        assert nodes[r["node"]]["Data"]["entityTemplate"]["DepotPath"]["$value"] == TEMPLATE
        distance = placement["streamingDistance"]
        assert distance == r["new"] and all(math.dist(r["position"],c)+2 <= distance for c in corners)
        assert math.dist(r["position"], (425,1094,204)) > distance
        struct.pack_into("<f",original,144*i+0x7C,distance)
        # WolvenKit projects each instance into both tables. Check both against
        # the copied native document, including every other field and variant.
        for table_name in ("nodeData","persistentNodes"):
            old_rows = before[table_name]["Data"] if table_name=="nodeData" else before[table_name]
            p, = [p for p in old_rows if int(p["globalNodeId"]["hash"])==gid]
            assert p["streamingDistance"] == 50
            p["streamingDistance"] = distance
    assert seen == by_id.keys() and equivalent_values(before, after)
    assert original == unpack_first_buffer(new, library)
    return {"depot":entry["depot"],"source":entry["native"],"packed":entry["candidate"],
            "instances":len(after["nodeData"]["Data"]),"edits":len(seen),"unchanged_auxiliary_buffers":len(left)-1}


def main():
    manifest = read(HERE.parent / "tower_startup_recap_20261119_01/installed_manifest.json")
    game = Path(manifest["game_root"])
    for row in read(WORK / "capture/capture.json"):
        assert sha(WORK/"capture"/row["path"]) == row["sha256"]
    crash = crash_readback(game/"bin/x64/Cyberpunk2077.exe")
    save_hash = sha(WORK / "capture/report/attch/sav.dat")
    assert save_hash == "45E53F9DCEF6C3D098D6329527AAB46ED16E9491FCA91A1697F5A5931DE210BE"
    plan = read(WORK/"sectors_01/selection.json")
    polygon,height = property_shape()
    corners = [(*xy,z) for xy,z in itertools.product(polygon,height)]
    lib = ctypes.CDLL(str(game/"bin/x64/oo2ext_7_win64.dll"))
    sectors = [verify_sector(entry,lib,corners) for entry in plan["sectors"]]
    assert {Path(s["depot"]).name for s in sectors} == SECTORS
    rows = [r for sector in plan["sectors"] for r in sector["rows"]]
    assert len(rows) == len({r["id"] for r in rows}) == 18
    case, = [r for r in rows if int(r["id"]) == FAULT_ID]
    assert math.dist(case["position"],crash["world_position"]) < .001 and case["item"] == crash["item"]
    assert 50 < math.dist(case["position"],OBSERVER) < case["new"] == 110
    packed = read(WORK/"pack_01/pack.json")
    assert packed["before"] == read(PREVIOUS/"installed_manifest.json")["installed_archive_sha256"]
    assert packed["preserved"] == packed["before_members"] == 1776 and packed["candidate_members"] == 1779
    assert sha(WORK/"pack_01/archive/pc/mod/zzzz_PTFR_Combined.archive") == packed["candidate"]
    report = {"status":"PACKED_RANGE_VERIFIED","candidate":packed["candidate"],"before":packed["before"],
              "existing_members_preserved":1776, "candidate_members":1779, "save_sha256":save_hash, "crash":crash,
              "distance_at_crash":round(math.dist(case["position"],OBSERVER),3),"old_range":50,"new_case_range":110,
              "placements":len(rows), "range_min":min(r["new"] for r in rows),"range_max":max(r["new"] for r in rows),
              "sectors":sectors,"property_corners_tested":len(corners),"complete_root_equality_after_range_substitution":True,
              "original_placement_ids":[r["id"] for r in rows]}
    print(json.dumps(report,indent=2))


if __name__ == "__main__":
    main()
