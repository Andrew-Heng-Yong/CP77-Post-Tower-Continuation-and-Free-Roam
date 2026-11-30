"""Check the packed villa scene, its entry/exit controller and the installed baseline."""

from copy import deepcopy
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
PREVIOUS = HERE.parent / "apartment_shower_20261124_01"
BASE = PREVIOUS / "installed_manifest.json"
BASE_SHA = "27174ADD146EEF9E67BBAD9556D525EA94429426A307C6CEA9EEE3DB0509E5EA"
WORK = HERE / "work"
INPUTS = WORK / "assets"
PACK = WORK / "package_01"
PACKAGE = PACK / "package"
QA = HERE / "verification.json"
NAMES = ["shower", "coffee_mug", "guitar", "guitar_pick"]

sys.path[:0] = [str(HERE.parent / "misty_rooftop_seat_20261117_01"), str(HERE.parent / "phone_support_ph1"),
                str(HERE.parent / "kerry_driveway_20261120_01"), str(ROOT / "tools")]
from assess import walk
from audit_h10_mirror_entry_paths import path
from build import ARCHIVE, read, row, sha, write
from model import model
from report_scene_route import scalars, unwrap
from test_b0_h10_mirror_prompt import nodes, reachable, targets


def require(value, message):
    if not value:
        raise ValueError(message)


def check_props(before, native, after):
    require(before["props"] == native["props"], "Private scene's prop sources diverged from the original villa")
    require([p["propName"] for p in before["props"]] == NAMES, "Villa prop inventory drift")
    expected = deepcopy(before)
    references = []
    for i, p in enumerate(expected["props"]):
        spawn = p["spawnDespawnParams"]
        require(p["propId"]["id"] == i and spawn["isEnabled"] == spawn["spawnOnStart"] == 1, "Unexpected original prop")
        require(all(spawn[k] == 0 for k in ("alwaysSpawned", "findInWorld", "keepAlive", "prefetchAppearance")),
                "Additional acquisition option in use")
        require(spawn["itemOwnerId"]["id"] == 4294967040, "Prop has an inventory owner")
        require(p["entityAcquisitionPlan"] == ("findInNode" if i < 2 else "spawnDespawn"), "Unexpected acquisition plan")
        references.append(unwrap(p["findEntityInNodeParams"]["nodeRef"] if i < 2 else spawn["spawnMarkerNodeRef"]))
        p["entityAcquisitionPlan"] = "spawnDespawn"
        spawn["isEnabled"] = 0
        spawn["spawnOnStart"] = 0
    require(references == ["#dlc6_apart_cct_dtn_dvc_shower", "#dlc6_apart_cct_dtn_coffee_mug",
                           "#dlc6_sm_apart_cct_dtn_interactions", "#dlc6_sm_apart_cct_dtn_interactions"], "Unexpected prop target")
    guitar = before["props"][2]
    require(unwrap(guitar["specPropRecordId"]) == unwrap(guitar["spawnDespawnParams"]["specRecordId"]) == "0",
            "The guitar has a spawn record")
    require(expected == after, "Packed scene differs outside the ten requested prop properties")

    body = {k: v for k, v in after.items() if k not in {"props", "debugSymbols"}}
    def ids(kind):
        return {r["id"] for r in walk(body) if r.get("$type") == kind}
    require(ids("scnPropId") == {4294967295} and ids("scnPerformerId") == {513, 4294967040},
            "An interaction or support table uses a prop or non-player performer")
    require([p["actorId"]["id"] for p in after["playerActors"]] == [2], "Player performer changed")
    require(all(a["spawnDespawnParams"]["spawnOnStart"] == 0 for a in after["actors"]), "Unexpected actor entry spawn")
    names = set(NAMES + references)
    for node in walk(after["sceneGraph"]):
        require(not any(isinstance(v, str) and v in names for v in node.values()), "A scene node addresses a prop by name")


