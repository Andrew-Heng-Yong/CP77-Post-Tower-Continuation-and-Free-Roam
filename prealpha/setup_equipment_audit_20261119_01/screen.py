"""Screen installed stock records and saved loadouts. Reads only local audit exports."""

import json
import re
from collections import defaultdict, deque
from pathlib import Path


HERE = Path(__file__).resolve().parent
WORK = HERE / "work"
ROOT = HERE.parent.parent
SLOTS = ("AutoSave-13", "AutoSave-14", "AutoSave-16", "EndGameSave-126", "ManualSave-32", "ManualSave-33")
R1 = ROOT / ("prealpha/cyberware_optics_20261119_01/candidate_01/package/"
             "r6/scripts/PTFR_Consolidated/PTFR_RestrictionsR1.reds")
MANAGED = {
    "ArmsCW", "ArmsCWStyle", "HandsCW", "FrontalCortexCW", "SystemReplacementCW", "EyesCW",
    "MusculoskeletalSystemCW", "NervousSystemCW", "CardiovascularSystemCW", "IntegumentarySystemCW", "LegsCW",
}
REMOVE = {"ArmsCW", "ArmsCWStyle", "HandsCW"}
CAPACITY_PERKS = {"Tech_Central_Perk_2_2", "Tech_Master_Perk_3", "Tech_Central_Milestone_2"}


def item_names(source, method):
    body = source.split("public static func " + method + "(record:", 1)[1].split("\n  }", 1)[0]
    return set(re.findall(r'record == t"([^"]+)"', body))


def treatment(row, tattoos, functional_eyes=()):
    area = row["area"].removeprefix("EquipmentArea.")
    if row["name"] in functional_eyes:
        return "kept_active"
    if row["name"] in tattoos:
        return "suppressed"
    if area in REMOVE:
        return "removed"
    if area in MANAGED:
        return "suppressed"
    return "kept_active" if area else "no_declared_area"


def catalogue(rows, tattoos):
    # This is a permissive candidate screen. Blueprint prereqs, mutually exclusive
    # parts and actual runtime activation can only narrow these possible owners.
    parts_by_slot = defaultdict(set)
    packages = {row["id"]: set(row["onEquip"]) for row in rows}
    for row in rows:
        if not row["area"]:
            for slot in row["placement"]:
                parts_by_slot[slot].add(row["id"])
    parents = defaultdict(set)
    for row in rows:
        child_ids = set(row["linkedParts"])
        for slot in row["accepts"]:
            child_ids.update(parts_by_slot[slot])
        for child_id in child_ids:
            parents[child_id].add(row["id"])
    queue = deque(k for k, v in packages.items() if v and k in parents)
    while queue:
        child = queue.popleft()
        for parent in parents[child]:
            if not packages[child].issubset(packages[parent]):
                packages[parent].update(packages[child])
                queue.append(parent)

    def overlaps(include_parts):
        owners = defaultdict(lambda: defaultdict(set))
        for row in rows:
            kind = treatment(row, tattoos)
            if kind == "no_declared_area":
                continue
            for package in packages[row["id"]] if include_parts else row["onEquip"]:
                owners[kind][package].add(row["name"])
        results = {}
        for kind in ("kept_active", "removed"):
            shared = owners["suppressed"].keys() & owners[kind].keys()
            results[kind] = {p: {"suppressed_records": len(owners["suppressed"][p]),
                                 "other_records": len(owners[kind][p])} for p in sorted(shared)}
        return results

    return {
        "items": len(rows),
        "with_direct_packages": sum(bool(r["onEquip"]) for r in rows),
        "cellular_adapter_records": sum(r["cyberType"] == "AdaptiveStemCells" and
                                        r["area"] == "EquipmentArea.IntegumentarySystemCW" for r in rows),
        "static_unequip_blocked_removal_records": sorted(r["name"] for r in rows if r["unequipBlocked"] and
                                                        r["area"].removeprefix("EquipmentArea.") in REMOVE),
        "direct": overlaps(False),
        "including_possible_parts": overlaps(True),
    }


