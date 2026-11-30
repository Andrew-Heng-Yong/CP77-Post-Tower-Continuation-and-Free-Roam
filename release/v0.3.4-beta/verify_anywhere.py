"""Check packaged graph identities and exercise the H10 entries against optional archive fixtures."""
import base64
import binascii
from copy import deepcopy
import itertools
import json
from pathlib import Path
import shutil
import struct
import sys

from verify_scripts import GAME, HERE, ROOT, WORK, read, safe, sha, verify_rows, write

PRE = ROOT / "prealpha"
sys.path.insert(0, str(PRE))
from computer_anywhere_activation_20261125_01 import verify as computer
sys.path.insert(0, str(PRE / "idle_anywhere_20261125_01"))
from idle_anywhere_20261125_01 import verify_h10 as idle
from model import model, walk

BUILD = WORK / (WORK / "selected.txt").read_text().strip()
REVIEW = BUILD / "review"
PROVIDERS = BUILD / "provider_readback"
CORE_AREA = "$/03_night_city/ne3/#DeceptiousQuestCore/#DeceptiousQuestCore_tr"
COMPONENTS = {
    "ComputerAnywhere": ("ComputerAnywhere", "comp", computer.COMP),
    "IdleAnywhere": ("IdleAnywhere", "idleanywhere", idle.IDLE),
    "wheel": ("#AnywhereLogic", "anywhere_sector", idle.WHEEL),
    "core": ("zDeceptiousQuestCore", "deceptiousquestcore", CORE_AREA),
}


def graphs():
    result = {}
    for name in ("ComputerAnywhere", "IdleAnywhere"):
        old = model(REVIEW / (name + ".previous.questphase.json"))
        new = model(REVIEW / (name + ".questphase.json"))
        comparable = deepcopy(new)
        additions = []
        for i, node in comparable["root"]["nodes"].items():
            for part in list(walk(node)):
                for child in part.get("conditions", [])[:]:
                    if child.get("triggerAreaRef", {}).get("$value") == CORE_AREA:
                        assert part["operation"] == "AND" and child["type"] == "IsInside" and child["isPlayerActivator"] == 1
                        part["conditions"].remove(child)
                        additions.append(i)
        assert sorted(additions) == [3, 6, 11, 14] and comparable == old
        assert computer.reciprocal(read(REVIEW / (name + ".questphase.json"))) == 23
        result[name] = new["root"]
    return result


def resources():
    inventory = read(PROVIDERS / "inventory.json")
    inputs = read(PROVIDERS / "ep1.quest.json")["Data"]["RootChunk"]["graph"]["Data"]["nodes"]
    ids = {n["Data"]["id"] for n in inputs}
    registrations = {}
    for r in inventory["entries"]:
        phase_id = binascii.crc_hqx((r["depot"] + ":1").encode(), 65535)
        assert phase_id not in ids and r["depot"] not in registrations
        ids.add(phase_id)
        registrations[r["depot"]] = phase_id
    assert (registrations[computer.ENTRY], registrations[idle.ENTRY]) == (962, 63477)
    assert all(row["depot"] != computer.BODY for row in inventory["members"]) and inventory["alias_target"] == computer.BODY
    assert inventory["alias_source"] == r"base\quest\deceptious_quests\deceptious_quest_23.questphase"
    assert sha(PROVIDERS / "projected_tablet.questphase") == sha(computer.REVIEW / "tablet.questphase")
    assert read(PROVIDERS / "projected_tablet.questphase.json")["Data"] == read(computer.REVIEW / "tablet.questphase.json")["Data"]
    # Inspect the actual compiled adapter's source alongside a typed projection
    # of its single edit. Codeware's live callback is a separate gameplay check.
    script = (HERE / "Anywhere.reds").read_text()
    assert script.count("ResourceTarget.Path(") == 1 and computer.BODY.replace("\\", "\\\\") in script
    assert 'RegisterCallback(n"Resource/Load"' in script and 'ArraySize(tablet.phasePrefabs) == 1' in script
    assert 'NodeRefToHash(CreateNodeRef("#loc_arasaka_tower"))' in script and script.count("ArrayErase(") == 1
    assert read(WORK / "compile_checks.json")["adapter_sha256"] == sha(HERE / "Anywhere.reds")
    old = read(PROVIDERS / "deceptious_quest_23.questphase.json")["Data"]
    old["RootChunk"]["phasePrefabs"] = []
    assert old == read(PROVIDERS / "projected_tablet.questphase.json")["Data"]
    return dict(archives=inventory["archives"], xl_files=inventory["xl_files"], native_ids=len(inputs),
                registrations=len(registrations), computer_id=962, idle_id=63477,
                projected_tablet_sha256=sha(PROVIDERS / "projected_tablet.questphase"))


