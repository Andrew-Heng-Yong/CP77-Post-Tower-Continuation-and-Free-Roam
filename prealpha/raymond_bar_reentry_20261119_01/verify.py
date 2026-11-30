"""Compare the cooked graphs, project the saved openings, and stage the verified Core."""
import copy
import json
import shutil
import sys
import zlib
from pathlib import Path

from runtime import HERE, PARENT, S29, build, overlay

sys.path.insert(0, str(HERE.parent / "phone_support_ph1"))
import model

WORK = HERE / "work"
BASE = HERE.parent / "ncart_paradise_install_20261118_01/installed_manifest.json"
REGISTRY = HERE.parent / "quest_resume_registry_20261112_01/evidence_02/resources.jsonl"
PREFIX = "towercontinued\\sidejobs_s29\\native\\base\\quest\\minor_quests\\mq040\\"
BAR = PREFIX + r"phases\mq040_bar_corpo.questphase"
SCENE = PREFIX + r"scenes\mq040_01_bar.scene"
ENTRY = r"towercontinued\sidejobs_s29\entries\mq040_biosculpt.questphase"
QUEST = "quests/minor_quest/mq040_biosculpt"
FIRST = QUEST + "/mq040_biosculpt/01_bar_encounter"
DECISION = QUEST + "/mq040_biosculpt/01a_intervene_decide"
PIN = "points_of_interest/minor_quests/mq040_biosculpt"
TAG = "PTFRS29_mq040_biosculpt_"
AREA = "#mq040_tr_elcoyote"


def normalize_names(obj):
    for item in model.walk(obj):
        if item.get("$type") == "TweakDBID" and item["$storage"] == "string":
            data = item["$value"].encode()
            item.update({"$storage": "uint64", "$value": str((len(data) << 32) | zlib.crc32(data))})
    return obj


def resolved(path):
    root = normalize_names(model.read(path)["Data"]["RootChunk"])
    handles = {v["HandleId"]: v["Data"] for v in model.walk(root) if "HandleId" in v and "Data" in v}
    memo = {}

    def visit(x):
        if isinstance(x, list):
            return [visit(v) for v in x]
        if not isinstance(x, dict):
            return x
        key = x.get("HandleId", x.get("HandleRefId"))
        if key in handles:
            if key not in memo:
                memo[key] = visit(handles[key])
            return memo[key]
        return {k: visit(v) for k, v in x.items()}

    return visit(root)


