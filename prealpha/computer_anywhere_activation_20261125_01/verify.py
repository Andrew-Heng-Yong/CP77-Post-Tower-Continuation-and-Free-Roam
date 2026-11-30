"""Read back the packed entry and drive its actual edges with bounded save fixtures."""
import binascii
from collections import Counter
from copy import deepcopy
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
WORK = HERE / "work"
sys.path.insert(0, str(HERE.parent / "phone_support_ph1"))
from model import model, read, sha, walk

BUILD = WORK / (WORK / "selected_build.txt").read_text().strip()
REVIEW = BUILD / "review"
ENTRY = r"towercontinued\compat\computer_anywhere\h10_entry.questphase"
BODY = r"towercontinued\compat\computer_anywhere\tablet.questphase"
H10 = "#mq000_tr_vs_apartment"
COMP = "$/03_night_city/#AnywhereComp_tr"
RADIAL = "$/03_night_city/ne3/#AnywhereLogic/#AnywhereLogic_tr"
LEGACY = "#deceptious_qc_23"
CLAIM = "PTFR_ComputerAnywhere_H10Claim"
SLOT = "deceptious_quest_23"
READY = "can_do_comp"


def reciprocal(doc):
    handles = {e["HandleId"]: e["Data"] for e in walk(doc) if "HandleId" in e and "Data" in e}

    def key(h):
        return h["HandleId"] if "HandleId" in h else h["HandleRefId"]

    count = 0
    for graph in (e for e in walk(doc) if e.get("$type") == "questGraphDefinition"):
        sockets = {key(s): handles[key(s)] for n in graph["nodes"] for s in handles[key(n)]["sockets"]}
        uses = Counter()
        for sid, socket in sockets.items():
            for handle in socket["connections"]:
                cid = key(handle)
                edge = handles[cid]
                a, b = key(edge["source"]), key(edge["destination"])
                assert a in sockets and b in sockets and a != b
                assert sid == (a if socket["type"] == "Output" else b)
                uses[cid] += 1
        assert all(n == 2 for n in uses.values())
        count += len(uses)
    return count


def check_assets():
    origin = read(REVIEW / "computer.phase.json")["Data"]
    packed = read(REVIEW / "tablet.questphase.json")["Data"]
    assert [r["prefabNodeRef"]["$value"] for r in origin["RootChunk"]["phasePrefabs"]] == ["#loc_arasaka_tower"]
    origin["RootChunk"]["phasePrefabs"] = []
    assert origin == packed  # complete document, including every nested handle and edge
    assert not any(e.get("phaseInstancePrefabs") or e.get("$value") == "#loc_arasaka_tower" for e in walk(packed))
    body = model(REVIEW / "tablet.questphase.json")
    n = body["root"]["nodes"]
    assert (n[0]["socketName"]["$value"], n[101]["socketName"]["$value"], n[101]["type"]) == ("In1", "Out1", "Terminating")
    assert (n[117]["condition"]["type"]["factName"], n[117]["condition"]["type"]["value"]) == (SLOT, 0)
    assert n[116]["type"]["factName"] == n[112]["type"]["factName"] == SLOT
    assert (n[116]["type"]["value"], n[112]["type"]["value"]) == (-1, 0)
    assert n[119]["condition"]["operation"] == "OR"
    assert {(c["type"]["factName"], c["type"]["comparisonType"], c["type"]["value"])
            for c in n[119]["condition"]["conditions"]} == {(SLOT, "Greater", 0), ("q115_point_of_no_return", "Greater", 0)}
    assert (117, "True", 116, "In") in body["root"]["edges"]
    assert (119, "Out", 112, "In") in body["root"]["edges"] and (112, "Out", 101, "In") in body["root"]["edges"]
    assert {v["sceneFile"]["DepotPath"]["$value"] for graph in body.values() for v in graph["nodes"].values()
            if v["$type"] == "questSceneNodeDefinition"} == {
        r"base\quest\deceptious_quests\computer_anywhere.scene", r"base\quest\deceptious_quests\computer_anywhere_2.scene"}
    for marker, file in ((COMP, "comp"), (RADIAL, "anywhere_sector")):
        sector = read(BUILD / "world_and_scenes" / (file + ".streamingsector.json"))["Data"]["RootChunk"]
        rows = [e for e in sector["nodeData"]["Data"] if e["QuestPrefabRefHash"]["$value"] == marker]
        assert len(rows) == 1 and sector["category"] == "AlwaysLoaded"
        node = sector["nodes"][rows[0]["NodeIndex"]]["Data"]
        assert node["$type"] == "worldTriggerAreaNode" and node["notifiers"][0]["Data"]["isEnabled"] == 1
    for stem in ("computer_anywhere", "computer_anywhere_2"):
        scene = read(BUILD / "world_and_scenes" / (stem + ".scene.json"))["Data"]["RootChunk"]
        assert not scene["actors"] and len(scene["playerActors"]) == 1
        assert not any("arasaka_tower" in str(e.get("$value", "")).lower() for e in walk(scene))
        if stem.endswith("_2"):
            assert any(e.get("factName") == READY and e.get("value") == 1 and e["$type"] == "questSetVar_NodeType" for e in walk(scene))
            assert any(e.get("factName") == "deceptious_idle" and e.get("value") == 4 and e["$type"] == "questVarComparison_ConditionType" for e in walk(scene))
    exported = read(REVIEW / "h10_entry.questphase.json")["Data"]
    assert not exported["RootChunk"]["phasePrefabs"]
    entry = model(REVIEW / "h10_entry.questphase.json")["root"]
    assert entry["nodes"][9]["phaseResource"]["DepotPath"]["$value"] == BODY
    assert not entry["nodes"][9]["phaseInstancePrefabs"]
    core = model(REVIEW / "core.phase.json")
    slots = core["root/13/103/999"]["nodes"]
    assert entry["nodes"][5]["condition"] == entry["nodes"][13]["condition"] == slots[39]["condition"]
    assert entry["nodes"][7]["condition"] == entry["nodes"][15]["condition"] == slots[83]["condition"]
    assert entry["nodes"][10]["condition"] == core["root/13/103"]["nodes"][4]["condition"]
    for native in (slots[44]["condition"], core["root/13/103"]["nodes"][2]["condition"]):
        assert native in list(walk(entry["nodes"][6]["condition"]))
    assert [e["factName"] for e in walk(exported) if e.get("$type") == "questSetVar_NodeType"] == [CLAIM]
    return entry, {"wrapper_connections": reciprocal(exported), "tablet_connections": reciprocal(packed),
                   "tablet_graphs": len(body), "retained_scene_paths": 2}