def volume_contains(file, marker, xyz):
    sector = read(PROVIDERS / (file + ".streamingsector.json"))["Data"]["RootChunk"]
    record, = [r for r in sector["nodeData"]["Data"] if r["QuestPrefabRefHash"]["$value"] == marker]
    node = sector["nodes"][record["NodeIndex"]]["Data"]
    assert sector["category"] == "AlwaysLoaded" and node["$type"] == "worldTriggerAreaNode"
    assert any(h["Data"]["isEnabled"] for h in node["notifiers"])
    assert all(record["Pivot"][c] == 0 for c in "XYZ")
    # Convert the saved position to trigger-local space. The tablet trigger's
    # authored quaternion has a non-unit length and a rotation around Y.
    qx, qy, qz, qw = (record["Orientation"][k] for k in ("i", "j", "k", "r"))
    norm = qx*qx + qy*qy + qz*qz + qw*qw
    assert norm > 0
    px, py, pz = (xyz[c] - record["Position"][c] for c in "XYZ")
    tx, ty, tz = (2*(qz*py - qy*pz), 2*(qx*pz - qz*px), 2*(qy*px - qx*py))
    x = (px + (qw*tx - qy*tz + qz*ty) / norm) / record["Scale"]["X"]
    y = (py + (qw*ty - qz*tx + qx*tz) / norm) / record["Scale"]["Y"]
    z = (pz + (qw*tz - qx*ty + qy*tx) / norm) / record["Scale"]["Z"]
    cooked = base64.b64decode(node["outline"]["Data"]["buffer"], validate=True)
    count, = struct.unpack_from("<I", cooked)
    assert len(cooked) == 8 + count * 16
    vertices = [struct.unpack_from("<4f", cooked, 4 + i * 16) for i in range(count)]
    height, = struct.unpack_from("<f", cooked, len(cooked) - 4)
    assert all(v[2] == 0 for v in vertices)
    inside = False
    for last, current in zip(vertices[-1:] + vertices[:-1], vertices, strict=True):
        if (last[1] > y) != (current[1] > y) and x < (current[0] - last[0]) * (y - last[1]) / (current[1] - last[1]) + last[0]:
            inside = not inside
    return inside and 0 <= z <= height


