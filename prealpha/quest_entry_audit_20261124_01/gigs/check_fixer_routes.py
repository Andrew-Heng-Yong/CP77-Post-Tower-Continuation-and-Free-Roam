"""Compare current marker routes and tier suppliers to the native fixer graphs."""
from collections import defaultdict
import re
from audit import HERE, PLANS, PROVIDERS, REG, cooked, current, get_model, put, read, squashed, walk


def connects(edges, start, socket, end, input_socket, allowed):
    pending = [(dst, inp) for src, out, dst, inp in edges if src == start and out == socket]
    seen = set()
    while pending:
        node, inp = pending.pop()
        if (node, inp) == (end, input_socket):
            return True
        if node in seen or node not in allowed:
            continue
        seen.add(node)
        pending.extend((dst,pin) for src,_,dst,pin in edges if src == node)
    return False


def check():
    entries = read(HERE/"entries.json")
    index = {r["id"]:r for r in entries}
    mapped, tier_rows, sources, poi_nodes = [], [], [], {}
    for path in PLANS:
        plan = read(path)
        ordinal = defaultdict(int)
        for m in plan["maps"]:
            id = m["id"]
            record, = [r for r in index[id]["map_phases"] if re.search(r"_map"+str(ordinal[id])+r"\D",r["depot"])]
            ordinal[id] += 1
            assert record["matched_provider_count"] and not record["changed_native_nodes"]
            actual = current(record["depot"])["root"]
            edges = m["edges"] + m["rebased_edges"]
            inserts = {n for n in actual["nodes"] if n>=64000}
            missing = [e for e in edges if not connects(actual["edges"],*e,inserts)]
            stock = get_model(cooked(PROVIDERS[record["native_fixer"]][0]))[m["graph"]]
            isolated = []
            for e in missing:
                target = stock["nodes"][e[2]]["type"]["path"]["realPath"]
                assert e[2] not in actual["nodes"] and target.rsplit("/",1)[-1] != id and "/street_stories/" in target
                isolated.append(dict(original_edge=e,other_gig_pin=target))
            reachable = {n for n,body in actual["nodes"].items() if body["$type"]=="questInputNodeDefinition"}
            while True:
                more = {dst for src,_,dst,_ in actual["edges"] if src in reachable} - reachable
                if not more:
                    break
                reachable.update(more)
            own = {node for _,node,path,_ in record["writes"] if path.rsplit("/",1)[-1] == id}
            assert own and own <= reachable
            mapped.append(dict(id=id,depot=record["depot"],source=record["native_fixer"],graph=record["fixer_graph"],
                               tested_edges=len(edges),isolated_foreign_pins=isolated,own_pin_writers_reachable=sorted(own)))
        for t in plan["tiers"]:
            suffix = re.compile(r"\\"+t["region"]+r"_tier"+str(t["threshold"])+r"_native(?:_alias\d+)?\.questphase$")
            registration, = [dep for dep in REG if suffix.search(dep.lower())]
            dep = registration.lower()
            body = current(dep)["root"]
            native = t["raw"].split("/raw/")[-1].replace("/","\\")
            deltas=[]
            for provider in PROVIDERS[native]:
                stock = get_model(cooked(provider))["root"]
                for n in t["ids"]:
                    if squashed(stock["nodes"][n]) != squashed(body["nodes"][n]):
                        deltas.append(n)
            missing = [e for e in t["edges"] if not connects(body["edges"],*e,{n for n in body["nodes"] if n>=64000})]
            assert PROVIDERS[native]
            tier_rows.append(dict(depot=dep,threshold=t["threshold"],source=native,changed_nodes=deltas,unmatched_recipe_edges=missing))
    shared = next(p for p in REG if p.endswith("special_gigs_u9\\ep1_tier3_gate.questphase"))
    helper=current(shared)
    job = next(r for r in entries if r["id"]=="sts_ep1_07")
    official = job["native_parent_comparison"]["parent"]
    for provider in PROVIDERS[official]:
        source=get_model(cooked(provider))["root/50/9"]
        clone=helper["root/50/9"]
        assert source==clone
    for r in entries:
        marker_writers=[]
        for graph, body in current(r["entry"]).items():
            for i,n in body["nodes"].items():
                if n["$type"]!="questJournalNodeDefinition":
                    continue
                matching=[v for v in walk(squashed(n)) if v.get("className",{}).get("$value")=="gameJournalPointOfInterestMappin"
                          and v.get("realPath","").rsplit("/",1)[-1]==r["id"]]
                if matching:
                    marker_writers += [dict(graph=graph,node=i,path=v["realPath"]) for v in matching
                                       if any(dst==i and pin=="Active" for _,_,dst,pin in body["edges"])]
        assert marker_writers, r["id"]
        poi_nodes[r["id"]]=marker_writers
        if r["batch"] == "U10":
            entry=current(r["entry"])["root"]
            node=entry["nodes"][65007]["type"]
            assert (65003,"Out",65007,"In") in entry["edges"] and node["factName"] == "PTFRU9_"+r["id"].split("_")[1]+"_TierRequest" and node["value"]==1
            sources.append(r["id"])
    assert len(tier_rows)==25 and len(mapped)==105 and len(sources)==8
    put("fixer_checks.json",dict(map_branches=mapped,tiers=tier_rows,ep1_tier3=dict(depot=shared,graph="root/50/9",native_donor=official,
          nodes=len(clone["nodes"]),edges=len(clone["edges"]),exact=True),u10_region_request_writers=sources,
          entry_poi_active_nodes=poi_nodes))
    print("Isolated foreign-pin edges",sum(len(v["isolated_foreign_pins"]) for v in mapped))
    print("Tier node or edge exceptions",[v for v in tier_rows if v["changed_nodes"] or v["unmatched_recipe_edges"]])


if __name__ == "__main__":
    check()
