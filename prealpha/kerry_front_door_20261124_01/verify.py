"""Bind the installed world and saved controller to the compiled housing change."""
from collections import defaultdict
import json
import math
from pathlib import Path
import re

from stage import (ARCHIVE, BASE, BASE_SHA, CLI, COMPILE, HERE, PACKAGE, PREVIOUS, PREV_PACKAGE,
                   QA, ROOT, SCRIPT, WORK, read, render, require, row, safe, sha, write)

FRONT = 13571971157488049661
SIDE = 15228894341525552419
SHORT = "#sq011_dvc_kerry_villa_door"
MASK = (1 << 64) - 1
PROVIDERS = WORK / "providers/providers.json"


def walk(value):
    if isinstance(value, dict):
        yield value
        for child in value.values():
            yield from walk(child)
    elif isinstance(value, list):
        for child in value:
            yield from walk(child)


def fnv(value):
    result = 14695981039346656037
    for octet in value.encode():
        result = (result ^ octet) * 1099511628211 & MASK
    return result


def controller_key(entity):
    multiplier = 0xC6A4A7935BD1E995
    component = fnv("controller") * multiplier & MASK
    component = (component ^ (component >> 47)) * multiplier & MASK
    return ((component ^ entity) * multiplier & MASK) or entity


def root(path):
    return read(path)["Data"]["RootChunk"]


def placement(record, entity):
    provider = Path(record["provider"]).stem
    history = HERE.parent / "kerry_villa_stability_20261120_01/work"
    source = history / ("pack_01/readback" if provider == "zzzz_PTFR_Combined" else "world_02/" + provider)
    raw = source / record["depot"]
    require(sha(raw) == record["sha256"], "Sector export differs from a current provider")
    sector = root(Path(str(raw) + ".json"))
    ref, = [r["$value"] for r in sector["nodeRefs"] if fnv(r["$value"].replace("#", "")) == entity]
    data, = [n for n in sector["nodeData"]["Data"] if n["globalNodeId"]["hash"] == str(entity)]
    node = sector["nodes"][int(data["nodeIdx"])]["Data"]
    ps, = [v for v in walk(node) if v.get("$type") == "DoorControllerPS"]
    return dict(node=ref, entity=entity, controller=controller_key(entity), position=data["transform"]["position"],
                template=node["entityTemplate"]["DepotPath"]["$value"], default=ps["doorProperties"]["initialDoorState"],
                auto_close=ps["doorProperties"]["automaticallyClosesItself"], mode=ps["doorProperties"]["doorType"],
                opened=ps["isOpened"])


def actions(graph):
    found = {}
    for node in walk(graph):
        if node.get("$type") != "questInteractiveObjectManagerNodeDefinition":
            continue
        rows = [p["deviceAction"]["$value"] for p in walk(node) if p.get("$type") == "questDeviceManager_NodeTypeParams"
                and p["objectRef"]["$value"] == SHORT and p["deviceControllerClass"]["$value"] == "DoorControllerPS"]
        if rows:
            found[node["id"]] = rows
    return found


def evidence():
    providers = read(PROVIDERS)
    groups = defaultdict(list)
    for entry in providers["members"]:
        groups[entry["alias"]].append(entry)
    require({k: len(v) for k, v in groups.items()} ==
            dict(entrance=3, side=3, template=1, quest=1, fixup=1, visitor=1, apartment=1), "Changed providers")
    places = {}
    for key, entity in (("entrance", FRONT), ("side", SIDE)):
        records = [placement(r, entity) for r in groups[key]]
        require(records[0] == records[1] == records[2], "Door varies between current sector providers")
        places[key] = records[0]
    front = places["entrance"]
    require(front["node"].endswith("/" + SHORT) and front["template"] == groups["template"][0]["depot"]
            and (front["default"], front["opened"], front["auto_close"], front["mode"]) == ("LOCKED", 0, 0, "INTERACTIVE")
            and places["side"]["node"].endswith("/#sq011_dvc_kerry_side_gate"), "Wrong native doors")
    template = WORK / "providers/basegame_3_nightcity.ent"
    require(sha(template) == groups["template"][0]["sha256"] and root(Path(str(template) + ".json"))["entity"]["Data"]["$type"] == "Door",
            "Villa template has a different entity class")
    exports = HERE.parent / "quest_resume_registry_20261112_01/evidence_02"
    native = {groups[name][0]["depot"]: name for name in ("quest", "fixup")}
    graphs = {}
    with (exports / "resources.jsonl").open(encoding="utf-8-sig") as stream:
        for line in stream:
            entry = json.loads(line)
            alias = native.get(entry["depot"])
            if alias and entry["sha256"] == groups[alias][0]["sha256"]:
                path = Path(entry["json"])
                require(sha(path) == entry["json_sha256"], "Changed decoded quest")
                graphs[alias] = actions(root(path))
    require(graphs["quest"] == {2412: ["ForceClose", "ForceLock"], 2415: ["ForceUnlock", "ForceOpen"], 4464: ["ForceUnlock"]}
            and graphs["fixup"] == {40: ["ForceLock"], 46: ["ForceUnlock"]}, "Vanilla door actions differ")
    owner = PREVIOUS / "work/assets/owner.questphase"
    apartment = PREVIOUS / "work/package_01/review/kerry.scene"
    for file, key in ((owner, "visitor"), (apartment, "apartment")):
        require(groups[key][0]["provider"] == ARCHIVE and sha(file) == groups[key][0]["sha256"] and
                not actions(root(Path(str(file) + ".json"))), "Unexpected villa controller or front door action")
    comparisons = {(v.get("factName"), v.get("comparisonType"), v.get("value")) for v in walk(root(Path(str(owner) + ".json")))
                   if isinstance(v.get("factName"), str) and "comparisonType" in v}
    require(all((fact, "GreaterOrEqual", 1) in comparisons for fact in ("sq028_kerry_friend", "sq028_kerry_relationship")),
            "Visitor relationship conditions differ")
    base = read(BASE)
    saves = {}
    for name in ("AutoSave-10", "AutoSave-13", "ManualSave-10"):
        dump = read(WORK / f"saves/{name}.json")
        folder = safe(Path(base["save_root"]), name)
        require(dump["slot"] == name and dump["sha256"] == sha(folder / "sav.dat"), "Save fixture changed")
        states = {}
        for part, where in places.items():
            match, = [e for e in dump["matches"] if int(e["id"]) == where["controller"]]
            ps = match["state"]
            require(ps["$type"] == "DoorControllerPS", "Wrong saved controller")
            states[part] = {field: ps[field] for field in ("isOpened", "isLocked", "isSealed", "isBusy", "deviceState")}
        p = read(folder / "metadata.9.json")["Data"]["metadata"]["playerPosition"]
        saves[name] = dict(sha256=dump["sha256"], facts=dump["facts"], controllers=states,
                           metres_from_entrance=round(math.dist([p[k] for k in "XYZ"], [front["position"][k] for k in "XYZ"]), 2))
    return dict(placements=places, actions=graphs, providers=providers, saves=saves)


