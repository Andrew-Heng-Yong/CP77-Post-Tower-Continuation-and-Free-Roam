"""Trace current phase and scene calls from the input named by each caller."""
from collections import defaultdict
from functools import lru_cache
import binascii
import sys

from prepare import BASE, GAME, HERE, REG, WORK, XL, db, read, sha, write
sys.path.append(str(REG))
from model import normalize, value, walk
from trace_entries import Tracer


class Installed(Tracer):
    def __init__(self, con, providers):
        super().__init__(con)
        self.changed = {}
        self.hashes = {}
        groups = defaultdict(list)
        for p in providers:
            groups[p["depot"]].append(p)
        for depot, matches in groups.items():
            mod = [r for r in matches if r["provider"].endswith("zzzz_PTFR_Combined.archive")]
            provider, = mod or matches
            rid = self.winners.get(depot)
            if rid is None:
                # Legacy RD1 is separately verified as retired.
                assert depot.endswith("mq007_delivery_boot.questphase")
                continue
            old = self.resources[rid]
            self.hashes[rid] = provider["sha256"]
            if old["sha256"] != provider["sha256"]:
                assert provider["new_export"], (depot, old, provider)
                normalized = normalize(read(WORK / provider["new_export"]))
                for g in normalized["graphs"]:
                    n = {x["id"]:x for x in g["nodes"]}
                    entries = defaultdict(list)
                    if g["kind"] == "quest":
                        for node in n.values():
                            if node["type"] in ("questStartNodeDefinition", "questInputNodeDefinition"):
                                entries[str(value(node["parameters"].get("socketName","")))].append(node["id"])
                    else:
                        for k in normalized["support"]["entryPoints"]:
                            entries[str(value(k["name"]))].append(value(k["nodeId"]))
                    keys = ("source","source_socket","source_type","destination","destination_socket","destination_type")
                    edges = [dict(zip(keys, e, strict=True)) for e in g["edges"]]
                    self.changed[rid, g["path"]] = dict(nodes=n, entries=entries, kind=g["kind"], edges=edges)

    @lru_cache(maxsize=256)
    def graph(self, rid, path):
        if rid in self.hashes and self.hashes[rid] != self.resources[rid]["sha256"]:
            return self.changed.get((rid,path))
        return super().graph(rid,path)


def condensed(condition):
    if isinstance(condition, list):
        return [condensed(c) for c in condition]
    if not isinstance(condition, dict):
        return condition
    if "$value" in condition:
        return condition["$value"]
    if condition.get("$type") == "questLogicalCondition":
        return {condition["operation"]: condensed(condition["conditions"])}
    if set(condition) == {"$type","type"} and isinstance(condition["type"],dict):
        return condensed(condition["type"])
    if condition.get("$type") == "questVarComparison_ConditionType":
        return [condition["factName"], condition["comparisonType"], condition["value"]]
    if condition.get("$type") == "gameJournalPath":
        return condition.get("realPath")
    return {k:condensed(v) for k,v in condition.items() if k not in ("sockets","id")}


def saved_handlers(tr, handlers, depot):
    prefix = "1/" + str(binascii.crc_hqx((depot + ":1").encode(), 65535))
    out = []
    for h in handlers:
        if h["route"] != prefix and not h["route"].startswith(prefix + "/"):
            continue
        rid=tr.winners[depot]
        path="root"
        for component in h["route"].split("/")[2:]:
            graph=tr.graph(rid,path)
            node=graph["nodes"].get(int(component)) if graph else None
            if not node or node["type"]!="questPhaseNodeDefinition":
                rid=None
                break
            target=value((node["parameters"].get("phaseResource") or {}).get("DepotPath",""))
            if str(target).lower() not in ("", "0", "none"):
                rid=tr.winners.get(str(target).lower())
                path="root"
                if not rid:break
            else:
                path+="/"+component
        graph=tr.graph(rid,path) if rid else None
        node=graph["nodes"].get(h["node"]) if graph else None
        result=dict(route=h["route"], node=h["node"], bound=bool(node))
        if node:
            p=node["parameters"]
            result.update(depot=tr.resources[rid]["depot"], graph=path, type=node["type"])
            if "condition" in p:result["condition"]=condensed(p["condition"])
        out.append(result)
    return out


def trace():
    registry=db(REG/"registry_02/registry.sqlite3")
    proof=read(REG/"registry_02/manifest.json")
    assert sha(REG/"registry_02/registry.sqlite3")==proof["files"]["registry.sqlite3"]
    plan=read(WORK/"plan.json")
    providers=read(WORK/"providers.json")
    tr=Installed(registry,providers["rows"])
    handlers=read(HERE.parent/"work/stores.json")["handlers"]
    registered=XL.read_text(encoding="utf-8-sig")
    results={}
    for depot in plan["roots"]:
        rid=tr.winners[depot]
        binding="    - path: "+depot+"\n      parent: ep1\\quest\\ep1.quest\n      input:\n        node: [1]\n        socket: Out"
        assert registered.count(binding)==1,depot
        contexts,reached,links,limits=tr.trace(depot)
        assert all(r in tr.hashes for r,_,_ in contexts), (depot,[(tr.resources[r]["depot"],g,i) for r,g,i in contexts if r not in tr.hashes])
        sites=defaultdict(list)
        roots=[]
        journal_classes={"gameJournalQuest","gameJournalQuestPhase","gameJournalQuestObjective",
                         "gameJournalPointOfInterestMappin","gameJournalPhoneMessage","gameJournalPhoneMessageChoiceEntry"}
        # The helper walks both successors of conditions; execution in a save still depends on their truth.
        for r,g,entry in sorted(contexts):
            graph=tr.graph(r,g)
            if not graph or entry not in graph["entries"]:continue
            for n in graph["nodes"].values():
                if (r,g,n["id"]) not in reached:continue
                p=n["parameters"]
                if r==rid and g=="root" and "condition" in p:
                    roots.append(dict(node=n["id"],type=n["type"],condition=condensed(p["condition"])))
                if n["type"] not in ("questJournalNodeDefinition","questMapPinManagerNodeDefinition","scnQuestNode"):continue
                for x in walk(p):
                    if x.get("$type")!="gameJournalPath" or value(x.get("className",{})) not in journal_classes:continue
                    path=x.get("realPath","")
                    site=[tr.resources[r]["depot"],g,n["id"],value(x["className"])]
                    if path and site not in sites[path]:sites[path].append(site)
        results[depot]=dict(root_sha256=tr.hashes[rid],resource_hashes={tr.resources[r]["depot"]:tr.hashes[r] for r,_,_ in sorted(contexts)},
            context_count=len(contexts),node_count=len(reached),boundaries=limits,root_conditions=roots,
            sites=dict(sites),saved_handlers=saved_handlers(tr,handlers,depot))
    write(WORK/"bound_traces.json",results)
    print(len(results),"registered roots",len({r for z in results.values() for r in z["resource_hashes"]}),"current traced resources")


if __name__=="__main__":
    trace()
