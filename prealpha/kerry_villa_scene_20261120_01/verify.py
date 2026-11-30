"""Qualify the exact post-pack scene, original entry owner and before-gate save."""

import copy
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
TRIAL = HERE.parent / "kerry_driveway_20261120_01"
ASSETS = TRIAL / "work/providers"
PACK = HERE / "work/repair_01"


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest().upper()


def walk(item):
    if isinstance(item, dict):
        yield item
        for value in item.values():
            yield from walk(value)
    elif isinstance(item, list):
        for value in item:
            yield from walk(value)


def collect_nodes(root):
    return {h["Data"]["nodeId"]["id"]: h["Data"] for h in root["sceneGraph"]["Data"]["graph"]}


def main():
    source = next(ASSETS.rglob("kerry_services.scene"))
    official = next(ASSETS.rglob("dlc6_apart_kerry_villa_interactions.scene"))
    original_owner = next(ASSETS.rglob("kerry_visitor_owner.questphase"))
    assert sha(source) == "262F502611BB5AD67A0691CD88784D86AFD3CA94D800E6C9B179D41458E91775"
    assert sha(official) == "D9A3265911E41C6FA992766853297F57A24D94AA282FC6D375FFD12AB81D82E7"
    assert sha(original_owner) == sha(PACK / "packed.questphase") == "44FB1941A911AA211AE8D237E93EE09B70158AAD9A30CB8E36FBF962F02156E4"
    assert read(Path(str(original_owner) + ".json"))["Data"] == read(PACK / "decoded/packed.questphase.json")["Data"]

    old = read(Path(str(source) + ".json"))["Data"]
    actual = read(PACK / "decoded/packed.scene.json")["Data"]
    expected = copy.deepcopy(old)
    root = expected["RootChunk"]
    native = read(Path(str(official) + ".json"))["Data"]["RootChunk"]
    nodes = collect_nodes(root)
    native_nodes = collect_nodes(native)
    assert len(nodes) == 44 and len(native_nodes) == 121
    graph = root["sceneGraph"]["Data"]
    starts = [v["id"] for v in graph["startNodes"]]
    removed_starts = [v for v in starts if v not in nodes]
    assert removed_starts == [1476, 490, 493, 495, 1384]
    assert all(native_nodes[v]["$type"] == "scnStartNode" for v in starts)
    assert [v["nodeId"]["id"] for v in root["entryPoints"]] == [1]
    assert [v["nodeId"]["id"] for v in root["exitPoints"]] == [2]
    graph["startNodes"] = [v for v in graph["startNodes"] if v["id"] in nodes]

    removed = {}
    for table, key, field, count in (
        (root, "notablePoints", "nodeId", 4),
        (root["debugSymbols"], "sceneNodesDebugSymbols", "nodeId", 77),
        (root["debugSymbols"], "sceneEventsDebugSymbols", "originNodeId", 20),
        (root["debugSymbols"], "workspotsDebugSymbols", "wsNodeId", 4),
    ):
        rows = table[key]
        removed[key] = [r[field]["id"] for r in rows if r[field]["id"] not in nodes]
        assert len(removed[key]) == count and all(v in native_nodes for v in removed[key])
        table[key] = [r for r in rows if r[field]["id"] in nodes]
    assert expected == actual, "Unexpected change outside the five reference lists"
    assert all(v["id"] in nodes for v in walk(actual) if v.get("$type") == "scnNodeId")

    root = actual["RootChunk"]
    edges = {i: [d["nodeId"]["id"] for s in n["outputSockets"] for d in s["destinations"]]
             for i, n in nodes.items()}
    visited, queue = set(), [1]
    while queue:
        node = queue.pop()
        if node not in visited:
            visited.add(node)
            queue.extend(edges[node])
    assert visited == set(nodes)
    assert edges[1] == [215, 1112] and edges[1112] == [2] and nodes[2]["$type"] == "scnEndNode"
    assert edges[215] == [4, 47, 1616, 1735] and edges[1735] == [1739]
    prompts = {p["nodeId"]["id"]: p["name"]["$value"] for p in root["notablePoints"] if p["nodeId"]["id"] in (4, 47, 1616, 1739)}
    assert set(prompts) == {4, 47, 1616, 1739}
    for i in prompts:
        assert nodes[i]["$type"] == "scnChoiceNode" and nodes[i]["options"] == native_nodes[i]["options"]
    event_ids = {i: {v["id"] for v in walk(n) if v.get("$type") == "scnSceneEventId"} for i, n in nodes.items()}
    for symbol in root["debugSymbols"]["sceneEventsDebugSymbols"]:
        assert all(e["id"] in event_ids[symbol["originNodeId"]["id"]] for e in symbol["sceneEventIds"])
    assert [a["actorId"]["id"] for a in root["actors"] + root["playerActors"]] == [0, 1, 2]
    assert {a["actorName"] for a in root["actors"]} == {"v_male_tpp", "v_female_tpp"}
    assert all(v["id"] in (0, 1, 2, 0xffffffff) for v in walk(root) if v.get("$type") == "scnActorId")
    assert [p["propId"]["id"] for p in root["props"]] == [0, 1, 2, 3]
    assert root["resouresReferences"] == native["resouresReferences"]
    assert len(root["workspotInstances"]) == 9 and len(root["workspots"]) == 6
    save = read(TRIAL / "save_readback.json")
    assert save["facts"]["PTFRH1_kerry_ScopeIssued"] == save["facts"]["sq028_kerry_friend"] == 1
    assert save["facts"]["PTFRH1_kerry_ServiceActive"] is None
    assert any(r["route"] == "1/64078/3" and r["node"] == 3 for r in save["registrations"])
    archive = read(PACK / "pack.json")
    assert sha(PACK / "packed.scene") == archive["after_scene"] and sha(PACK / archive["relative"]) == archive["candidate"]
    assert archive["before_scene"] == sha(source) and archive["restored_owner"] == sha(original_owner)
    assert (archive["members"], archive["preserved_vs_release"], archive["preserved_vs_hold"]) == (1776, 1775, 1774)
    result = {"status": "OFFLINE_VERIFIED", "archive": archive, "removed_start_ids": removed_starts,
              "removed_notable_ids": removed["notablePoints"], "removed_debug_records": {k: len(v) for k, v in removed.items() if k != "notablePoints"},
              "retained_nodes": len(visited), "prompts": prompts, "saved_entry_wait": "1/64078/3 node 3",
              "fixture_save_sha256": save["save_sha256"], "gameplay_verification": "pending"}
    with (HERE / "verification.json").open("x", encoding="utf-8") as stream:
        json.dump(result, stream, indent=2)
        stream.write("\n")
    print("Verified all five index edits, the playable scene graph, the restored owner and AutoSave-1")


if __name__ == "__main__":
    main()
