"""Qualify the installed baseline and the five packed post-Tower shower scenes."""

from collections import defaultdict
from copy import deepcopy
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
WORK = HERE / "work"
PREVIOUS = HERE.parent / "recap_adams_timing_20261124_01"
BASE = PREVIOUS / "installed_manifest.json"
BASE_SHA = "E8EFFFBB90697E13F967AA73E8E85854A1312E76176D8AE2C4972746FC60E9D4"
INPUTS = WORK / "inputs_03"
PACK = WORK / "package_02"
PACKAGE = PACK / "package"
QA = HERE / "verification.json"
HOMES = ("northside", "japantown", "glen", "corpo", "kerry")

sys.path.insert(0, str(HERE.parents[1] / "tools"))
sys.path.insert(0, str(HERE.parent / "phone_support_ph1"))
sys.path.insert(0, str(HERE.parent / "misty_rooftop_seat_20261117_01"))
from audit_h10_mirror_entry_paths import path
from build import ARCHIVE, read, row, sha, write
from model import model
from report_scene_route import scalars, unwrap
from test_b0_h10_mirror_prompt import nodes, reachable, targets


def require(value, message):
    if not value:
        raise ValueError(message)


def workspot_actions(resource):
    root = resource["Data"]["RootChunk"]
    files = {r["Data"]["dataId"]["id"]: unwrap(r["Data"]["workspotResource"]["DepotPath"])
             for r in root["workspots"] if "workspotResource" in r["Data"]}
    return {i["workspotInstanceId"]["id"]: files[i["dataId"]["id"]] for i in root["workspotInstances"]
            if i["dataId"]["id"] in files}


def contains_blood(value):
    if isinstance(value, dict):
        return any(contains_blood(v) for v in value.values())
    if isinstance(value, list):
        return any(contains_blood(v) for v in value)
    return isinstance(value, str) and any(w in value.lower() for w in ("cough_blood", "rh_blood", "wash_blood", "shower_blood"))


def check_home(home, packed, workspots):
    before = read(INPUTS / f"{home}.scene.json")
    old = nodes(before)
    after = read(PACK / "review" / f"{home}.scene.json")
    new = nodes(after)
    detail = packed["changes"][home]
    assert sha(INPUTS / f"{home}.scene") == detail["before"] == sha(PACK / "review" / f"{home}.reversed.scene")
    assert sha(PACK / "review" / f"{home}.scene") == detail["after"] != detail["before"]
    signatures = {"entries": "entryPoints", "exits": "exitPoints"}
    points = {key: {unwrap(p["name"]): p["nodeId"]["id"] for p in after["Data"]["RootChunk"][field]}
              for key, field in signatures.items()}
    assert points == {"entries": {"in": 1}, "exits": {"out": 2}}
    caller = [(graph_path, i) for graph_path, group in model(INPUTS / f"{home}_owner.questphase.json").items()
              for i, node in group["nodes"].items() if node["$type"] == "questSceneNodeDefinition"
              and list(scalars(node["sceneFile"], "DepotPath")) == [detail["depot"]]
              and any(b == i and destination == "in" for a, source, b, destination in group["edges"])]
    assert len(caller) == 1
    assert path(old, 1, 47, attachments=False) and path(old, 47, 175, attachments=False) == [47, 51, 172, 183, 175]
    assert old[183]["weights"]["Elements"][:2] == [3, 1] and targets(old[183]) == [193, 175]
    assert [i for i,n in old.items() if 175 in targets(n)] == [183]
    assert contains_blood(old[175])

    # Compare the entire packed document. Only the destination ID of the sick outcome may differ.
    expected = deepcopy(before)
    dest = nodes(expected)[183]["outputSockets"][1]["destinations"][0]
    assert dest["nodeId"]["id"] == 175 and (dest["isockStamp"]["name"], dest["isockStamp"]["ordinal"]) == (0, 0)
    dest["nodeId"]["id"] = 193
    expected["Header"]["ExportedDateTime"] = after["Header"]["ExportedDateTime"]
    assert expected == after, home
    old_bytes = (INPUTS / f"{home}.scene").read_bytes()
    new_bytes = (PACK / "review" / f"{home}.scene").read_bytes()
    assert [(old_byte, new_byte) for old_byte, new_byte in zip(old_bytes, new_bytes, strict=True)
            if old_byte != new_byte] == [(175, 193)]

    assert targets(new[172]) == [193, 183] and targets(new[183]) == [193, 193]
    assert list(scalars(new[172], "factName")) == ["q101_done"]
    visits = reachable(new, 1)
    assert reachable(old, 1) - visits == {175, 176, 209}
    assert not {175, 176, 209} & visits and not any(contains_blood(new[i]) for i in visits)
    spots = workspot_actions(after)
    assert spots[170] == spots[209] == workspots["normal_idle"] and spots[176] == workspots["blood_idle"]
    usage = {spot["id"] for i in visits for spot in scalars(new[i], "workspotInstanceId")}
    assert 170 in usage and not any(spots.get(i) == workspots["blood_idle"] for i in usage)
    assert path(new, 47, 193, attachments=False) == [47, 51, 172, 193]
    assert path(new, 193, 47, attachments=False) == [193, 202, 179, 61, 47]
    assert targets(new[1112]) == [2] and 1112 in targets(new[1])
    assert 170 in targets(new[51]) and 207 in targets(new[202])
    assert list(scalars(new[207], "function")) == ["StopWorkspot"]
    spray = "shower" if home in {"glen", "corpo"} else "water"
    assert set(scalars(new[51], "effectName")) == set(scalars(new[202], "effectName")) == {spray, "water_onscreen"}
    assert list(scalars(new[51], "action")) == ["Play", "Play"] and list(scalars(new[202], "action")) == ["Break", "Break"]
    refreshed = [i for i in targets(new[193]) if "HousingStatusEffect.Refreshed" in scalars(new[i], "statusEffectID")]
    assert len(refreshed) == 1
    assert targets(new[175]) == targets(old[175]) and path(new, 175, 193, attachments=False) == [175, 193]
    if home != "kerry":
        assert path(new, 220, 226, attachments=False) and 386 in targets(new[220]) and 397 in targets(new[226])
    return {"depot": detail["depot"], "caller": caller[0], "scene_nodes": len(new),
            "blood_nodes_disconnected": [175, 176, 209], "refreshed_node": refreshed[0],
            "normal_shower_cycle": [47, 51, 172, 193, 202, 179, 61, 47]}


