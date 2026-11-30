"""Read back current gig admission, native parent predicates, map controls and the saved wait locations."""
from collections import Counter, defaultdict
from functools import lru_cache
from pathlib import Path
import json
import re
import struct
import sys

HERE = Path(__file__).resolve().parent
AUDIT = HERE.parent
ROOT = AUDIT.parents[1]
sys.path.insert(0, str(ROOT / "prealpha/phone_support_ph1"))
from model import model, read, sha, walk

STAGE = ROOT / "prealpha/kerry_front_door_20261124_01/work/package_01/package"
COMBINED = "archive/pc/mod/zzzz_PTFR_Combined.archive"
CATALOG = ROOT / "research/gig_restoration/lore_whitelists_v6_3_prophet_exclusion.json"
PLANS = (ROOT / "research/gig_restoration/native_gigs_u9/build_plan.json", ROOT / "research/gigs_u10/native/build_plan_01.json")
HISTORICAL = ROOT / "diagnostics/restored_audit_20261025_02/gigs/coverage_80_01.json"
REG = {r["path"]: r["id"] for r in read(AUDIT / "registrations.json")["registrations"]}
GRAPHS = {r["depot"]: r for r in read(AUDIT / "graph_index.json")["registrations"]}
SAVE = read(AUDIT / "save.json")
FACTS = SAVE["facts"]
SAVED_ROOTS = {r["id"]: r["serialized_states"] for r in SAVE["roots"]}
SAVED_JOURNALS = read(AUDIT / "work/stores.json")["journal_values"]
SOURCE = {r["depot"]: r["sha256"] for r in read(AUDIT / "providers.json")["rows"] if r["provider"] == COMBINED}
PROVIDERS = defaultdict(list)
for row in read(HERE / "stock_providers.json"):
    PROVIDERS[row["depot"]].append(row)