def check_condition(c, env):
    t = c["$type"]
    if t == "questLogicalCondition":
        assert c["operation"] in {"AND", "OR"}
        return (all if c["operation"] == "AND" else any)(check_condition(v, env) for v in c["conditions"])
    if t == "questFactsDBCondition":
        op = c["type"]
        value = env["facts"].get(op["factName"], 0)
        assert op["comparisonType"] in {"Equal", "NotEqual"}
        return (value == op["value"]) == (op["comparisonType"] == "Equal")
    if t == "questTriggerCondition":
        assert c["isPlayerActivator"] and c["type"] in {"IsInside", "IsOutside"}
        return (c["triggerAreaRef"]["$value"] in env["inside"]) == (c["type"] == "IsInside")
    if t == "questUICondition":
        assert c["type"]["callPhase"] == "IncomingCall" and c["type"]["inverted"] == 1
        return not env["incoming"]
    if t == "questJournalCondition":
        test = c["type"]
        assert test["path"]["realPath"] == "ep1/quests/main_quest/q307_before_tomorrow" and test["state"] == "Succeeded"
        return env["journal"] == [3]
    raise AssertionError(t)


class Fixture:
    def __init__(self, graph, save):
        self.nodes = graph["nodes"]
        self.next = {(a, pin): b for a, pin, b, _ in graph["edges"]}
        assert len(self.next) == len(graph["edges"])
        self.env = dict(facts=dict(save["facts"]), journal=save["journal"], inside={COMP, RADIAL, H10}, incoming=False)
        self.node, self.starts, self.child = 0, 0, False

    def advance(self, *, elapsed=False):
        for _ in range(50):
            n = self.nodes[self.node]
            kind = n["$type"]
            pin = "Out"
            if kind == "questOutputNodeDefinition":
                return
            if kind == "questConditionNodeDefinition":
                pin = str(check_condition(n["condition"], self.env))
            elif kind == "questPauseConditionNodeDefinition":
                if n["condition"]["$type"] == "questTimeCondition":
                    if not elapsed:
                        return
                    assert n["condition"]["type"]["seconds"] == 1
                    elapsed = False
                elif not check_condition(n["condition"], self.env):
                    return
            elif kind == "questFactsDBManagerNodeDefinition":
                self.env["facts"][n["type"]["factName"]] = n["type"]["value"]
            elif kind == "questPhaseNodeDefinition":
                if not self.child:
                    assert self.env["facts"].get(SLOT, 0) == 0
                    self.child = True
                    self.starts += 1
                    self.env["facts"][SLOT] = -1  # validated authored node 116
                return
            else:
                assert kind == "questInputNodeDefinition"
            self.node = self.next[self.node, pin]
        raise AssertionError("Unbounded same-tick loop")

    def normal_child_exit(self):
        assert self.child and (self.env["facts"][SLOT] > 0 or self.env["facts"].get("q115_point_of_no_return", 0) > 0)
        self.env["facts"][SLOT] = 0  # validated authored node 112
        self.child = False
        self.node = self.next[self.node, "Out1"]
        self.advance()


