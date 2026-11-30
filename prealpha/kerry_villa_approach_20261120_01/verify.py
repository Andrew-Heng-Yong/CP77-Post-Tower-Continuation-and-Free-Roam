"""Check the new crash, saved listeners and the packed villa entry condition."""
from copy import deepcopy
import ctypes
import json
import math
from pathlib import Path
import re
import struct
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
WORK = HERE / "work"
LAST = HERE.parent / "kerry_villa_stability_20261120_01"
GATE = HERE.parent / "kerry_driveway_20261120_01"
SCENE = HERE.parent / "kerry_villa_scene_20261120_01/work/repair_01"
sys.path[:0] = [str(LAST), str(ROOT/"tools"), str(ROOT/"research/finalboards_dismissal/tooling/python")]
from prepare import fnv64, property_shape, read, sha, unpack_first_buffer
from assess import measure
from inspect_native_crash import Dump
import pefile

ARCHIVE = "archive/pc/mod/zzzz_PTFR_Combined.archive"
BEFORE = "ED02C104FB1F2164D0358EB70BC1BB1B12C5E0E9792492C7F51D0584743C16DF"
AFTER = "B352CEF19095ABB484FF0BFA11C96DBCCA50F054B2DB62F6382356B04E1B73A2"
SAVE = "45E53F9DCEF6C3D098D6329527AAB46ED16E9491FCA91A1697F5A5931DE210BE"
THRESHOLD = 32
DEVICES = ("dlc6_apart_kerry_villa_apartment_scene_stash", "dlc6_apart_kerry_invis_wardrobe")
NATIVE_ROUTE = "0/2/82/3/17/154/2/13/94/11/2"
MOD_ROUTE = "1/64078/3"


def crash(exe):
    capture = WORK / "capture"
    for entry in read(capture / "capture.json"):
        assert sha(capture / entry["path"]) == entry["sha256"]
    path = capture / "report/Cyberpunk2077.dmp"
    assert sha(path) == "9FE0452C0999E4F0BDE14F78230421C1CA6D6D007DB870BF68F2A203B71BC599"
    assert sha(exe) == "D36E74C47592E9C656AE250078CB40B2BE63C782AF5BFBEFF2280D43E653FAB4"
    assert sha(capture / "report/attch/sav.dat") == SAVE
    dump = Dump(path)
    image = pefile.PE(str(exe),fast_load=True)
    base, size, _ = next(m for m in dump.modules if m[2] == "Cyberpunk2077.exe")
    try:
        def word(addr):
            data = dump.read(addr,8)
            if data is not None:
                return int.from_bytes(data,"little")
            assert base <= addr <= base + size - 8
            v = int.from_bytes(image.get_data(addr-base,8),"little")
            preferred = image.OPTIONAL_HEADER.ImageBase
            return v + base - preferred if preferred <= v < preferred+size else v

        def check_class(obj,name):
            getter = word(word(obj)+8)
            code = image.get_data(getter-base,8)
            assert code[:3] == bytes.fromhex("488b05")
            descriptor = word(getter+7+struct.unpack_from("<i",code,3)[0])
            assert word(descriptor+0x18) == fnv64(name)

        state = dump.report()
        regs = {k:int(v,16) for k,v in state["registers"].items()}
        assert state["fault"] == "Cyberpunk2077.exe+0x607005" and state["thread"] == 12424
        victim, sibling = regs["rcx"], regs["r8"]
        assert word(regs["rbx"]) == victim == regs["rsi"] == sibling+0x60
        assert word(victim) == regs["rax"] == word(sibling)+1
        check_class(sibling,"worlduiAdvertisementWidgetNodeInstanceWrapper")
        check_class(word(sibling+0x10),"worldAdvertisementNodeInstance")
        assert dump.read(word(victim+0x10),8) is None
        sp = regs["rsp"]
        assert word(sp+0x48) == base+0xeb1cc1
        layer = word(sp+0x60)
        check_class(layer,"inkAdvertisementsLayer")
        assert word(word(layer)+0x1f8) == base+0x606f88
        assert word(layer+0x150) <= regs["rdi"] < regs["r14"]
        assert word(word(regs["rdi"])+0x180) == regs["rbx"]
        info = next((capture/"report/attch").glob("*.txt")).read_text(encoding="utf-8-sig")
        pos = json.loads(re.search(r'"Streaming/LastObserverPosition@[^"]+":"([^"]+)"',info)[1])
        assert pos == [211,1074,202]
        return {"dump_sha256":sha(path),"fault":state["fault"],"thread":state["thread"],
                "observer":pos,"layer":"inkAdvertisementsLayer",
                "object":"worlduiAdvertisementWidgetNodeInstanceWrapper","table_difference_bytes":1,
                "individual_advertisement":"world instance data absent from minidump",
                "save_sha256":SAVE,"player_report":"approaching the villa or front gate"}
    finally:
        dump.data.close()
        dump.file.close()
        image.close()


