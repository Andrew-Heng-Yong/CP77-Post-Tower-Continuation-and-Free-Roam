"""Verify the serialized room graph, save fixtures and complete replacement package."""
from collections import Counter
from pathlib import Path
import json
import shutil
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from raymond_bar_return_20261119_02 import runtime

sys.path.insert(0, str(runtime.PRIOR))
import verify as prior

build = runtime.build
WORK = runtime.HERE / "work"
FACT = runtime.FACT
BAR = prior.BAR
SCENE = prior.SCENE
OBSERVATIONS = ((3, 4, 65010, 1), (5, 2, 65011, 2), (8, 1, 65012, 0))


def condition(verb, value):
    name = "scnCheckFact" + verb + "Condition"
    return {"$type": name, "params": {"$type": name + "Params", "factCondition": {
        "$type": "scnVarComparison_FactConditionType", "params": {
            "$type": "scnVarComparison_FactConditionTypeParams",
            "factName": {"$type": "CName", "$storage": "string", "$value": FACT},
            "comparisonType": "Equal", "value": value}}}}


def sockets(path):
    root = prior.model.read(path)["Data"]["RootChunk"]
    handles = {v["HandleId"]: v["Data"] for v in prior.model.walk(root) if "HandleId" in v and "Data" in v}
    def key(v):
        return v.get("HandleId", v.get("HandleRefId"))
    result = {}
    def visit(graph, route):
        names = {}
        links = Counter()
        owners = {}
        children = []
        for handle in graph["nodes"]:
            node = handles[key(handle)]
            for s in node["sockets"]:
                socket = handles[key(s)]
                name = (node["id"], socket["name"]["$value"])
                assert name not in names and key(s) not in owners
                names[name] = socket["type"]
                owners[key(s)] = name
                for c in socket["connections"]:
                    edge = handles[key(c)]
                    assert key(s) in (key(edge["source"]), key(edge["destination"]))
                    links[key(c), key(s)] += 1
            if node.get("phaseGraph") and key(node["phaseGraph"]) in handles:
                children.append((node["id"], handles[key(node["phaseGraph"])]))
        for edge_id, socket_id in links:
            edge = handles[edge_id]
            ends = [key(edge["source"]), key(edge["destination"])]
            assert ends[0] != ends[1] and all(x in owners and links[edge_id, x] == 1 for x in ends)
        result[route] = names
        for node_id, child in children:
            visit(child, f"{route}/{node_id}")
    visit(handles[key(root["graph"])], "root")
    return result


def verify_graphs():
    old = runtime.PRIOR / "work/cook_03/source"
    new = WORK / "cook_01/source"
    original = old / (BAR + ".json")
    cooked = new / (BAR + ".json")
    old_layout, new_layout = sockets(original), sockets(cooked)
    for _, _, node_id, _ in OBSERVATIONS:
        for name, kind in (("CutDestination", "CutDestination"), ("In", "Input"), ("Out", "Output")):
            old_layout["root/90"][node_id, name] = kind
    assert old_layout == new_layout
    expected = prior.normalize_names(prior.model.model(original))
    actual = prior.normalize_names(prior.model.model(cooked))
    for version in (expected, actual):
        # The nested graph is verified separately below, including every edge.
        version["root"]["nodes"][90]["phaseGraph"].pop("nodes")
    watcher = expected["root/90"]
    for old_id, new_id, node_id, value in OBSERVATIONS:
        watcher["edges"].remove((old_id, "Out", new_id, "In"))
        watcher["edges"].extend(((old_id, "Out", node_id, "In"), (node_id, "Out", new_id, "In")))
        watcher["nodes"][node_id] = {"$type": "questFactsDBManagerNodeDefinition", "id": node_id,
            "type": {"$type": "questSetVar_NodeType", "factName": FACT, "setExactValue": 1, "value": value}}
    watcher["edges"].sort()
    old_scene = prior.resolved(old / (SCENE + ".json"))
    new_scene = prior.resolved(new / (SCENE + ".json"))
    scenario, = old_scene["interruptionScenarios"]
    assert scenario["id"]["id"] == 0
    caller = expected["root"]["nodes"][17]
    assert caller["reapplyInterruptionOperationsAfterGameLoad"] == 1
    override, = caller["interruptionOperations"]
    assert override["scenarioId"]["id"] == 0
    for index, (verb, value) in enumerate((("Interrupt", 2), ("Return", 1))):
        field = verb.lower() + "Conditions"
        before, = override["scenarioOperations"][index][field]
        assert before["params"]["triggerArea"]["$value"] == prior.AREA
        assert scenario[field][0]["params"]["distance"] == (6 if index == 0 else 5)
        override["scenarioOperations"][index][field] = [condition(verb, value)]
        scenario[field] = [condition(verb, value)]
    assert expected == actual and old_scene == new_scene
    old_root, new_root = (prior.model.read(p)["Data"]["RootChunk"] for p in (original, cooked))
    for root in (old_root, new_root):
        del root["graph"]
    assert old_root == new_root
    return actual["root/90"]


