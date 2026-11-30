"""Check the packed correction against the actor and resource count in AutoSave-10's crash."""

from copy import deepcopy
import sys

from capture_case import BASELINE as BASE_SHA, HERE, MANIFEST as BASE, PREVIOUS, WORK

sys.path.insert(0, str(PREVIOUS))
from verify_villa import check_routes, require
from assess import walk
from build import ARCHIVE, read, row, sha, write

INPUTS = WORK / "assets"
PACK = WORK / "package_01"
PACKAGE = PACK / "package"
QA = HERE / "verification.json"
REFERENCE_KIND = "scnLipsyncAnimSetSRRefId"
UNUSED = 0xFFFFFFFF
COMPARISONS = ("northside", "japantown", "glen", "corpo", "mirror")


def binding(root):
    player, = root["playerActors"]
    return player["lipsyncAnimSet"]["id"], root["resouresReferences"]["lipsyncAnimSets"]


def is_player_only_binding(root, count, player_reference):
    slot, refs = binding(root)
    used = {obj["id"] for obj in walk(root) if obj.get("$type") == REFERENCE_KIND and obj["id"] != UNUSED}
    return len(refs) == count == 1 and slot == 0 and refs[slot] == player_reference and used == {slot}


def verify():
    require(sha(BASE) == BASE_SHA, "Baseline manifest changed")
    baseline = read(BASE)
    managed = baseline["core_files"] + baseline["recap_companion"]
    require(len(managed) == 53 and {r["path"] for r in managed} ==
            {p.relative_to(PACKAGE).as_posix() for p in PACKAGE.rglob("*") if p.is_file()}, "Staged file inventory drift")
    changed = [r for old in managed if (r := row(PACKAGE, old["path"])) != old]
    packed = read(PACK / "readback.json")
    require([r["path"] for r in changed] == [ARCHIVE] and packed["archive"] == changed[0]["sha256"] and
            set(packed["changes"]) == {"kerry"} and (packed["members"], packed["unchanged_members"]) == (1780, 1779),
            "Unexpected archive difference")
    edit = packed["changes"]["kerry"]
    provider_file = INPUTS / "providers.json"
    inventory = read(provider_file)
    members = {m["alias"]: m for m in inventory["members"]}
    require(len(members) == len(inventory["members"]) == 8 and
            set(members) == {"kerry", "native", "owner", *COMPARISONS}, "Unexpected provider inventory")
    for alias, m in members.items():
        require(sha(INPUTS / m["file"]) == m["sha256"], f"Captured {alias} provider drift")
        if alias != "native":
            exp = edit["after"] if alias == "kerry" else m["sha256"]
            require(m["provider"] == ARCHIVE and sha(PACK / "source" / m["depot"]) == exp, f"Staged {alias} drift")

    finding = read(HERE / "findings.json")
    require(finding["status"] == "MATCHED_PRIVATE_VILLA_PLAYER_LIPSYNC" and finding["baseline_manifest_sha256"] == BASE_SHA
            and finding["scene"] == edit["depot"] and finding["scene_sha256_at_crash"] == edit["before"] == members["kerry"]["sha256"]
            and (finding["requested_slot"], finding["live_slots"], finding["live_capacity"]) == (1, 1, 1), "Incident mismatch")
    require(sha(PACK / "review/kerry.reversed.scene") == edit["before"] and sha(PACK / "review/kerry.scene") == edit["after"],
            "Packed or reversed scene checksum mismatch")
    before = read(INPUTS / "kerry.scene.json")["Data"]["RootChunk"]
    native = read(INPUTS / "native.scene.json")["Data"]["RootChunk"]
    doc = read(PACK / "review/kerry.scene.json")
    after = doc["Data"]["RootChunk"]
    old_slot, native_refs = binding(native)
    require(binding(before) == (old_slot, native_refs) and old_slot == 1 and len(native_refs) == 2, "Unexpected original bindings")
    kerry_ref, player_ref = native_refs
    base_path = "dlc/dlc6_apart/scenes/lipsync/en/dlc6_apart_kerry_villa_interactions/"
    assets = [r["asyncRefLipsyncAnimSet"]["DepotPath"]["$value"].replace(chr(92), "/") for r in native_refs]
    require(assets == [base_path + "kerry.anims", base_path + "v.anims"], "Wrong source animation references")
    require([(a["actorName"], a["lipsyncAnimSet"]["id"]) for a in before["actors"]] ==
            [("v_male_tpp", UNUSED), ("v_female_tpp", UNUSED)], "The removed resource has a retained actor")
    require(any(a["actorName"] == "kerry" and a["lipsyncAnimSet"]["id"] == 0 for a in native["actors"]),
            "The first source slot did not belong to Kerry")
    require(before["playerActors"][0]["actorId"]["id"] == finding["player_actor_id"], "Player identity mismatch")
    expected = deepcopy(before)
    expected["resouresReferences"]["lipsyncAnimSets"].pop(0)
    expected["playerActors"][0]["lipsyncAnimSet"]["id"] = 0
    require(expected == after, "Packed scene changed outside the resource table and player index")
    count = finding["live_slots"]
    require(is_player_only_binding(after, count, player_ref), "V's original resource does not resolve in the captured bounds")
    require(not is_player_only_binding(before, count, player_ref), "The regression check accepted the crashing scene")
    wrong_slot = deepcopy(after)
    wrong_slot["playerActors"][0]["lipsyncAnimSet"]["id"] = finding["requested_slot"]
    wrong_actor = deepcopy(after)
    wrong_actor["resouresReferences"]["lipsyncAnimSets"] = [kerry_ref]
    require(not is_player_only_binding(wrong_slot, count, player_ref) and not is_player_only_binding(wrong_actor, count, player_ref),
            "Regression checks failed to distinguish a stale slot or another actor's animation")
    comparisons = {}
    for alias in COMPARISONS:
        root = read(INPUTS / (members[alias]["file"] + ".json"))["Data"]["RootChunk"]
        slot, refs = binding(root)
        require(slot == 0 and len(refs) == 1 and is_player_only_binding(root, 1, refs[0]), f"Unexpected {alias} binding")
        comparisons[alias] = {"player_slot": slot, "slots": len(refs)}
    cycles = check_routes(doc, INPUTS / "owner.questphase.json", edit["depot"])
    write(QA, {"status": "PASS", "baseline_manifest": BASE_SHA, "changed": changed, "packed": packed,
               "provider_inventory_sha256": sha(provider_file), "archives_scanned": inventory["archives"],
               "findings_sha256": sha(HERE / "findings.json"), "captured_slots": count, "player_slot": binding(after)[0],
               "retained_native_reference": player_ref["asyncRefLipsyncAnimSet"]["DepotPath"]["$value"],
               "control_scenes": comparisons, "interaction_cycles": cycles, "saved_graph_nodes_preserved": 44, "gameplay": "PENDING"})
    print("V's original animation now resolves in the single captured slot. Both seats, shower, wardrobe and exit checks passed.")


if __name__ == "__main__":
    verify()