def walk(o):
    if isinstance(o,dict):
        yield o
        for v in o.values():
            yield from walk(v)
    elif isinstance(o,list):
        for v in o:
            yield from walk(v)


def canonical(o):
    """Preserve sharing and all graph edges across the serializer's handle renumbering."""
    value = deepcopy(o)
    handles = {}
    for obj in walk(value):
        if "HandleId" in obj:
            key = obj["HandleId"]
            assert key not in handles
            handles[key] = str(len(handles))
    for obj in walk(value):
        for tag in ("HandleId","HandleRefId"):
            if tag in obj:
                obj[tag] = handles[obj[tag]]
    return value


def node(graph, number):
    result, = [h["Data"] for h in graph["nodes"] if h["Data"]["id"]==number]
    return result


def packed_condition(targets):
    pack = read(WORK/"package_01/pack.json")
    assert (pack["baseline"],pack["archive"],pack["members"],pack["preserved"]) == (BEFORE,AFTER,1779,1778)
    assert sha(WORK/"package_01"/ARCHIVE) == AFTER
    assert sha(WORK/"package_01/packed.questphase") == pack["new_owner"]
    assert sha(WORK/"inputs_01/owner.questphase") == pack["old_owner"]
    decoded = WORK/"decoded_01"
    before = read(decoded/"owner.questphase.json")["Data"]
    after = read(decoded/"packed.questphase.json")["Data"]
    original = canonical(before)
    canonical(after)
    g = after["RootChunk"]["graph"]["Data"]
    inner = node(g,3)
    assert [p["prefabNodeRef"]["$value"] for p in inner["phaseInstancePrefabs"]] == ["#dlc6_apart_kerry_villa"]
    wait = node(inner["phaseGraph"]["Data"],3)["condition"]["Data"]
    assert wait["$type"] == "questLogicalCondition" and wait["operation"] == "AND" and len(wait["conditions"])==14
    addition = wait["conditions"].pop()["Data"]
    assert canonical(after) == original
    assert addition["operation"]=="OR" and len(addition["conditions"]) == len(DEVICES)
    native = read(decoded/"donor.questphase.json")["Data"]["RootChunk"]["graph"]["Data"]
    for number in (42,197):
        native = node(native,number)["phaseGraph"]["Data"]
    donor = node(native,71)["condition"]["Data"]
    for name,handle in zip(DEVICES,addition["conditions"]):
        expect = deepcopy(donor)
        op = expect["type"]["Data"]
        obj = op["distanceDefinition1"]["Data"]
        distance = op["distanceDefinition2"]["Data"]
        assert obj["entityRef"]["Data"]["refLocalPlayer"] == 1 and obj["nodeRef2"]["type"] == "EntityRef"
        assert obj["nodeRef2"]["reference"]["$value"] == "#sq028_kerry_vinyl_switch"
        assert op["comparisonType"] == "LessOrEqual" and distance["distanceValue"] == 5
        obj["nodeRef2"]["reference"]["$value"] = targets[name]["reference"]
        distance["distanceValue"] = THRESHOLD
        assert canonical(handle["Data"]) == canonical(expect)
    return pack


def scene_marker(game):
    catalog = read(WORK/"markers_02/providers.json")
    native = [v for v in catalog if v["marker_text"]]
    assert len(catalog)==6 and {r["archive"] for r in native}=={"basegame_3_nightcity.archive","ep1_1_nightcity.archive"}
    library=ctypes.CDLL(str(game/"bin/x64/oo2ext_7_win64.dll"))
    transforms=[]
    for r in native:
        path=WORK/"markers_02"/(Path(r["archive"]).stem+"_"+Path(r["depot"]).name)
        assert sha(path)==r["sha256"]
        raw=path.read_bytes()
        ref, = re.findall(rb"\$/[ -~]{1,550}/#dlc6_sm_apart_kerry_villa_interactions(?=[^ -~])",raw)
        key=fnv64(ref.decode().replace("#",""))
        data=unpack_first_buffer(raw,library)
        offset, = [i for i in range(0,len(data),144) if struct.unpack_from("<Q",data,i+88)[0]==key]
        transforms.append((struct.unpack_from("<3f",data,offset),struct.unpack_from("<4f",data,offset+16)))
    assert len(transforms)==2 and transforms[0]==transforms[1]
    return transforms[0]


