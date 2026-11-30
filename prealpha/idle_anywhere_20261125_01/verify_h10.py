"""Validate the serialized H10 graph, the original idle controller and two real save fixtures."""
import binascii
from copy import deepcopy
import sys
from pathlib import Path

from install import HERE, WORK, GAME, safe, sha, write
sys.path.insert(0, str(HERE.parent / "phone_support_ph1"))
from model import model, read, walk
from computer_anywhere_activation_20261125_01.verify import check_condition, reciprocal

BUILD = WORK / (WORK / "selected_h10.txt").read_text().strip()
REVIEW = BUILD / "review"
ENTRY = r"towercontinued\compat\idle_anywhere\h10_entry.questphase"
AUTHOR = r"base\quest\deceptious_quests\deceptious_quest_05.questphase"
CLAIM, SLOT, READY, RESET = "PTFR_IdleAnywhere_H10Claim", "deceptious_quest_05", "can_do_idle", "idle_anywhere_reset"
H10 = "#mq000_tr_vs_apartment"
IDLE = "$/03_night_city/ne3/#AnywhereIdle/#AnywhereIdle_tr"
WHEEL = "$/03_night_city/ne3/#AnywhereLogic/#AnywhereLogic_tr"
NATIVE = "#deceptious_qc_05"


def structure():
    src = REVIEW / "h10_entry.questphase.json"
    wrapper = model(src)["root"]
    donor = model(REVIEW / "computer_entry.phase.json")["root"]
    assert wrapper["edges"] == donor["edges"] and wrapper["nodes"].keys() == donor["nodes"].keys()
    ns = wrapper["nodes"]
    assert ns[9]["phaseResource"]["DepotPath"]["$value"] == AUTHOR
    assert {e["factName"] for e in walk(read(src)) if e.get("$type") == "questSetVar_NodeType"} == {CLAIM}
    assert not any(e.get("phasePrefabs") or e.get("phaseInstancePrefabs") for e in walk(read(src)))
    core = model(REVIEW / "core.phase.json")
    h10, slots = core["root/13/103"], core["root/13/103/999"]
    assert (2, "Out", 999, "In1") in h10["edges"]
    assert {(0, "Out", 44, "In"), (44, "Out", 39, "In"), (39, "Out", 37, "In1"),
            (37, "Out1", 101, "In"), (101, "True", 5, "In1"), (101, "False", 280, "In"),
            (280, "Out", 5, "In1")} <= set(slots["edges"])
    assert ns[1]["condition"] == donor["nodes"][1]["condition"]
    assert ns[5]["condition"] == ns[13]["condition"] == slots["nodes"][39]["condition"]
    assert ns[7]["condition"] == ns[15]["condition"] == slots["nodes"][101]["condition"] == slots["nodes"][280]["condition"]
    assert ns[10]["condition"] == h10["nodes"][4]["condition"]
    for c in (ns[1]["condition"], h10["nodes"][2]["condition"], slots["nodes"][44]["condition"]):
        assert c in list(walk(ns[6]["condition"]))
    assert len([e for e in walk(read(src)) if e.get("factName") == RESET]) == 7
    assert not any(x in str(read(src)["Data"]) for x in ("can_do_comp", "deceptious_quest_23", "PTFR_ComputerAnywhere", "#AnywhereComp"))
    author = model(REVIEW / "idle.phase.json")
    original = read(REVIEW / "idle.phase.json")
    assert not any(e.get("phasePrefabs") or e.get("phaseInstancePrefabs") for e in walk(original))
    assert slots["nodes"][5]["phaseResource"] == ns[9]["phaseResource"] and not slots["nodes"][5]["phaseInstancePrefabs"]
    body = author["root"]
    n = body["nodes"]
    assert {(0, "Out", 107, "In"), (107, "True", 106, "In"), (106, "Out", 100, "In"),
            (100, "Out", 111, "In"), (100, "Out", 113, "In"), (113, "Out", 44, "In"),
            (44, "Out", 105, "In"), (105, "Out", 101, "In")} <= set(body["edges"])
    assert (n[107]["condition"]["type"]["factName"], n[107]["condition"]["type"]["comparisonType"],
            n[107]["condition"]["type"]["value"]) == (SLOT, "Equal", 0)
    assert [(n[i]["type"]["factName"], n[i]["type"]["value"], n[i]["type"]["setExactValue"])
            for i in (106, 44, 105)] == [(SLOT, -1, 1), (RESET, 0, 1), (SLOT, 0, 1)]
    assert n[113]["condition"]["operation"] == "OR"
    assert {(c["type"]["factName"], c["type"]["value"], c["type"]["comparisonType"]) for c in n[113]["condition"]["conditions"]} == {
        (SLOT, 0, "Greater"), (RESET, 0, "Greater"), ("q115_point_of_no_return", 0, "Greater")}
    assert n[101]["type"] == "Terminating" and n[101]["socketName"]["$value"] == "Out1"
    assert (111, "True", 117, "In") in body["edges"] and (111, "False", 114, "In") in body["edges"]
    assert n[111]["condition"]["triggerAreaRef"]["$value"] == "#AnywhereLogic_tr"
    assert n[111]["condition"]["type"] == "IsInside"
    for section, scene_name in (("root/117", "idle_anywhere_2"), ("root/114", "idle_anywhere")):
        graph = author[section]
        scenes = [v["sceneFile"]["DepotPath"]["$value"] for v in graph["nodes"].values() if v["$type"] == "questSceneNodeDefinition"]
        assert scenes == [rf"base\quest\deceptious_quests\{scene_name}.scene"]
        s = read(WORK / ("assets/" + scene_name + ".scene.json"))["Data"]["RootChunk"]
        assert not s["actors"] and len(s["playerActors"]) == 1
        if scene_name.endswith("_2"):
            assert {e["value"] for e in walk(s) if e.get("$type") == "questVarComparison_ConditionType" and e.get("factName") == "deceptious_idle"} == {0, 1, 2, 3}
            assert {e["value"] for e in walk(s) if e.get("$type") == "questSetVar_NodeType" and e.get("factName") == READY} == {-1, 1}
    # The two placement records and trigger volumes match, including the cooked outline.
    wheel_dir = HERE.parent / "computer_anywhere_activation_20261125_01/work/build_02/world_and_scenes"
    placements = []
    for path, marker in ((WORK / "assets/idleanywhere.streamingsector.json", IDLE),
                         (wheel_dir / "anywhere_sector.streamingsector.json", WHEEL)):
        sec = read(path)["Data"]["RootChunk"]
        assert sec["category"] == "AlwaysLoaded"
        row, = [v for v in sec["nodeData"]["Data"] if v["QuestPrefabRefHash"]["$value"] == marker]
        node = sec["nodes"][row["NodeIndex"]]["Data"]
        assert node["$type"] == "worldTriggerAreaNode" and any(x["Data"]["isEnabled"] for x in node["notifiers"])
        placements.append([row[k] for k in ("Position", "Orientation", "Scale")] + [node["outline"]["Data"]])
    assert placements[0] == placements[1]
    wheel = safe(GAME, "r6/scripts/AnywhereLogic/AnywhereLogic.reds").read_text(encoding="utf-8-sig")
    assert 'GetFactStr("deceptious_quest_05") < 0' in wheel and 'GetFactStr("can_do_idle") > 0' in wheel
    assert 'SetFactStr("deceptious_idle", this.idleIndex)' in wheel
    return wrapper, body, {"entry_edges": reciprocal(read(src)), "author_edges": reciprocal(original),
                           "author_graphs": len(author), "radial_actions": 4}