def graph_checks(original, cooked):
    old = normalize_names(model.model(original[BAR]))
    current = normalize_names(model.model(cooked[BAR]))
    assert old["root/90"] == current["root/90"]
    checkpoint = (47, "Out", 81, "Inactive")
    expected = old["root"]
    assert checkpoint in expected["edges"] and (81, "Out", 17, "bar_encounter_in") in expected["edges"]
    expected["edges"] = sorted((47, "Out", 17, "bar_encounter_in") if e == checkpoint else e for e in expected["edges"])
    assert expected["nodes"][81]["type"]["path"]["realPath"] == PIN
    handler = expected["nodes"][17]
    assert handler["sceneFile"]["DepotPath"]["$value"] == SCENE
    enable, scenario = handler["interruptionOperations"]
    assert enable == {"$type": "scnToggleInterruption_InterruptionOperation", "enable": 1}
    assert scenario["scenarioId"]["id"] == 0
    stock, = scenario["scenarioOperations"]
    assert stock["interruptConditions"][0]["params"]["distance"] == 20
    area = old["root/90"]["nodes"][2]["condition"]["triggerAreaRef"]
    assert area["$value"] == AREA == old["root/90"]["nodes"][4]["condition"]["triggerAreaRef"]["$value"]
    for verb, inside in (("Interrupt", 0), ("Return", 1)):
        name = "scnCheckTrigger" + verb + "Condition"
        condition = {"$type": name, "params": {"$type": name+"Params", "inside": inside, "triggerArea": area}}
        operation = {"$type": f"scnOverride{verb}Conditions_InterruptionScenarioOperation",
                     verb.lower()+"Conditions": [condition]}
        if inside:
            scenario["scenarioOperations"].append(operation)
        else:
            scenario["scenarioOperations"][0] = operation
    handler["interruptionOperations"] = [scenario]
    handler["reapplyInterruptionOperationsAfterGameLoad"] = 1
    assert old == current
    phase_old = model.read(original[BAR])["Data"]["RootChunk"]
    phase_new = model.read(cooked[BAR])["Data"]["RootChunk"]
    assert {k:v for k,v in phase_old.items() if k != "graph"} == {k:v for k,v in phase_new.items() if k != "graph"}

    old_scene, new_scene = resolved(original[SCENE]), resolved(cooked[SCENE])
    graph = old_scene["sceneGraph"]
    nodes = {n["nodeId"]["id"]: n for n in graph["graph"]}
    assert len(nodes) == len(graph["graph"])
    assert set((p["nodeId"]["id"], p["name"]["$value"]) for p in old_scene["entryPoints"]) == {
        (1,"bar_encounter_in"), (389,"fight_won"), (527,"Start 9")}
    for entry, new_id in ((1,1061), (389,1062), (527,1063)):
        socket, = nodes[entry]["outputSockets"]
        assert new_id not in nodes
        node = {"$type": "scnInterruptManagerNode", "ffStrategy": "automatic",
                "interruptionOperations": [enable], "nodeId": {"$type":"scnNodeId","id":new_id},
                "outputSockets": [copy.deepcopy(socket)]}
        socket["destinations"] = [{"$type":"scnInputSocketId","isockStamp":{
            "$type":"scnInputSocketStamp","name":0,"ordinal":0},"nodeId":{"$type":"scnNodeId","id":new_id}}]
        graph["graph"].append(node)
    # Compare every original actor, saved scene node, timed cue, journal write and exit.
    assert old_scene == new_scene
    assert nodes[348]["questNode"]["type"]["path"]["realPath"] == FIRST
    assert nodes[347]["questNode"]["condition"]["triggerAreaRef"]["$value"] == "#mq040_tr_approach"
    assert nodes[943]["interruptionOperations"][0]["enable"] == nodes[945]["interruptionOperations"][0]["enable"] == 0
    entry_graph = model.model(original[ENTRY])["root"]
    assert entry_graph["nodes"][120]["condition"]["type"]["hours"] == 12
    assert (120,"Out",65006,"In") in entry_graph["edges"] and (65006,"Out",49,"In1") in entry_graph["edges"]
    assert entry_graph["nodes"][65006]["type"]["factName"] == TAG+"Entered"


def marker_projection(facts, journal):
    get = lambda k: facts.get(k, 0)
    if get("PostTowerFreeRoamActive") != 1 or get(TAG+"Issued") != 1 or get(TAG+"Entered") != 1 or get(TAG+"Fault"):
        return "keep"
    root, first, decision, pin = (journal.get(p, 1) for p in (QUEST, FIRST, DECISION, PIN))
    if pin not in (1,2) or any(v not in (1,2,3,4) for v in (root,first,decision)):
        return "keep"
    progressed = any(v != 1 for v in (root,first,decision))
    if progressed or any(get(k) for k in (TAG+"Finished","mq040_done","mq040_gangers_scene_done","mq040_mission_info")):
        return "hide" if pin == 2 else "keep"
    return "show" if pin == 1 and get("mq040_active") == 1 else "keep"


def check_fixtures():
    fixtures = build.read(WORK/"save_fixtures.json")["saves"]
    expected = {
        "ManualSave-31": ("keep","1/57875:65003",0),
        "ManualSave-32": ("keep","1/57875:120",0),
        "AutoSave-12": ("keep","1/57875/49/4:2",0),
        "AutoSave-13": ("show","1/57875/49/4/90:2",1),
        "AutoSave-2": ("show","1/57875/49/4/90:2",1),
        "AutoSave-0": ("show","1/57875/49/4/90:4",1),
        "AutoSave-1": ("keep","1/57875/49/4:48",1),
    }
    assert {s["slot"] for s in fixtures} == set(expected)
    for s in fixtures:
        action, owner, scenes = expected[s["slot"]]
        assert marker_projection(s["facts"],s["journal"]) == action, s["slot"]
        assert owner in s["handlers"] and s["private_bar_scene_records"] == scenes, s["slot"]
    paused = next(s for s in fixtures if s["slot"] == "AutoSave-0")
    f, j = paused["facts"], paused["journal"]
    assert marker_projection(f, j | {PIN:2}) == "keep"
    for state in (2,3,4):
        for path in (QUEST,FIRST,DECISION):
            assert marker_projection(f,j | {path:state, PIN:2}) == "hide"
            assert marker_projection(f,j | {path:state}) == "keep"
    for flag in (TAG+"Finished","mq040_done","mq040_gangers_scene_done","mq040_mission_info"):
        assert marker_projection(f | {flag:1},j | {PIN:2}) == "hide"
    for key, value in (("PostTowerFreeRoamActive",0),(TAG+"Issued",0),(TAG+"Entered",0),(TAG+"Fault",1),("mq040_active",0)):
        assert marker_projection(f | {key:value},j) == "keep"
    assert marker_projection(f,j | {QUEST:0}) == marker_projection(f,j | {PIN:4}) == "keep"
    return {s["slot"]:expected[s["slot"]][0] for s in fixtures}


