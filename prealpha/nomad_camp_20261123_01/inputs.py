"""Collect the world sectors that can supply the relocated camp and its shops."""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
WS = HERE.parents[1]
DIAG = WS / "diagnostics/nomad_camp_20261123_01"
WORK = HERE / "work"
DEPOT = r"towercontinued\nomad_camp\relocated_services.questphase"


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def provider_inventory(rows):
    result = {}
    for row in rows:
        key = (row["depot"], row["archive"])
        if key in result:
            raise ValueError(f"Duplicate provider for {key}")
        result[key] = row
    return result


def select():
    descriptors = {}
    for member in read(DIAG / "placement_01/index.json"):
        if not member["depot"].endswith(".streamingblock"):
            continue
        source = Path(member["matching_descriptor_export"])
        for row in read(source)["Data"]["RootChunk"]["descriptors"]:
            refs = [row["questPrefabNodeRef"]["$value"]] + [v["nodeRef"]["$value"] for v in row["variants"]]
            near = all(row["streamingBox"]["Min"][k]-120 <= v <= row["streamingBox"]["Max"][k]+120
                       for k, v in zip("XYZ", (1821,2249,180)))
            finite = all(row["streamingBox"]["Max"][k]-row["streamingBox"]["Min"][k] < 2000 for k in "XY")
            named = any(s in r for r in refs for s in ("loc_q114_nomads","q114_pr_no_01","bls_ina_guns_01b","bls_ina_ripdoc_01b","sq027_pr_new_camp","nomad_camp_02"))
            if named or (near and finite):
                descriptors[row["data"]["DepotPath"]["$value"]] = True
    return sorted(descriptors)


if __name__ == "__main__":
    WORK.mkdir(exist_ok=True)
    with (WORK/"sectors.json").open("x", encoding="utf-8") as f:
        json.dump(select(), f, indent=2)