class Fixture:
    def __init__(self, wrapper, body, save):
        self.nodes, self.author = wrapper["nodes"], body["nodes"]
        self.next = {(a, pin): b for a, pin, b, _ in wrapper["edges"]}
        assert len(self.next) == len(wrapper["edges"])
        self.env = dict(facts=dict(save["facts"]), journal=save["journal"], inside={H10, IDLE, WHEEL}, incoming=False)
        self.node, self.started, self.running = 0, 0, False

    def set_from(self, node):
        fact = node["type"]
        assert fact["setExactValue"] == 1
        self.env["facts"][fact["factName"]] = fact["value"]

    def advance(self, elapsed=False):
        for _ in range(48):
            node = self.nodes[self.node]
            kind, pin = node["$type"], "Out"
            if kind == "questOutputNodeDefinition":
                return
            if kind == "questConditionNodeDefinition":
                pin = str(check_condition(node["condition"], self.env))
            elif kind == "questPauseConditionNodeDefinition":
                if node["condition"]["$type"] == "questTimeCondition":
                    if not elapsed:
                        return
                    assert node["condition"]["type"]["seconds"] == 1
                    elapsed = False
                elif not check_condition(node["condition"], self.env):
                    return
            elif kind == "questFactsDBManagerNodeDefinition":
                self.set_from(node)
            elif kind == "questPhaseNodeDefinition":
                if not self.running:
                    assert check_condition(self.author[107]["condition"], self.env)
                    self.set_from(self.author[106])
                    self.running = True
                    self.started += 1
                return
            else:
                assert kind == "questInputNodeDefinition"
            self.node = self.next[self.node, pin]
        raise AssertionError("Same-tick loop")

    def child_exit(self):
        assert self.running and any(self.env["facts"].get(c["type"]["factName"], 0) > c["type"]["value"]
                                    for c in self.author[113]["condition"]["conditions"])
        self.set_from(self.author[44])
        self.set_from(self.author[105])
        self.running = False
        self.node = self.next[self.node, "Out1"]
        self.advance()