def class_code(code, name):
    start = code.index("class " + name + " extends ")
    return code[start:code.index("\n}", start)]


def method(cls, name):
    match = re.search(r"^  [^\n]*?func " + name + r"\([^\n]*\{\n([\s\S]*?)^  \}", cls, re.M)
    require(match is not None, "Missing compiled method " + name)
    return match.group(1)


def verify():
    from fixtures import exercise

    prior = read(BASE)
    before = prior["core_files"] + prior["recap_companion"]
    files = {p.relative_to(PACKAGE).as_posix() for p in PACKAGE.rglob("*") if p.is_file()}
    changed = [new for old in before if (new := row(PACKAGE, old["path"])) != old]
    require(sha(BASE) == BASE_SHA and len(files) == 53 and files == {r["path"] for r in before} and
            [r["path"] for r in changed] == [SCRIPT] and safe(PACKAGE, SCRIPT).read_bytes() == render(safe(PREV_PACKAGE, SCRIPT).read_bytes()),
            "Package failed exact readback")
    proof = read(COMPILE / "assessment.json")
    require(proof["status"] == "PASS" and proof["changed_sources"] == [SCRIPT] and proof["source_after"][SCRIPT] == changed[0]["sha256"]
            and sha(COMPILE / "cache/compiled.redscripts") == proof["compiled_sha256"], "Unexpected compiler result")
    info = evidence()
    code = (COMPILE / "compiled.script").read_text(encoding="utf-8-sig")
    housing = class_code(code, "PTFR.Housing.HousingState")
    door = class_code(code, "Door")
    controller = class_code(code, "DoorControllerPS")
    require(code.count("this.InitializeKerryFrontDoor();") == 1 and code.count("kerryFrontDoorInitialized =") == 1
            and "persistent let kerryFrontDoorInitialized: Bool" in housing
            and 'if this.HousingReadyForReveal() {\n      this.InitializeKerryFrontDoor();' in method(housing, "Poll")
            and "this.Tower()" in method(housing, "HousingReadyForReveal"), "Unbound one-time initialization")
    toggle = method(controller, "OnToggleOpen")
    require("this.SetIsOpened(false);" in toggle and "this.ToggleOpenOnDoor()" in toggle and
            "this.SetIsOpened(true);" in method(controller, "ToggleOpenOnDoor")
            and "EntityProxy_DisablePhysics" in method(controller, "OnSetIsOpened") and "PTFRInitializeKerryEntrance" not in controller,
            "Native player or collision path differs")
    cases = exercise(method(housing, "InitializeKerryFrontDoor"), method(door, "PTFRInitializeKerryEntrance"), info["saves"])
    write(HERE / "door_evidence.json", info)
    write(QA, dict(status="PASS", baseline_manifest=BASE_SHA, changed=changed, package_files=len(files),
                   archive=sha(safe(PACKAGE, ARCHIVE)), archive_source=str(PREVIOUS / "work/package_01/source"),
                   compile_proof=sha(COMPILE / "assessment.json"), registered_sources=proof["registered_sources"],
                   compiled_readback=sha(COMPILE / "compiled.script"), decompiler_sha256=sha(CLI),
                   door_evidence=sha(HERE / "door_evidence.json"), provider_readback=sha(PROVIDERS),
                   compiled_branch_fixtures=cases, gameplay="PENDING"))
    print(f"Verified {len(files)} package files, {proof['registered_sources']} compiled sources and {len(cases)} door fixtures.")


if __name__ == "__main__":
    verify()