def main():
    manifest_hash = "26D703A9084D8F6FD58E3BA98055E6C160085115B91E49E6B2EE12A359C5FC7A"
    assert build.sha(BASE) == manifest_hash
    base = build.read(BASE)
    assert build.sha(PARENT/"core_manifest.json") == base["core_manifest_sha256"]
    parent = build.read(PARENT/"core_manifest.json")
    assert base["core_files"] == parent["core_files"] and len(parent["core_files"]) == 51
    build.verify_rows(build.GAME,base["core_files"])
    build.verify_rows(PARENT/"package",parent["core_files"])
    donors = HERE.parent / "ncart_post_tower_20261118_01/work/pack_01/source"
    original = {}
    for line in REGISTRY.open(encoding="utf-8-sig"):
        item = json.loads(line)
        d = item["depot"]
        if d in (BAR,SCENE,ENTRY) and item.get("json"):
            path = Path(item["json"])
            assert d not in original and model.sha(path) == item["json_sha256"] and build.sha(donors/d) == item["sha256"]
            original[d] = path
    assert set(original) == {BAR,SCENE,ENTRY}
    packed = WORK/"pack_03"
    pack = build.read(packed/"readback.json")
    assert set(pack["changed"]) == {BAR,SCENE} and pack["unchanged_members"] == 1770 and pack["members"] == 1772
    assert pack["baseline_sha256"] == manifest_hash
    cooked = {d: WORK/pack["cook"]/"source"/(d+".json") for d in (BAR,SCENE)}
    graph_checks(original,cooked)
    projections = check_fixtures()
    reds = WORK/"runtime_02"/Path(S29).name
    compiled = WORK/"compile_02"
    proof = build.read(compiled/"assessment.json")
    assert reds.read_bytes() == overlay() and proof["source_after"][S29] == build.sha(reds)
    assert proof["changed_sources"] == [S29] and proof["status"] == "PASS"
    assert proof["compiled_sha256"] == build.sha(compiled/"cache/compiled.redscripts")
    assert b"SyncRaymondMarker" in (compiled/"cache/compiled.redscripts").read_bytes()
    archive = packed/"package"/build.ARCHIVE
    assert build.sha(archive) == pack["archive_sha256"]
    for d in (BAR,SCENE):
        assert build.sha(WORK/pack["cook"]/"source"/d) == build.sha(packed/"source"/d)
    candidate = HERE/"candidate_01"
    package = candidate/"package"
    candidate.mkdir(exist_ok=False)
    replacements = {S29:reds, build.ARCHIVE:archive}
    files = []
    for old in base["core_files"]:
        name = old["path"]
        dest = build.safe(package,name)
        dest.parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(replacements.get(name,PARENT/"package"/name),dest)
        actual = build.row(package,name)
        assert (old != actual) == (name in replacements)
        files.append(actual)
    build.verify_rows(package,files)
    build.write(candidate/"core_manifest.json",{"status":"STAGED_OFFLINE","baseline_sha256":manifest_hash,
        "predecessor_candidate_sha256":base["core_manifest_sha256"],"core_files":files,"changed_paths":sorted(replacements),
        "asset_assessment_sha256":build.sha(packed/"readback.json"),"compile_assessment_sha256":build.sha(compiled/"assessment.json")})
    result = {"status":"STAGED_OFFLINE","core_sha256":build.sha(candidate/"core_manifest.json"),
              "core_files":len(files),"archive_members":pack["members"],"unchanged_members":pack["unchanged_members"],
              "registered_scripts":proof["registered_sources"],"save_projections":projections,
              "game_writes":0,"save_writes":0,"gameplay":"pending"}
    build.write(candidate/"verification.json",result)
    print(json.dumps(result))


if __name__ == "__main__":
    main()
