"""Follow the packed connections through an interrupted handoff. Native phase output is supplied explicitly."""
from collections import Counter, defaultdict
from copy import deepcopy

from verify_quest import HERE, INFO, KEYPAD, PREFIX, QA, REVIEW, matches, model, read, sha, walk, write


def check_sockets(file):
    doc=read(file)
    handles={h["HandleId"]:h["Data"] for h in walk(doc) if "HandleId" in h and "Data" in h}
    def key(h):
        return h.get("HandleId",h.get("HandleRefId"))
    memberships=defaultdict(list)
    for socket_id,socket in handles.items():
        if socket.get("$type")=="questSocketDefinition":
            for edge in socket["connections"]:
                memberships[key(edge)].append(socket_id)
    edges={k:v for k,v in handles.items() if v.get("$type")=="graphGraphConnectionDefinition"}
    assert edges.keys()==memberships.keys()
    for eid,edge in edges.items():
        src,dst=key(edge["source"]),key(edge["destination"])
        assert Counter(memberships[eid])==Counter((src,dst))
        assert handles[src]["type"]=="Output" and handles[dst]["type"]=="Input"
    return len(edges)


def run():
    boot=REVIEW/"packed_voodoo_boot.questphase.json"
    remote=REVIEW/"packed_voodoo_stash_remote.questphase.json"
    counts={p.name:check_sockets(p) for p in (boot,remote)}
    graph=model(boot)["root"]
    nodes=graph["nodes"]
    edges={(f,s):t for f,s,t,_ in graph["edges"]}
    assert len(edges)==len(graph["edges"])
    guards=nodes[2]["condition"]
    initial={n["factName"]:n["value"] for n in walk(guards) if n.get("comparisonType")=="Equal"}
    journal={n["path"]["realPath"]:"Inactive" for n in walk(guards) if n.get("$type")=="questJournalEntryState_ConditionType"}

    def state(**facts):
        return dict(node=2,facts=initial|facts,writes=[],loaded=False,opened=False)

    def advance(s, *, elapsed=False, phase_return=False):
        for _ in range(18):
            at=s["node"]
            if at is None:
                return
            n=nodes[at]
            out="Out"
            match n["$type"]:
                case "questFactsDBManagerNodeDefinition":
                    f=n["type"]["factName"]
                    s["facts"][f]=n["type"]["value"]
                    s["writes"].append(f.removeprefix(PREFIX))
                case "questPauseConditionNodeDefinition" | "questConditionNodeDefinition":
                    c=n["condition"]
                    if c["$type"]=="questTimeCondition":
                        assert c["type"]["tickCount"]==2
                        if not elapsed:
                            return
                        elapsed=False
                    else:
                        passed=matches(c,s["facts"],journal,s["loaded"],s["opened"])
                        if n["$type"]=="questConditionNodeDefinition":
                            out="True" if passed else "False"
                        elif not passed:
                            return
                case "questPhaseNodeDefinition":
                    if not phase_return:
                        return
                    phase_return=False
                    out="Out1"
                case other:
                    raise ValueError(other)
            s["node"]=edges.get((at,out))
        raise AssertionError("Unexpected cycle during synchronous dispatch")

    remote_run=state()
    advance(remote_run)
    assert remote_run["node"]==2 and not remote_run["writes"]
    remote_run["facts"][INFO]=1
    advance(remote_run)
    assert remote_run["node"]==95 and remote_run["writes"]==["Issued"]
    restored=deepcopy(remote_run)
    restored["facts"]["q307_active"]=1
    advance(restored,elapsed=True)
    assert restored["node"]==96 and restored["writes"]==["Issued"]
    restored["facts"]["q307_active"]=0
    advance(restored)
    assert restored["node"]==98 and restored["writes"]==["Issued","Entered"]
    advance(restored,phase_return=True)
    advance(restored,phase_return=True)
    assert restored["node"] is None and restored["writes"]==["Issued","Entered","Finished"]

    for loaded,opened in ((True,True),(False,False)):
        local=state()
        local["loaded"]=True
        advance(local)
        assert local["node"]==89 and local["writes"]==["Issued"]
        saved=deepcopy(local)
        saved.update(loaded=loaded,opened=opened)
        saved["facts"].update({KEYPAD:1,"q307_active":1})
        advance(saved,elapsed=True)
        assert saved["node"]==99 and saved["writes"]==["Issued"]
        saved["facts"]["q307_active"]=0
        advance(saved)
        assert saved["node"]==100 and saved["writes"]==["Issued","Entered"]
        advance(saved,phase_return=True)
        assert saved["writes"]==["Issued","Entered","Finished"]
        replay=state(**saved["facts"])
        advance(replay)
        assert replay["node"]==2 and not replay["writes"]
    result=dict(status="PASS",verification_sha256=sha(QA),checked_edges=counts,
                model_cases=["saved remote two-tick delay and temporary safety loss",
                             "saved local delay and opening the door","saved local delay and unloading the door",
                             "repeat native output and completed-owner reentry"],
                limit="Modeled callback dispatch from serialized edges. The engine supplies journal notifications, world streaming and native phase output.")
    write(HERE/"handoffs.json",result)
    print(f"Verified both endpoints of {sum(counts.values())} connections and saved-stage branch selection.")


if __name__=="__main__":
    run()