def geometry(game, latest):
    sector = next((GATE/"work/providers").rglob("quest_a0d9d95e675f2f21.streamingsector"))
    assert sha(sector)=="35C96AB359513513493F3EE01D33F74B34B79E834036C71145BE72CE7B219D3B"
    world = read(sector.with_suffix(".streamingsector.json"))["Data"]["RootChunk"]
    targets={}
    for name in DEVICES:
        idx, = [i for i,h in enumerate(world["nodes"]) if h["Data"]["debugName"]["$value"]=="{"+name+"}"]
        ref, = [n["$value"] for n in world["nodeRefs"] if n["$value"].endswith("/#"+name)]
        setup, = [n for n in world["nodeData"]["Data"] if int(n["nodeIdx"])==idx]
        assert world["nodes"][idx]["Data"]["$type"]=="worldEntityNode" and "#dlc6_apart_kerry_villa/" in ref
        assert int(setup["globalNodeId"]["hash"]) == fnv64(ref.replace("#",""))
        pos = [setup["transform"]["position"][axis] for axis in "XYZ"]
        assert setup["streamingDistance"] == 50 > THRESHOLD
        targets[name] = {"position":pos,"reference":ref,"streaming_distance":50}
    marker,(qx,qy,qz,qw)=scene_marker(game)
    assert qx==qy==0 and abs(qz*qz+qw*qw-1)<1e-5
    assert sha(SCENE/"packed.scene")=="8824520DFB6D8BFF508C2F6F0C2CEA3157BD853C6F3360E7C2459809D43C9A6A"
    scene=read(SCENE/"decoded/packed.scene.json")["Data"]["RootChunk"]
    spots={}
    for h in scene["sceneGraph"]["Data"]["graph"]:
        n=h["Data"]
        if n.get("mode") != "attachToWorld":
            continue
        a=n["atwParams"]["entityPosition"]
        spots[str(n["nodeId"]["id"])]=[marker[0]+(1-2*qz*qz)*a["X"]-2*qw*qz*a["Y"],
                                      marker[1]+2*qw*qz*a["X"]+(1-2*qz*qz)*a["Y"],marker[2]+a["Z"]]
    assert set(spots)=={"4","47","1616","1739"}
    old=read(GATE/"crash_readback.json")["reports"]
    saved=read(WORK/"capture/report/attch/metadata.9.json")["Data"]["metadata"]["playerPosition"]
    outside={"autosave":[saved[axis] for axis in "XYZ"],"09:45":old[0]["observer"],
             "09:55":old[1]["observer"],"12:30":latest}
    poly,height=property_shape()
    def distances(pos):
        return [round(math.dist(pos,v["position"]),2) for v in targets.values()]
    gate={n:distances(p) for n,p in outside.items()}
    reach={n:distances(p) for n,p in spots.items()}
    assert min(x for values in gate.values() for x in values)>80
    assert max(x for values in reach.values() for x in values)<22
    inside = [measure(p,poly,height) for p in spots.values()]
    assert all(v["inside_xy"] and v["inside_z"] for v in inside)
    return targets,{"radius_m":THRESHOLD,"entry_distances_m":gate,"prompt_distances_m":reach,
                    "latest_at_native_boundary":measure(latest,poly,height)}


def main():
    root=read(HERE.parent/"tower_startup_recap_20261119_01/installed_manifest.json")
    game=Path(root["game_root"])
    finding=crash(game/"bin/x64/Cyberpunk2077.exe")
    targets,distances=geometry(game,finding["observer"])
    package=packed_condition(targets)
    owners=read(WORK/"all_villa_owners.json")
    assert owners["save_sha256"]==SAVE and len(owners["roots"])==2 and all(r["matched"] for r in owners["roots"])
    assert NATIVE_ROUTE in owners["paths"]
    assert any(row["route"]==MOD_ROUTE and row["node"]==3 for row in owners["registrations"])
    assert not any(row["route"] in (NATIVE_ROUTE,"0/2/82/3/22/4/15/68") for row in owners["registrations"])
    providers=read(WORK/"providers_before.json")
    assert providers["archives"]==137 and len(providers["members"])==6
    for sector in read(LAST/"verification.json")["sectors"]:
        path=LAST/"work/pack_01/readback"/sector["depot"]
        assert sha(path)==sector["packed"]
        assert not any("Advertisement" in n["Data"]["$type"] for n in read(path.with_suffix(".streamingsector.json"))["Data"]["RootChunk"]["nodes"])
    result={"status":"VERIFIED_GATE_TEST","crash":finding,"package":package,"targets":targets,"geometry":distances,
            "saved_listener":MOD_ROUTE+" node 3","native_villa_listener":False,"providers":providers,
            "same_scene_and_exit":True,"live_result":"pending"}
    print(json.dumps(result,indent=2))


if __name__=="__main__":
    main()
