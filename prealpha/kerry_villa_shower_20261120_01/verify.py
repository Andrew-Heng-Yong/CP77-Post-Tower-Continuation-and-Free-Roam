"""Read back the pinned 11:09 dump and the installed villa, mirror and broadcast."""
import hashlib
import json
import sqlite3
import struct
import sys
from pathlib import Path


CASE = Path(__file__).resolve().parent
WORK = CASE / "work"
ROOT = CASE.parents[1]
ASSETS = WORK / "assets_02"
sys.path.insert(0, str(ROOT / "tools"))
sys.path.insert(0, str(ROOT / "research/finalboards_dismissal/tooling/python"))
from inspect_native_crash import Dump
import pefile


def read_json(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def sha(path):
    with path.open("rb") as source:
        return hashlib.file_digest(source, "sha256").hexdigest().upper()


def fnv(text):
    value = 0xCBF29CE484222325
    for byte in text.encode("ascii"):
        value = ((value ^ byte) * 0x100000001B3) & 0xFFFFFFFFFFFFFFFF
    return value


def scene_nodes(scene):
    return {item["Data"]["nodeId"]["id"]: item["Data"] for item in scene["sceneGraph"]["Data"]["graph"]}


def destinations(node, name=0, ordinal=0):
    socket, = (s for s in node["outputSockets"] if (s["stamp"]["name"], s["stamp"]["ordinal"]) == (name, ordinal))
    return [item["nodeId"]["id"] for item in socket["destinations"]]


def events(node):
    return [handle["Data"] for handle in node["events"]]


def archive_member(filename):
    path, = ASSETS.rglob(filename)
    return read_json(path)["Data"]["RootChunk"]


def verify_exception(exe):
    path = WORK / "capture/report/Cyberpunk2077.dmp"
    assert sha(path) == "DD9CD11ACBCC2F7791E5B699E60E8317AAB7203C5DA3015E82EF16CAAE344E4A"
    assert sha(exe) == "D36E74C47592E9C656AE250078CB40B2BE63C782AF5BFBEFF2280D43E653FAB4"
    dump = Dump(path)
    base, size, _ = next(m for m in dump.modules if m[2] == "Cyberpunk2077.exe")
    image = pefile.PE(str(exe), fast_load=True)
    try:
        def word(addr):
            captured = dump.read(addr, 8)
            if captured is not None:
                return int.from_bytes(captured, "little")
            assert base <= addr <= base + size - 8, hex(addr)
            value = int.from_bytes(image.get_data(addr - base, 8), "little")
            preferred = image.OPTIONAL_HEADER.ImageBase
            return value + base - preferred if preferred <= value < preferred + size else value

        def check_type(addr, name):
            getter = word(word(addr) + 8)
            code = image.get_data(getter - base, 8)
            assert code[:3] == bytes.fromhex("488b05")
            descriptor = word(getter + 7 + struct.unpack_from("<i", code, 3)[0])
            assert word(descriptor + 0x18) == fnv(name)

        state = dump.report()
        assert state["fault"] == "Cyberpunk2077.exe+0x257b06" and state["thread"] == 34188
        assert state["exception_parameters"] == ["0x0", "0x7ff71ce65bd2"]
        rsp = int(state["registers"]["rsp"], 16)

        # Locations from walking this exact image's AMD64 unwind table. Re-read
        # the saved return PCs and object links independently from the capture.
        saved_returns = {
            0x00: 0x269C67, 0x50: 0x269C1B, 0xA0: 0x26980D, 0xD0: 0x26AAF4,
            0x140: 0x26B46D, 0x190: 0x3A48F8, 0x1E0: 0x3A481E, 0x220: 0x3A3DDB,
            0x2C0: 0x3A3CCF, 0x300: 0x260ED4, 0x340: 0xBFCB28, 0x380: 0x1B4B99,
        }
        assert all(word(rsp + offset) == base + rva for offset, rva in saved_returns.items())
        check_type(word(rsp + 0x218), "animAnimNode_FacialMixerSlot")
        params = word(word(rsp + 0x318))
        check_type(params, "animMixerSlotParams")
        item = word(params + 0x38)
        assert item == word(rsp + 0x200) and word(params + 0x40) == 0x100000001
        loc_id = word(item + 0x40)
        female, male = [f"{gender}_{loc_id:016X}" for gender in ("f", "m")]
        assert word(item) == fnv(female) == int(state["registers"]["rdi"], 16)
        assert word(item + 8) == fnv(male) and loc_id == 0x32D40647678AE000
        graph = word(word(rsp + 0x368) + 0x20)
        check_type(graph, "animAnimGraph")
        graph_key = word(graph + 0x30)
        sets = word(rsp + 0xC8)
        assert word(rsp + 0x30) == 4 and word(sets + 0x58) == 0x500000005
        handles = word(sets + 0x50)
        previous_key = word(word(handles + 16 * 3) + 0x30)
        invalid = word(handles + 16 * 4)
        assert invalid == base + 0x3059C88
        # The value in the fifth handle is itself a table of code pointers.
        assert all(base <= word(invalid + 8 * i) < base + size for i in range(4))
        return {
            "dump_sha256": sha(path), "exe_sha256": sha(exe), "thread": state["thread"], "fault": state["fault"],
            "invalid_read": state["exception_parameters"][1], "checked_return_rvas": [hex(v) for v in saved_returns.values()],
            "mixer": "animAnimNode_FacialMixerSlot", "request_type": "animMixerSlotParams", "requested_clip_count": 1,
            "female_clip": female, "female_cname": f"{fnv(female):016x}", "male_clip": male, "male_cname": f"{fnv(male):016x}",
            "loc_id": str(loc_id), "graph_depot_key": f"{graph_key:016x}",
            "sets_in_list": 5, "bad_zero_based_index": 4, "bad_handle_value": dump.module(invalid),
            "preceding_set_depot_key": f"{previous_key:016x}",
        }
    finally:
        image.close()
        dump.data.close()
        dump.file.close()


def growl_queue(value, route=()):
    if isinstance(value, dict):
        if value.get("$type", "").endswith("NodeDefinition") and isinstance(value.get("id"), int):
            route = (*route, value["id"])
        if value.get("$type") == "questRadioStationAnnouncementEventStruct":
            if value["radioStationName"]["$value"] == "radio_station_12_growl_fm":
                yield route, value
        for child in value.values():
            yield from growl_queue(child, route)
    elif isinstance(value, list):
        for child in value:
            yield from growl_queue(child, route)


def verify_broadcast(crash):
    growl = archive_member("radio_growl.scene.json")
    nodes = scene_nodes(growl)
    entry, = (e for e in growl["entryPoints"] if e["name"]["$value"] == "fluff_06_change")
    assert destinations(nodes[entry["nodeId"]["id"]]) == [21]
    event, = (e for e in events(nodes[21]) if e.get("screenplayLineId", {}).get("id") == 6145)
    line, = (x for x in growl["screenplayStore"]["lines"] if x["itemId"]["id"] == 6145)
    assert (event["visualStyle"], event["startTime"], event["duration"]) == ("radio", 0, 13405)
    assert line["locstringId"]["ruid"] == crash["loc_id"]
    assert line["femaleLipsyncAnimationName"]["$value"] == crash["female_clip"]
    assert line["maleLipsyncAnimationName"]["$value"] == crash["male_clip"]
    actor, = (a for a in growl["actors"] if a["actorId"] == line["speaker"])
    binding = actor["findActorInContextParams"]
    assert (actor["actorName"], binding["contextualName"], binding["specRecordId"]["$value"]) == ("ash", "Voice", "Character.Ash")
    native = list(growl_queue(archive_member("radio_content.questphase.json")))
    private = list(growl_queue(archive_member("radio_owner.questphase.json")))
    assert native == private and len(native) == 35
    (route, announcement), = (row for row in native if row[1]["sceneInput"]["$value"] == "fluff_06_change")
    assert route == (17, 29, 40) and announcement["speaker"] == "Ash" and announcement["queueAnnouncement"] == 1
    depot = announcement["announcementScene"]["DepotPath"]["$value"]
    db_path = ROOT / "prealpha/johnny_dialogue_index_20261107_02/index_05/dialogue.sqlite3"
    with sqlite3.connect(db_path.as_uri() + "?mode=ro&immutable=1", uri=True) as db:
        total, = db.execute("SELECT count(*) FROM lines").fetchone()
        rows = db.execute(
            "SELECT resources.depot, line_id, loc_id FROM lines JOIN roots USING(root_id) "
            "JOIN resources USING(resource_id) WHERE male_lipsync=? OR female_lipsync=?",
            (crash["male_clip"], crash["female_clip"]),
        ).fetchall()
    assert rows == [(depot, "6145", crash["loc_id"])]
    return {"depot": depot, "entry": "fluff_06_change", "section": 21, "line": 6145, "speaker": "Ash",
            "context": "Voice", "indexed_lines": total, "matching_indexed_lines": len(rows),
            "station": announcement["radioStationName"]["$value"], "queue_node": list(route),
            "matching_growl_announcements_in_each_phase": len(native)}


def verify_shower():
    scene = archive_member("kerry_services.scene.json")
    nodes = scene_nodes(scene)
    count = sum(e["Data"]["$type"] == "scnDialogLineEvent" for n in nodes.values() for e in n.get("events", []))
    assert count == 0 and destinations(nodes[47]) == [51, 1064]
    start = events(nodes[51])[0]
    body = start["animName"]["Data"]["unk1"][0]["$value"]
    assert start["startTime"] == 0 and body == "stand__2h_on_sides__01__to__stand_wall_lean0__2h_on_wall__01"
    return {"scene_nodes": len(nodes), "dialogue_events": count, "choice_node": 47, "destinations": [51, 1064],
            "body_animation": body, "body_cname": f"{fnv(body):016x}"}


def verify_mirror():
    native = archive_member("mirror_scene_kerrys_villa.scene.json")
    private = archive_member("m20.scene.json")
    native_nodes, nodes = scene_nodes(native), scene_nodes(private)
    def exit_condition(graph):
        return graph[4409]["questNode"]["Data"]["condition"]["Data"]
    before, after = exit_condition(native_nodes), exit_condition(nodes)
    assert before["type"] == after["type"] == "IsOutside"
    short, full = (c["triggerAreaRef"]["$value"] for c in (before, after))
    assert short == "#mirror_tr_kerrys_villa" and full.startswith("$/03_night_city/") and full.endswith("/" + short)
    before["triggerAreaRef"]["$value"] = full
    assert native == private  # Includes all animation, camera, device, VFX and actor fields.
    assert destinations(nodes[4]) == [1044] and destinations(nodes[1044]) == [1045]
    assert destinations(nodes[1045]) == [1047] and destinations(nodes[1047]) == [4444]
    assert nodes[1044]["questNode"]["Data"]["condition"]["Data"]["type"]["Data"]["gender"]["$value"] == "Female"
    spawn = nodes[1045]["questNode"]["Data"]["actions"][0]["type"]["Data"]
    assert spawn["action"] == "Activate" and spawn["entityReference"]["dynamicEntityUniqueName"]["$value"].endswith("mirror_female")
    assert nodes[1047]["questNode"]["Data"]["condition"]["Data"]["type"]["Data"]["$type"] == "questCharacterSpawned_ConditionType"
    timeline = events(nodes[4444])
    early = [e for e in timeline if e["startTime"] <= 100]
    assert len(early) == 3 and all(e["$type"] == "scnPlaySkAnimEvent" and e["actorComponent"]["$value"] == "body" for e in early)
    socket, = (e for e in timeline if e["$type"] == "scneventsSocket" and e["startTime"] == 500)
    assert destinations(nodes[4444], socket["osockStamp"]["name"], socket["osockStamp"]["ordinal"]) == [1054]
    power = nodes[1054]["questNode"]["Data"]["type"]["Data"]["params"][0]["Data"]
    assert power["deviceAction"]["$value"] == "ForceON" and power["objectRef"]["$value"] == "#smart_mirror_dvc_curved_right_kerrys"
    assert destinations(nodes[1054]) == [1055] and destinations(nodes[1055]) == [1053]
    delay = nodes[1055]["questNode"]["Data"]["condition"]["Data"]["type"]["Data"]
    assert (delay["seconds"], delay["miliseconds"]) == (1, 0)
    plane = nodes[1053]["questNode"]["Data"]["type"]["Data"]
    assert plane["objectRef"]["$value"] == "#mirror_plane_kerrys_villa" and plane["show"] == 1
    camera, = (e for e in timeline if e["$type"] == "scneventsCameraParamsEvent")
    assert (camera["startTime"], camera["fovValue"], camera["isPlayerCamera"]) == (850, 26, 1)
    assert not private["effectDefinitions"] and not private["effectInstances"]
    return {"nodes": len(nodes), "changed_fields": 1, "changed_node": 4409, "change": "IsOutside trigger reference",
            "female_entry_route": [4, 1044, 1045, 1047, 4444], "first_100ms_events": len(early),
            "first_100ms_event_type": "body animation", "device_power_on_ms": 500, "camera_fov_start_ms": 850,
            "camera_fov": 26, "plane_visibility_delay_from_power_ms": 1000, "scene_effect_instances": 0}


def main():
    for item in read_json(WORK / "capture/capture.json"):
        assert sha(WORK / "capture" / item["path"]) == item["sha256"]
    archives = read_json(ASSETS / "providers.json")
    assert archives["managed_files"] == 53 and archives["archive_count"] == 137
    records = archives["providers"]
    assert len({r["depot"] for r in records}) == len(records) == 12 and all("decode_error" not in r for r in records)
    old_manifest = read_json(ROOT / "prealpha/tower_startup_recap_20261119_01/installed_manifest.json")
    crash = verify_exception(Path(old_manifest["game_root"]) / "bin/x64/Cyberpunk2077.exe")
    by_key = {r["key"]: r for r in records}
    graph = by_key[crash["graph_depot_key"]]["depot"]
    assert graph.endswith(r"\player_woman_paperdoll_sermo.animgraph")
    previous = by_key[crash["preceding_set_depot_key"]]
    assert previous["depot"].endswith(r"\sts_hey_rey_06_gangers\v.anims") and previous["matching_clips"] == []
    result = {"installation": {"managed_files": 53, "archives": 137},
              "crash": dict(crash, graph=graph, preceding_set=previous["depot"]),
              "broadcast": verify_broadcast(crash), "shower": verify_shower(), "mirror": verify_mirror(),
              "providers": [{"depot": r["depot"], "archive": r["archive"], "sha256": r["sha256"]} for r in records]}
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