def fixtures(graph):
    positive, ending = read(WORK / "saved.json")
    parent = "0/2/82/3/17/154/2/13/103/999"
    assert positive["facts"][SLOT] == 0 and READY not in positive["facts"]
    assert parent + "/23" in positive["cached_contexts"]
    assert all(not r["context"].startswith(parent + "/23") and (r["context"], r["node"]) not in
               {(parent, 23), (parent, 83), (parent, 293), (parent.rsplit("/", 1)[0], 2), (parent.rsplit("/", 1)[0], 4)}
               for r in positive["registrations"])
    cases = []
    f = Fixture(graph, positive)
    f.advance()
    assert f.starts == 0 and f.node == 5
    f = deepcopy(f)  # restore the same saved wait
    f.advance(elapsed=True)
    assert f.starts == 1 and f.env["facts"][SLOT] == -1 and READY not in f.env["facts"]
    cases.append("reported H10 save, authored delay, reload and native activation")
    f.env["inside"].discard(H10)
    f.advance()
    assert f.child and f.starts == 1
    f.env["inside"].add(H10)
    f.advance()
    assert f.starts == 1
    duplicate = Fixture(graph, positive)
    duplicate.env = deepcopy(f.env)
    duplicate.advance(elapsed=True)
    assert duplicate.node == 99 and duplicate.starts == 0
    cases.append("leaving H10, re-entering and duplicate bootstrap during a running session")
    f.env["facts"][SLOT] = 1
    f.env["facts"][READY] = -1
    f.normal_child_exit()
    assert f.node == 10 and f.starts == 1
    f.env["inside"].remove(H10)
    f.advance()
    assert f.node == 11
    f.env["inside"].add(H10)
    f.advance(elapsed=True)
    assert f.child and f.starts == 2
    cases.append("author reset, confirmed child exit, next separate H10 visit")
    for name, value in ((SLOT, -1), (SLOT, 1), (READY, 1), (READY, -1), (CLAIM, 1)):
        f = Fixture(graph, positive)
        f.env["facts"][name] = value
        f.advance(elapsed=True)
        assert f.starts == 0 and f.node == 99
        cases.append(f"existing {name}={value}")
    for name in (H10, COMP, RADIAL, LEGACY, "incoming", "entitlement", "journal", "in-ending"):
        f = Fixture(graph, ending if name == "in-ending" else positive)
        if name in (H10, COMP, RADIAL):
            f.env["inside"].remove(name)
        elif name == LEGACY:
            f.env["inside"].add(LEGACY)
        elif name == "incoming":
            f.env["incoming"] = True
        elif name == "entitlement":
            f.env["facts"]["PTFRH1_h10_Entitled"] = 0
        elif name == "journal":
            f.env["journal"] = [2]
        f.advance(elapsed=True)
        assert not f.child and CLAIM not in f.env["facts"]
        cases.append("blocked " + name)
    for name in (H10, COMP, RADIAL, LEGACY, "incoming", SLOT, READY):
        f = Fixture(graph, positive)
        f.advance()
        if name in (H10, COMP, RADIAL):
            f.env["inside"].remove(name)
        elif name == LEGACY:
            f.env["inside"].add(name)
        elif name == "incoming":
            f.env["incoming"] = True
        else:
            f.env["facts"][name] = -1
        f.advance(elapsed=True)
        assert f.starts == 0 and CLAIM not in f.env["facts"]
        cases.append("changed during delay " + name)
    return cases


def main():
    graph, structural = check_assets()
    providers = read(WORK / "providers.json")
    assert providers["bridge_id"] == binascii.crc_hqx((ENTRY + ":1").encode(), 0xFFFF)
    cases = fixtures(graph)
    files = [dict(path=f.relative_to(BUILD / "payload").as_posix(), bytes=f.stat().st_size, sha256=sha(f))
             for f in sorted((BUILD / "payload").rglob("*")) if f.is_file()]
    assert len(files) == 2
    proof = dict(status="PASS", build=BUILD.name, package=files, archive_checks=providers, structural=structural,
                 fixture_cases=cases, saved_evidence_sha256=sha(WORK / "saved.json"), gameplay="pending")
    with (HERE / "verification.json").open("x", encoding="utf-8") as out:
        json.dump(proof, out, indent=2)
        out.write("\n")
    print(f"Verified both packed resources and {len(cases)} activation and lifecycle cases.")


if __name__ == "__main__":
    main()