def put(name, content):
    (HERE / name).write_text(json.dumps(content, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


@lru_cache(maxsize=16)
def get_model(path):
    return model(path)


def current(depot):
    return get_model(HERE / "work/phases" / (depot + ".json"))


def cooked(row):
    raw = HERE / row["file"]
    assert sha(raw) == row["sha256"] and sha(Path(str(raw) + ".json")) == row["export_sha256"]
    return Path(str(raw) + ".json")


def catalog(row):
    data = read(cooked(row))["Data"]["RootChunk"]
    handles = {v["HandleId"]: v["Data"] for v in walk(data) if "HandleId" in v and "Data" in v}
    paths = {}
    def visit(ref, parts):
        v = ref.get("Data", handles.get(ref.get("HandleRefId"), ref))
        here = parts + [v["id"]] if v.get("id") else parts
        paths["/".join(here)] = v.get("$type")
        for child in v.get("entries", []):
            visit(child, here)
    visit(data["entry"], [])
    return paths


def function(source, name):
    found = re.search(r"func\s+" + name + r"\([^)]*\)[^{]*\{", source)
    depth = 1
    for at in range(found.end(), len(source)):
        depth += (source[at] == "{") - (source[at] == "}")
        if not depth:
            return source[found.end():at]
    raise ValueError(name)


def journal_hash(path):
    # Seeded game journal Murmur3, checked against the independent WolvenKit root projection.
    data = path.encode("utf-8")
    mask = 0xffffffff
    def rot(x, n):
        return ((x << n) | (x >> (32-n))) & mask
    h = 0x5eedba5e
    trim = len(data) - len(data) % 4
    for word, in struct.iter_unpack("<I", data[:trim]):
        h ^= rot((word * 0xcc9e2d51) & mask, 15) * 0x1b873593 & mask
        h = (rot(h, 13) * 5 + 0xe6546b64) & mask
    if trim < len(data):
        h ^= rot((int.from_bytes(data[trim:], "little") * 0xcc9e2d51) & mask, 15) * 0x1b873593 & mask
    h ^= len(data)
    h = ((h ^ (h >> 16)) * 0x85ebca6b) & mask
    h = ((h ^ (h >> 13)) * 0xc2b2ae35) & mask
    return str(h ^ (h >> 16))


def array(src, name, index, batch):
    if batch == "U9":
        return json.loads(re.search(rf"if i=={index} \{{ return (\[.*?\]);", function(src, name))[1])
    return json.loads(re.search(r"return (\[.*?\]);", function(src, name + str(index)))[1])


def squashed(node):
    return {k: v for k, v in node.items() if k != "phaseGraph"}


def criteria(node):
    return [dict(fact=w["factName"], op=w.get("comparisonType"), value=w["value"])
            for w in walk(squashed(node)) if isinstance(w.get("factName"), str) and "comparisonType" in w and "value" in w]


def check_native(job, private):
    binding = job["parent"]["binding"]
    gp = binding["graph"]
    selected = {gp: job["parent"]["ancestors"]}
    selected.update({r["path"]: r["nodes"] for r in job["parent"]["nested"]})
    source = binding["parent"]
    controls, diffs, missing_edges = [], [], set()
    edge_groups = [(gp, job["parent"]["edges"])] + [(r["path"],r["edges"]) for r in job["parent"]["nested"]]
    for provider in PROVIDERS[source]:
        stock = get_model(cooked(provider))
        for graph, nodes in selected.items():
            for original in nodes:
                if original["$type"] not in ("questPauseConditionNodeDefinition", "questConditionNodeDefinition", "questJournalNodeDefinition",
                                            "questXorNodeDefinition", "questAndNodeDefinition", "questOrNodeDefinition"):
                    continue
                index = original["id"]
                before = squashed(stock[graph]["nodes"][index])
                now = squashed(private.get(graph, {}).get("nodes", {}).get(index, {}))
                method = "condition" if "condition" in before else "type"
                if before != now:
                    diffs.append(dict(provider=provider["provider"], graph=graph, node=index,
                                      original=before.get(method), current=now.get(method)))
                controls.append((graph, index))
        for graph, edges in edge_groups:
            native = set(stock[graph]["edges"])
            live = private.get(graph, {}).get("edges", [])
            for a, sock, b, port in edges:
                if (a,sock,b,port) not in native:
                    continue
                # Permit newly inserted private wrapper nodes between the original sockets.
                stack = [(v, pin) for n, out, v, pin in live if n == a and out == sock]
                seen = set()
                while stack:
                    node, incoming = stack.pop()
                    if (node, incoming) == (b, port):
                        break
                    if node in seen or node < 64000:
                        continue
                    seen.add(node)
                    stack.extend((v,pin) for n,_,v,pin in live if n==node)
                else:
                    missing_edges.add((graph,a,sock,b,port))
    assert PROVIDERS[source]
    return dict(parent=source, graph=gp, compared_predicate_marker_and_join_nodes=len(set(controls)), differences=diffs,
                selected_native_edge_exceptions=sorted(missing_edges))


def flatten_own(model):
    return [(graph, i, squashed(node)) for graph, group in model.items() for i, node in group["nodes"].items()]


def main():
    selected = {r["id"] for r in read(CATALOG)["decision_registry"] if r["decision"] == "INCLUDE" and r["category"] == "gigs"}
    old = {r["id"]: r for r in read(HISTORICAL)}
    index = {r["depot"]: r for r in read(HERE / "gig_phase_manifest.json")}
    for dep, row in index.items():
        assert row["sha256"] == SOURCE[dep] and sha(HERE / "work/phases" / (dep + ".json")) == row["export_sha256"]
    scripts = {}
    game = Path(read(ROOT / "prealpha/kerry_front_door_20261124_01/installed_manifest.json")["game_root"])
    for name, script in (("U9", "PTFR_ActivityStateR3"), ("U10", "PTFR_GigsU10")):
        rel = Path("r6/scripts/PTFR_Consolidated/" + script + ".reds")
        assert sha(STAGE / rel) == sha(game / rel)
        scripts[name] = (STAGE / rel).read_text("utf-8-sig")
    catalogs = {k: [catalog(p) for p in v] for k, v in PROVIDERS.items() if k.endswith(".journal")}
    tiers = defaultdict(list)
    for depot in index:
        if not re.search(r"\\[a-z]{3}_tier\d+_native", depot):
            continue
        all_nodes = flatten_own(current(depot))
        tests = [f for _, _, n in all_nodes for f in criteria(n)]
        for _, i, n in all_nodes:
            fact = n.get("type", {}).get("factName") if isinstance(n.get("type"), dict) else None
            if fact and "_tier_" in fact and i < 64000:
                tiers[fact].append(dict(depot=depot, writer=i, threshold=[f for f in tests if f["fact"].endswith("_sts_counter")],
                                        request=[f["fact"] for f in tests if f["fact"].endswith("_TierRequest")]))
    output = []
    for batch, path in zip(("U9", "U10"), PLANS):
        plan = read(path)
        table = scripts[batch].split("abstract class " + ("NativeGigDataU9" if batch == "U9" else "GigDataU10"))[1]
        ids = re.findall(r'"(sts_[^"]+)"', function(table, "IDs" if batch == "U9" else "ID"))
        for job in plan.get("jobs", plan.get("owners")):
            id = job["id"]
            i = ids.index(id)
            rel = old[id]["entry"]
            g = current(rel)
            par = job["parent"]["binding"]
            main_node = par["node"]
            group = g[par["graph"]]
            target = group["nodes"][main_node]["phaseResource"]["DepotPath"]["$value"]
            bind = [e for e in group["edges"] if e[2] == main_node and e[3] != "CutDestination"]
            expected = job["parent"].get("child_input") or par["incoming"][0][-1]
            assert expected in [e[-1] for e in bind]
            ports = {}
            for prov in PROVIDERS[target]:
                data = read(cooked(prov))["Data"]["RootChunk"]["graph"]["Data"]["nodes"]
                ports[prov["provider"]] = [n["Data"]["socketName"]["$value"] for n in data
                                           if "Data" in n and n["Data"]["$type"] == "questInputNodeDefinition"]
            assert ports and all(expected in socket for socket in ports.values()), (id, expected, ports)
            paths = dict(zip(array(table, "Paths", i, batch), array(table, "Classes", i, batch), strict=True))
            root = next(iter(paths))
            poi = ("ep1/" if root.startswith("ep1/") else "") + "points_of_interest/street_stories/" + id
            paths[poi] = "gameJournalPointOfInterestMappin"
            assert SAVED_JOURNALS.get(journal_hash(root)) == SAVED_ROOTS[id], id
            observed_journals = {p:SAVED_JOURNALS[journal_hash(p)] for p in paths if journal_hash(p) in SAVED_JOURNALS}
            journal = ("ep1" if root.startswith("ep1/") else "base") + r"\journal\cooked_journal.journal"
            mismatches = sorted({p for cat in catalogs[journal] for p, cls in paths.items() if cat.get(p) != cls})
            nodes = flatten_own(g)
            tag = "PTFR" + batch + "_" + id
            live = {k[len(tag)+1:]: v for k,v in FACTS.items() if k.startswith(tag + "_")}
            wanted = array(table, "Facts" if batch=="U9" else "FactNames", i, batch)
            tier_tests = [dict(graph=graph,node=i,**f) for graph,i,n in nodes for f in criteria(n) if "_tier_" in f["fact"] or f["fact"]=="PTFRU9_EP1Tier3_Ready"]
            geos = sorted({z["$value"] for _, _, n in nodes for z in walk(n.get("condition", {}))
                           if z.get("$type") == "NodeRef" and z.get("$storage") == "string"})
            maprows = []
            for dep in index:
                if not re.search(r"\\"+id+r"_map\d", dep):
                    continue
                ordinal = int(re.search(r"_map(\d+)", dep)[1])
                recipe = [r for r in plan["maps"] if r["id"] == id][ordinal]
                origin = recipe["raw"].split("/raw/")[-1].replace("/", "\\")
                mapnodes = flatten_own(current(dep))
                actual = [(graph,i,z["realPath"],n["type"].get("phase")) for graph,i,n in mapnodes for z in walk(n)
                          if z.get("$type")=="gameJournalPath" and n.get("$type")=="questJournalNodeDefinition"]
                differences = []
                for provider in PROVIDERS[origin]:
                    native = get_model(cooked(provider))[recipe["graph"]]["nodes"]
                    for _, n, current_node in mapnodes:
                        if n not in recipe["ids"] or n >= 64000 or current_node["$type"] == "questInputNodeDefinition":
                            continue
                        if squashed(native[n]) != current_node:
                            differences.append(n)
                maprows.append(dict(depot=dep, registration=REG.get(dep), writes=actual,native_fixer=origin,
                                    fixer_graph=recipe["graph"],matched_provider_count=len(PROVIDERS[origin]),changed_native_nodes=differences,
                                    conditions=[f for _,i,n in mapnodes if i<64000 for f in criteria(n)]))
            assert len(maprows) == old[id]["map_branches"] and all(m["registration"] for m in maprows)
            checks = check_native(job, g)
            output.append(dict(id=id,title=job["title"],batch=batch,index=i,entry=rel,sha256=SOURCE[rel],registration=REG[rel],
                               native_parent_comparison=checks, main=target,main_node=main_node,entry_edges=bind,expected_main_input=expected,
                               verified_input_by_provider=ports, guard_journal_paths_including_poi=len(paths),journal_provider_mismatches=mismatches,
                               tier_predicates=tier_tests, private_district_tier_producers={v["fact"]:tiers[v["fact"]] for v in tier_tests if tiers[v["fact"]]},
                               location_refs=geos, map_phases=maprows, saved_root=SAVED_ROOTS[id],saved_receipts=live,saved_guard_journals=observed_journals,
                               saved_nonzero_guard_fields={k: FACTS[k] for k in wanted if FACTS.get(k)},
                               saved_entry_handlers=GRAPHS[rel]["saved_handlers"],
                               minimum_entry_behavior=checks["differences"] and "native node differences require interpretation" or "matched selected native entry predicate and marker nodes",
                               gameplay_status="unobserved by this audit"))
    assert len(output)==len(selected)==80 and {r["id"] for r in output}==selected
    put("entries.json",output)
    put("tiers.json",dict(tiers))
    print("Rows",len(output),"with predicate differences",[(r["id"],len(r["native_parent_comparison"]["differences"])) for r in output if r["native_parent_comparison"]["differences"]])
    print("Journal mismatches",[(r["id"],r["journal_provider_mismatches"]) for r in output if r["journal_provider_mismatches"]])


if __name__ == "__main__":
    main()