def verify():
    assert sha(BASE) == BASE_SHA
    baseline = read(BASE)
    managed = baseline["core_files"] + baseline["recap_companion"]
    assert len(managed) == 53
    assert sorted(p.relative_to(PACKAGE).as_posix() for p in PACKAGE.rglob("*") if p.is_file()) == sorted(r["path"] for r in managed)
    candidate = [row(PACKAGE, r["path"]) for r in managed]
    changes = [r for r, original in zip(candidate, managed) if r != original]
    packed = read(PACK / "readback.json")
    assert [r["path"] for r in changes] == [ARCHIVE] and packed["archive"] == changes[0]["sha256"]
    assert len(packed["changes"]) == 5 and (packed["members"], packed["unchanged_members"]) == (1780, 1775)
    providers = read(INPUTS / "providers.json")
    workspots = {}
    copies = defaultdict(set)
    for member in providers["members"]:
        raw = INPUTS / member["file"]
        assert sha(raw) == member["sha256"]
        alias = member["alias"]
        if alias not in {"normal_idle", "blood_idle"}:
            continue
        tree = read(raw.with_suffix(".workspot.json"))["Data"]["RootChunk"]
        anim = "stand_wall_lean0__2h_on_wall__01" if alias == "normal_idle" else "stand_wall_lean0__rh_blood__01"
        assert set(scalars(tree, "animName")) == {anim} and set(scalars(tree, "idleAnim")) == {"None", anim}
        if alias == "normal_idle":
            assert not contains_blood(tree)
        workspots[alias] = member["depot"]
        copies[alias].add(member["sha256"])
    assert set(copies) == {"normal_idle", "blood_idle"} and all(len(h) == 1 for h in copies.values())
    h10 = nodes(read(INPUTS / "h10.scene.json"))
    assert targets(h10[51]) == [193, 170] and 175 not in reachable(h10, 1)
    homes = {home: check_home(home, packed, workspots) for home in HOMES}
    write(QA, {"status": "PASS", "baseline_manifest": BASE_SHA, "changed": changes, "packed": packed,
               "provider_inventory_sha256": sha(INPUTS / "providers.json"), "archives_scanned": providers["archives"],
               "homes": homes, "gameplay": "PENDING"})
    print("All five packed shower scenes passed the graph, animation, workspot, exit, reward and saved-node checks.")


if __name__ == "__main__":
    verify()