def verify_saves(watcher):
    original = build.read(runtime.PRIOR / "work/save_fixtures.json")["saves"]
    current = {r["slot"]: r for r in build.read(WORK / "room_sources.json")["saves"]}
    assert len(original) == len(current) == 7
    marker = prior.check_fixtures()
    by_slot = {s["slot"]: s for s in original}
    for slot, file in current.items():
        assert file["sha256"] == by_slot[slot]["sha256"]
    assert current["AutoSave-0"]["mq040_bar"] and not current["AutoSave-2"]["mq040_bar"]

    def cross(wait):
        # Walk the compiled single-output branch up to its next native waiter.
        edges = watcher["edges"]
        first, = [e[2] for e in edges if e[:2] == (wait, "Out")]
        action = watcher["nodes"][first]["type"]["subtype"]
        assert action["source"]["$value"] == "mq040_bar"
        write, = [e[2] for e in edges if e[:2] == (first, "Out")]
        observed = watcher["nodes"][write]["type"]
        assert observed["factName"] == FACT and observed["setExactValue"] == 1
        next_wait, = [e[2] for e in edges if e[:2] == (write, "Out")]
        return action["action"], observed["value"], next_wait

    assert cross(2) == ("Block", 1, 4)
    assert cross(4) == ("UnblockAll", 2, 2)
    assert cross(7) == ("UnblockAll", 0, 1)
    for slot in ("AutoSave-2", "AutoSave-13"):
        save = by_slot[slot]
        assert "1/57875/49/4/90:2" in save["handlers"] and "1/57875/49/4:17" in save["handlers"]
        assert save["private_bar_scene_records"] == 1 and save["journal"].get(prior.FIRST, 1) == 1
        assert marker[slot] == "show" and not current[slot]["mq040_bar"]
    assert "1/57875/49/4/90:4" in by_slot["AutoSave-0"]["handlers"]
    assert by_slot["AutoSave-1"]["journal"][prior.QUEST] == 2 and marker["AutoSave-1"] == "keep"
    return {slot: {"saved_bar_source": row["mq040_bar"], "marker_projection": marker[slot]}
            for slot, row in current.items()}


def main():
    base = runtime.baseline()
    saved = verify_saves(verify_graphs())
    packed = WORK / "pack_01"
    readback = build.read(packed / "readback.json")
    assert readback["baseline_sha256"] == runtime.BASE_SHA
    assert set(readback["changed"]) == {BAR, SCENE} and readback["members"] == 1772
    assert readback["unchanged_members"] == 1770 and readback["providers"] > 0
    for depot in (BAR, SCENE):
        assert build.sha(packed/"source"/depot) == build.sha(WORK/"cook_01/source"/depot)
    archive = packed / "package" / build.ARCHIVE
    assert build.sha(archive) == readback["archive_sha256"]
    compiled = WORK / "compile_01"
    assessment = build.read(compiled / "assessment.json")
    source = WORK / "runtime_01" / Path(runtime.S29).name
    assert assessment["status"] == "PASS" and assessment["changed_sources"] == [runtime.S29]
    assert source.read_bytes() == runtime.overlay() and build.sha(source) == assessment["source_after"][runtime.S29]
    assert build.sha(compiled / "cache/compiled.redscripts") == assessment["compiled_sha256"]
    original = (runtime.PRIOR / "candidate_01/package" / runtime.S29).read_bytes()
    fragment = (runtime.HERE / "adopt_inside.reds.inc").read_text().rstrip() + "\n"
    assert source.read_bytes().replace(fragment.encode().replace(b"\n", b"\r\n" if b"\r\n" in original else b"\n"), b"") == original
    assert fragment.count("qs.SetFactStr(") == 1 and f'qs.SetFactStr("{FACT}", 1)' in fragment
    assert 'IsTokensActivationBlockedBySource(n"mq040_bar")' in fragment

    replacements = {build.ARCHIVE: archive, runtime.S29: source}
    out = runtime.HERE / "candidate_01"
    out.mkdir(exist_ok=False)
    package = out / "package"
    files = []
    for row in base["core_files"]:
        name = row["path"]
        dest = build.safe(package, name)
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(replacements.get(name, runtime.PRIOR / "candidate_01/package" / name), dest)
        new = build.row(package, name)
        assert (new != row) == (name in replacements)
        files.append(new)
    build.verify_rows(package, files)
    manifest = out / "core_manifest.json"
    build.write(manifest, {"status": "STAGED_OFFLINE", "baseline_sha256": runtime.BASE_SHA,
        "predecessor_candidate_sha256": runtime.CORE_SHA, "core_files": files, "changed_paths": sorted(replacements),
        "asset_assessment_sha256": build.sha(packed / "readback.json"),
        "compile_assessment_sha256": build.sha(compiled / "assessment.json")})
    result = {"status": "STAGED_OFFLINE", "core_sha256": build.sha(manifest), "core_files": len(files),
        "archive_members": readback["members"], "unchanged_members": readback["unchanged_members"],
        "registered_scripts": assessment["registered_sources"], "save_observations": saved,
        "live_reentry_on_this_candidate": "pending", "game_writes": 0, "save_writes": 0}
    build.write(out / "verification.json", result)
    print(json.dumps({k: v for k, v in result.items() if k != "save_observations"}))


if __name__ == "__main__":
    main()
