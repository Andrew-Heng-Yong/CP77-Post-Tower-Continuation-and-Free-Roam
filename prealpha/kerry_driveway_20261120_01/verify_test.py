"""Compare the serialized single-predicate edit and exercise the waiting save."""

import copy
import hashlib
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
HOLD = HERE / "work/hold_01"
ARCHIVE_SHA = "77702C7FB13CF464C5B5A1F163FFF834801D5677A7CFF0C07FD24AC01F19B784"


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest().upper()


def get_node(graph, node_id):
    node, = (h["Data"] for h in graph["nodes"] if h["Data"]["id"] == node_id)
    return node


def main():
    pack = read(HOLD / "archive_readback.json")
    original = next((HERE / "work/providers").rglob("kerry_visitor_owner.questphase"))
    before, after = original.read_bytes(), (HOLD / "packed.questphase").read_bytes()
    assert len(before) == len(after) == 9581
    changes = [i for i in range(len(before)) if before[i] != after[i]]
    assert changes == list(range(7793, 7798)) and before[7786:7798] == b"PTFRH1_Fault" and after[7786:7798] == b"PTFRH1_Ready"
    assert sha(original) == pack["before_member"] and sha(HOLD / "packed.questphase") == pack["after_member"]
    assert sha(HOLD / pack["archive_path"]) == pack["after"] == ARCHIVE_SHA
    assert pack["members"] == 1776 and pack["other_members_preserved"] == 1775

    expected = copy.deepcopy(read(Path(str(original) + ".json"))["Data"])
    actual = read(HOLD / "packed.questphase.json")["Data"]
    outer = get_node(expected["RootChunk"]["graph"]["Data"], 3)
    wait = get_node(outer["phaseGraph"]["Data"], 3)
    assert wait["$type"] == "questPauseConditionNodeDefinition" and wait["condition"]["Data"]["operation"] == "AND"
    facts = [c["Data"]["type"]["Data"] for c in wait["condition"]["Data"]["conditions"] if c["Data"]["$type"] == "questFactsDBCondition"]
    hold, = (c for c in facts if c["factName"] == "PTFRH1_Fault")
    ready, = (c for c in facts if c["factName"] == "PTFRH1_Ready")
    assert hold["comparisonType"] == ready["comparisonType"] == "Equal" and (hold["value"], ready["value"]) == (0, 1)
    hold["factName"] = "PTFRH1_Ready"
    assert expected == actual
    save = read(HERE / "save_readback.json")
    assert save["facts"]["PTFRH1_kerry_ScopeIssued"] == 1 and save["facts"]["PTFRH1_kerry_ServiceActive"] is None
    assert any(r["route"] == "1/64078/3" and r["node"] == 3 and r["type_token"] == "0xA135C358CCDC56C9" for r in save["registrations"])
    result = {**pack, "fixture_save": save["save_sha256"], "held_wait": "1/64078/3 node 3",
              "raw_changed_byte_offsets": changes, "sole_decoded_change": "inner wait compares PTFRH1_Ready to 0 in the slot previously comparing PTFRH1_Fault to 0",
              "existing_ready_comparison": "PTFRH1_Ready == 1, same conjunction",
              "unchanged_save_fields_nodes_edges_resources": True, "gameplay_verified": False}
    with (HERE / "test_readback.json").open("x", encoding="utf-8") as stream:
        json.dump(result, stream, indent=2)
        stream.write("\n")
    print("One changed predicate verified across the full native readback and AutoSave-1 fixture")


if __name__ == "__main__":
    main()