def check_routes(after, owner_path, depot):
    graph = nodes(after)
    require(len(graph) == 44 and set(graph) - reachable(graph, 1) == {175, 176, 209}, "Unexpected reachable scene nodes")
    require(targets(graph[1]) == [215, 1112] and targets(graph[1112]) == [2], "Villa exit watcher changed")
    cycles = {"seat": [4, 8, 10, 33, 40, 504, 4], "shower": [47, 51, 172, 193, 202, 179, 61, 47],
              "bedroom_seat": [1616, 1618, 1624, 1626, 1632, 1634, 1616], "wardrobe": [1739, 1737, 1741, 1735, 1739]}
    for name, cycle in cycles.items():
        require(path(graph, 1, cycle[0], attachments=False), f"Entry no longer reaches {name}")
        require(all(path(graph, a, b, attachments=False) == [a, b] for a, b in zip(cycle, cycle[1:])), f"Broken {name} loop")
    require(targets(graph[183]) == [193, 193] and 175 not in reachable(graph, 47), "Shower blood animation became reachable")
    require(170 in targets(graph[51]) and 207 in targets(graph[202])
            and list(scalars(graph[207], "function")) == ["StopWorkspot"], "Shower workspot/cleanup changed")
    for i, action in [(51, "Play"), (202, "Break")]:
        require(set(scalars(graph[i], "effectName")) == {"water", "water_onscreen"}
                and list(scalars(graph[i], "action")) == [action, action]
                and any(r.get("$type") == "NodeRef" and r.get("$value") == "#dlc6_apart_kerry_shower"
                        for r in walk(graph[i])), "Shower lost its local water effect")
    require(1465 in targets(graph[193]) and "HousingStatusEffect.Refreshed" in scalars(graph[1465], "statusEffectID"),
            "Shower status effect changed")
    owner = model(owner_path)["root/3"]
    require(list(scalars(owner["nodes"][4]["sceneFile"], "DepotPath")) == [depot] and set(owner["edges"]) == {
        (0,"Out",3,"In"), (3,"Out",5,"In"), (5,"Out",4,"in"), (4,"out",6,"In"),
        (4,"Default INT",6,"In"), (6,"Out",3,"In")}, "Private entry, interruption or re-entry changed")
    ranges = [r for r in walk(owner["nodes"][3]) if r.get("$type") == "questDistanceComparison_ConditionType"]
    require(len(ranges) == 2 and all(r["comparisonType"] == "LessOrEqual" and r["distanceDefinition2"]["distanceValue"] == 32
                                     for r in ranges), "Villa entry distance changed")
    return cycles


def verify():
    require(sha(BASE) == BASE_SHA, "Installed manifest drift")
    baseline = read(BASE)
    managed = baseline["core_files"] + baseline["recap_companion"]
    require(len(managed) == 53 and {r["path"] for r in managed} ==
            {f.relative_to(PACKAGE).as_posix() for f in PACKAGE.rglob("*") if f.is_file()}, "Unexpected staged file inventory")
    changed = [active for original in managed if (active := row(PACKAGE, original["path"])) != original]
    packed = read(PACK / "readback.json")
    require([r["path"] for r in changed] == [ARCHIVE] and changed[0]["sha256"] == packed["archive"]
            and (packed["members"], packed["unchanged_members"]) == (1780, 1779) and set(packed["changes"]) == {"kerry"},
            "Archive or deployment inventory differs outside the private villa scene")
    providers = read(INPUTS / "providers.json")
    entries = {r["alias"]: r for r in providers["members"]}
    require(len(entries) == len(providers["members"]) == 6 and set(entries) == {"kerry", "native", "area", "mirror_area", "mirror", "owner"},
            "Missing or duplicate provider")
    for alias, record in entries.items():
        require(sha(INPUTS / record["file"]) == record["sha256"], f"Captured {alias} provider drift")
        if record["provider"] == ARCHIVE:
            expected = packed["changes"]["kerry"]["after"] if alias == "kerry" else record["sha256"]
            require(sha(PACK / "source" / record["depot"]) == expected, f"Private {alias} changed unexpectedly")
    edit = packed["changes"]["kerry"]
    require(edit["before"] == entries["kerry"]["sha256"] == sha(PACK / "review/kerry.reversed.scene")
            and edit["after"] == sha(PACK / "review/kerry.scene") != edit["before"], "Round-trip check failed")
    before = read(INPUTS / "kerry.scene.json")
    after = read(PACK / "review/kerry.scene.json")
    native = read(INPUTS / "native.scene.json")
    check_props(before["Data"]["RootChunk"], native["Data"]["RootChunk"], after["Data"]["RootChunk"])
    checked = check_routes(after, INPUTS / "owner.questphase.json", edit["depot"])
    write(QA, {"status": "PASS", "baseline_manifest": BASE_SHA, "changed": changed, "packed": packed,
               "disabled_entry_props": NAMES, "provider_inventory_sha256": sha(INPUTS / "providers.json"),
               "archives_scanned": providers["archives"], "scene_nodes": 44, "reachable_nodes": 41,
               "entry_radius_m": 32, "interaction_cycles": checked, "gameplay": "PENDING"})
    print("Verified the four unused prop declarations, both seats, shower, wardrobe and villa entry/exit controller.")


if __name__ == "__main__":
    verify()