def cases(wrapper, body):
    positive, ending = read(WORK / "saved.json")
    parent = "0/2/82/3/17/154/2/13/103/999"
    assert positive["journal"] == [3] and ending["journal"] == [2]
    assert positive["facts"][SLOT] == 0 and parent + "/5" in positive["cached_contexts"]
    assert all(not r["context"].startswith(parent + "/5") and (r["context"], r["node"]) not in
               {(parent, 5), (parent, 101), (parent, 280), (parent.rsplit("/", 1)[0], 2),
                (parent.rsplit("/", 1)[0], 4)} for r in positive["registrations"])
    passed = []
    f = Fixture(wrapper, body, positive)
    f.env["facts"].update(deceptious_quest_23=-1, can_do_comp=1, PTFR_ComputerAnywhere_H10Claim=1)
    before = deepcopy(f.env["facts"])
    f.advance()
    assert f.node == 5 and f.started == 0
    f = deepcopy(f)
    f.advance(True)
    assert f.running and f.started == 1 and f.env["facts"] == before | {CLAIM: 1, SLOT: -1}
    passed.append("eligible post-Tower H10, running computer retained, reload at original delay, native idle registration")
    f.env["inside"].remove(H10)
    f.advance()
    f.env["inside"].add(H10)
    f.advance(True)
    duplicate = Fixture(wrapper, body, positive)
    duplicate.env = deepcopy(f.env)
    duplicate.advance(True)
    assert f.started == 1 and duplicate.started == 0 and duplicate.node == 99
    passed.append("H10 re-entry and a duplicate wrapper leave a running idle controller alone")
    for reset_fact in (SLOT, RESET):
        test = deepcopy(f)
        test.env["facts"].update({reset_fact: 1, READY: -1})
        test.child_exit()
        assert test.node == 10 and not test.running and test.env["facts"][SLOT] == test.env["facts"][RESET] == 0
        test.env["inside"].remove(H10)
        test.advance()
        test.env["inside"].add(H10)
        test.advance(True)
        assert test.running and test.started == 2
        passed.append("author termination and new H10 entry after " + reset_fact)
    for change in (H10, IDLE, WHEEL, NATIVE, "incoming", SLOT, READY, RESET, CLAIM, "entitlement", "journal", "ending"):
        for timing in (False, True):
            test = Fixture(wrapper, body, ending if change == "ending" else positive)
            if timing:
                test.advance()
            if change in (H10, IDLE, WHEEL):
                test.env["inside"].remove(change)
            elif change == NATIVE:
                test.env["inside"].add(NATIVE)
            elif change == "incoming":
                test.env["incoming"] = True
            elif change == "entitlement":
                test.env["facts"]["PTFRH1_h10_Entitled"] = 0
            elif change == "journal":
                test.env["journal"] = [2]
            elif change != "ending":
                test.env["facts"][change] = -1 if change in (SLOT, READY) else 1
            test.advance(True)
            assert test.started == 0
            passed.append(("during delay " if timing else "on arrival ") + change)
    for name in (RESET, SLOT, NATIVE):
        test = deepcopy(f)
        test.env["facts"][RESET] = 1
        test.child_exit()
        test.env["inside"].remove(H10)
        test.advance()
        test.env["inside"].add(H10)
        test.advance()
        if name == NATIVE:
            test.env["inside"].add(name)
        else:
            test.env["facts"][name] = 1
        test.advance(True)
        assert test.started == 1 and not test.running
        passed.append("pending native state during re-entry " + name)
    return passed


def main():
    graph, author, structural = structure()
    results = cases(graph, author)
    inventory = read(WORK / "h10_providers.json")
    assert inventory["bridge_id"] == binascii.crc_hqx((ENTRY + ":1").encode(), 65535)
    payload = BUILD / "payload"
    rows = [dict(path=p.relative_to(payload).as_posix(), bytes=p.stat().st_size, sha256=sha(p))
            for p in sorted(payload.rglob("*")) if p.is_file()]
    assert len(rows) == 2
    write(HERE / "h10_verification.json", dict(status="PASS", build=BUILD.name, files=rows, structural=structural,
          cases=results, providers=inventory, download_receipt=sha(HERE / "installed.json"),
          saved_evidence=sha(WORK / "saved.json"), gameplay="pending"))
    print(f"Verified the installed controller, its two scenes, all four action selectors and {len(results)} H10 cases.")


if __name__ == "__main__":
    main()