def loadout(save, records, tattoos, basic_eyes):
    # Match an equipment instance to its saved inventory object, including flags.
    # Skip ambiguous or absent matches when attributing parts.
    inventory = defaultdict(list)
    for item in save["inventory_matches"]:
        inventory[item["key"], item["flags"]].append(item)
    slots = save["equipped"]
    perks = {row["name"] for row in save["perks"]}
    missing_parts = set()
    unknown = set()
    packages = {}
    for row in slots:
        key = (row["key"], row["flags"])
        if key in packages:
            continue
        ids = {row["id"]}
        matches = inventory[key]
        if len(matches) == 1:
            ids.update(part["id"] for part in matches[0]["parts"])
        else:
            missing_parts.add(row["area"])
        unknown.update(ids - records.keys())
        packages[key] = set().union(*(records[i]["onEquip"] for i in ids if i in records))

    def shared(functional_eyes):
        suppressed = set()
        active = set()
        for row in slots:
            record = records.get(row["id"])
            if record is None:
                continue
            kind = treatment(record, tattoos, functional_eyes)
            if kind == "suppressed" and row["area"] in MANAGED:
                suppressed.update(packages[row["key"], row["flags"]])
            elif kind != "suppressed":
                active.update(packages[row["key"], row["flags"]])
        return sorted(suppressed & active)

    third_skeleton = any(row["area"] == "MusculoskeletalSystemCW" and row["slot"] >= 2 for row in slots)
    adapter = any(row["area"] == "IntegumentarySystemCW" and
                  records.get(row["id"], {}).get("cyberType") == "AdaptiveStemCells" for row in slots)
    return {
        "save_sha256": save["save_sha256"],
        "managed_installed": len({(r["key"], r["flags"]) for r in slots if r["area"] in MANAGED}),
        "third_or_later_skeleton_occupied": third_skeleton,
        "license_to_chrome_and_third_slot": third_skeleton and "Tech_Central_Milestone_3" in perks,
        "cellular_adapter_installed": adapter,
        "built_different_and_adapter": adapter and "Tech_Central_Perk_3_3" in perks,
        "capacity_perks_bought": sorted(perks & CAPACITY_PERKS),
        "stock_package_overlaps_before_removal": shared(()),
        "old_basic_kiroshi_rule_control": shared(basic_eyes),
        "unknown_record_ids": sorted(unknown),
        "inventory_parts_unresolved_for": sorted(missing_parts),
    }


def main():
    source = R1.read_text(encoding="utf-8-sig")
    area_rule = source.split("public static func Area(", 1)[1].split("\n  }", 1)[0]
    assert set(re.findall(r"gamedataEquipmentArea\.(\w+)", area_rule)) == MANAGED
    tattoos = set.union(*(item_names(source, family) for family in ("JohnnyTattoo", "TogetherForever", "TygerClaws")))
    basic_eyes = item_names(source, "BasicKiroshi")
    assert len(tattoos) == 15 and "Items.AdvancedKiroshiOpticsBareLegendary" in basic_eyes
    summary = {"catalogues": {}, "saves": {}}
    for key in ("base", "ep1"):
        with (WORK / f"{key}_stock.jsonl").open(encoding="utf-8-sig") as stream:
            records = {r["id"]: r for line in stream if (r := json.loads(line))}
        summary["catalogues"][key] = catalogue(records.values(), tattoos)
        if key == "ep1":
            for name in SLOTS:
                save = json.loads((WORK / f"{name}.json").read_text(encoding="utf-8-sig"))
                summary["saves"][name] = loadout(save, records, tattoos, basic_eyes)
    assert "1E1C8050F0" in summary["saves"]["EndGameSave-126"]["old_basic_kiroshi_rule_control"]
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