def activation_cases(entry, case_root):
    computer_save, control = read(computer.WORK / "saved.json")
    idle_save = read(idle.WORK / "saved.json")[0]
    assert computer_save["sha256"] == idle_save["sha256"]
    root = Path(read(PRE / "computer_net_20261125_01/installed_manifest.json")["save_root"])
    assert sha(root / computer_save["slot"] / "sav.dat") == computer_save["sha256"]
    xyz = read(root / computer_save["slot"] / "metadata.9.json")["Data"]["metadata"]["playerPosition"]
    for _, sector, marker in COMPONENTS.values():
        assert volume_contains(sector, marker, xyz)
    auth = model(idle.REVIEW / "idle.phase.json")["root"]

    def make(name, data=None, original=False):
        graph = model(REVIEW / (name + ".previous.questphase.json"))["root"] if original else entry[name]
        if name == "ComputerAnywhere":
            return computer.Fixture(graph, data or computer_save)
        return idle.Fixture(graph, auth, data or idle_save)

    def started(f):
        return f.starts if isinstance(f, computer.Fixture) else f.started

    # Each fixture physically contains only its selected author archives and
    # registrations. The two PTFR entry graphs are identical in every case.
    mods = read(PRE / "computer_anywhere_20261125_01/installed.json")
    idle_install = read(PRE / "idle_anywhere_20261125_01/installed.json")
    installed = {r["path"]: r for r in mods["files"] + mods["dependencies"] + idle_install["files"]}
    results = []
    for bits in itertools.product((False, True), repeat=len(COMPONENTS)):
        active = {name for name, enabled in zip(COMPONENTS, bits, strict=True) if enabled}
        folder = case_root / ("".join("1" if bit else "0" for bit in bits))
        folder.mkdir(parents=True, exist_ok=False)
        for name in active:
            stem = COMPONENTS[name][0]
            for suffix in (".archive", ".archive.xl"):
                path = "archive/pc/mod/" + stem + suffix
                verify_rows(GAME, [installed[path]])
                shutil.copyfile(safe(GAME, path), folder / (stem + suffix))
        inside = {idle.H10}
        for stem, _, marker in COMPONENTS.values():
            if (folder / (stem + ".archive")).is_file() and (folder / (stem + ".archive.xl")).is_file():
                inside.add(marker)
        observed = []
        for name in ("ComputerAnywhere", "IdleAnywhere"):
            f = make(name)
            before = deepcopy(f.env["facts"])
            f.env["inside"] = inside.copy()
            f.advance(elapsed=True)
            expected = {name, "core", "wheel"} <= active
            assert started(f) == int(expected)
            if expected:
                observed.append(name)
            else:
                assert f.env["facts"] == before
        results.append(dict(installed=sorted(active), started=observed))
    # Adding an optional mod later must wake the existing wait. A saved, running
    # standalone controller must resume at the same child and preserve its claim.
    transitions = []
    full = {idle.H10, *(c[2] for c in COMPONENTS.values())}
    for name in ("ComputerAnywhere", "IdleAnywhere"):
        blocked = make(name, control)
        blocked.env["inside"] = full.copy()
        blocked.advance(elapsed=True)
        assert started(blocked) == 0
        f = make(name)
        missing = COMPONENTS[name][2]
        f.env["inside"] = full - {missing}
        f.advance(elapsed=True)
        f = deepcopy(f)
        f.env["inside"] = full.copy()
        f.advance(elapsed=True)
        assert started(f) == 1
        transitions.append(name + " installed later on a saved wait")
        original = make(name, original=True)
        original.env["inside"] = full.copy()
        original.advance()
        assert original.node == 5
        original.nodes = entry[name]["nodes"]
        original.advance(elapsed=True)
        assert started(original) == 1 and original.node == 9
        pending = make(name)
        pending.env["inside"] = full.copy()
        pending.advance()
        pending.env["inside"].discard(CORE_AREA)
        pending.advance(elapsed=True)
        assert started(pending) == 0
        running = make(name, original=True)
        running.env["inside"] = full.copy()
        running.advance(elapsed=True)
        saved_facts = deepcopy(running.env["facts"])
        running.nodes = entry[name]["nodes"]
        running.advance(elapsed=True)
        assert started(running) == 1 and running.node == 9 and running.env["facts"] == saved_facts
        transitions.extend([name + " upgrade at H10 delay", name + " active child across upgrade",
                            name + " missing Quest Core during delay", name + " stays inactive during The Tower"])
    return results, transitions


def main():
    output = WORK / "qa_01"
    output.mkdir(exist_ok=False)
    resource_checks = resources()
    matrix, transitions = activation_cases(graphs(), output / "dependency_fixtures")
    payload = BUILD / "payload"
    files = {p.relative_to(payload).as_posix(): sha(p) for p in sorted(payload.rglob("*")) if p.is_file()}
    info = dict(status="PASS", resources=resource_checks, optional_archives=matrix, saved_transitions=transitions,
                bridge_files=files, provider_inventory_sha256=sha(PROVIDERS / "inventory.json"),
                fixtures="offline graph and archive readback", live_packaged_build="untested")
    write(output / "activation_checks.json", info)
    print(f"Passed {len(matrix)} dependency combinations and {len(transitions)} save and activation cases.")


if __name__ == "__main__":
    main()
