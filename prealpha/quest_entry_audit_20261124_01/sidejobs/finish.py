"""Reconcile the active base-game side-job list with live files and AutoSave-10."""
from collections import Counter
from pathlib import Path
import re

from prepare import BASE, GAME, HERE, HISTORY, REG, ROOT, WORK, read, sha, write


def source_note(old):
    doc=ROOT / old["source_review"]
    assert sha(doc)==old["source_review_sha256"]
    group=read(doc)
    item=next(z for v in group.values() if isinstance(v,list) for z in v if isinstance(z,dict) and z.get("id")==old["id"])
    return item.get("native_producer_and_progression") or item.get("native_entry_assessment") or item.get("native_parent_summary_previous_audit") or item.get("channel_review")


def publish():
    trace=read(WORK/"bound_traces.json")
    save=read(HERE.parent/"save.json")
    history=read(HERE.parent/"history_roots.json")
    assert history["save_sha256"] == save["sha256"]
    active={r["id"]:r for r in save["roots"] if r["decision"]=="INCLUDE"}
    old=read(HISTORY/"coverage_81_01.json")["rows"]
    delegated=lambda i: re.match(r"^(?:wst_ep1|sts_ep1|q30[45]|mq30[56])",i)
    sample=[r for r in old if r["id"] in active and not delegated(r["id"])]
    assert len(sample)==69
    prior_owners={r["id"]:r for r in read(HISTORY/"entry_state/coverage_78_02.json")["rows"]}
    providers=read(WORK/"providers.json")
    pinned={r["path"]:r["sha256"] for r in read(BASE)["core_files"]}
    constants={}
    controllers={}
    for p in (GAME/"r6/scripts/PTFR_Consolidated").glob("PTFR_SideJob*.reds"):
        text=p.read_text(encoding="utf-8-sig")
        assert sha(p)==pinned[p.relative_to(GAME).as_posix()]
        controllers[p.name]=sha(p)
        for cls,body in re.findall(r"class (\w+)\b([^{}]*?\{[\s\S]*?)(?=\n\})",text):
            constants[cls]=(p.name,body)
    rows=[]
    for row in sample:
        i=row["id"]
        orig=prior_owners.get(i)
        if orig:
            owners=orig["owners"][:]
            tables=[dict(cls=v["class"],index=v["index"],tag=v["tag"]) for v in orig["runtime_tables"]]
        else:
            owners=[f"towercontinued\\sidejobs_s30\\entries\\{i}.questphase"]
            tables=[dict(cls="SideJobDataS30",index={"mq006_rollercoaster":0,"mws_se5_07":1,"mws_wat_08_trauma_drama":2}[i],tag="PTFRS30_"+i)]
        if i=="mq007_smartgun":
            owners.append(r"towercontinued\sidejobs_s23\base_a_v2\mq007_resume_boot.questphase")
        for t in tables:
            cls,index,tag=t["cls"],t["index"],t["tag"]
            p,body=constants[cls]
            t["file"]=p
            if index is not None:
                assert f'if i == {index} {{ return "{tag}";' in body, (i,tag)
                fs=re.search(r'func FactNames'+str(index)+r'\(\).*?return (\[[^\n;]*\])',body)
                if fs:
                    import json
                    names=json.loads(fs[1])
                    lo=re.search(r'func FactMin'+str(index)+r'\(\).*?return (\[[^\n;]*\])',body)
                    hi=re.search(r'func FactMax'+str(index)+r'\(\).*?return (\[[^\n;]*\])',body)
                    if lo and hi:
                        t["sample_fact_outside_table"]= [[name,a,b,save["facts"].get(name)] for name,a,b in zip(names,json.loads(lo[1]),json.loads(hi[1]),strict=True)
                                                         if not a <= (save["facts"].get(name) or 0) <= b]
            fields=("Started","OwnerFinished","Fault","Request") if cls=="SideJobPilotS1" else ("Ready","Request","Permit","Issued","Entered","Finished","Fault")
            t["recorded_receipts"]={s:save["facts"][tag+"_"+s] for s in fields if tag+"_"+s in save["facts"]}
        q=active[i]
        matches=[]
        for dp in owners:
            t=trace[dp]
            journal=q["journal_path"]
            path_matches=[(k,site) for k,sites in t["sites"].items() if k==journal or k.startswith(journal+"/") for site in sites]
            markers=[(k,v[0]) for k,v in t["sites"].items() if k.startswith("points_of_interest/") and (i in k or len(owners)==1)]
            matches.append(dict(depot=dp,sha256=t["root_sha256"],connected_journal_sites=len(path_matches),sample_journal_sites=path_matches[:2],
                possible_marker_sites=markers[:2],recursive_graph_resources=len(t["resource_hashes"]),checked_contexts=t["context_count"],
                checked_nodes=t["node_count"],conditional_interfaces=t["boundaries"],saved_handler_count=len(t["saved_handlers"]),
                saved_waits=[dict(path=h["route"],node=h["node"],type=h.get("type"),depot=h.get("depot"),graph=h.get("graph"),condition=h.get("condition")) for h in t["saved_handlers"] if h.get("type")!="questPhaseNodeDefinition"]))
        rows.append(dict(id=i,title=row["title"],entry_channel=row["entry_channel"],prior_native_hook_review=source_note(row),
                         hook_source=row["source_review"],source_row=row["row_index_zero_based"],history_requirement=next(v["selection_requirements"] for v in REGISTRY if v["id"]==i),
                         journal=journal,serialized_root=q["serialized_states"],
                         captured_roots={channel:group["roots"].get(i) for channel,group in history["channels"].items()},
                         controllers=tables,owners=matches))
    # Large compound admission expressions and duplicate family handlers are available in the exact local trace.
    for row in rows:
        for owner in row["owners"]:
            for wait in owner["saved_waits"]:
                if len(str(wait["condition"])) > 720:
                    wait["condition"]={"operator_or_type":next(iter(wait["condition"])),
                                       "details":"work/bound_traces.json / "+owner["depot"]+" / saved_handlers / "+wait["path"]+"/"+str(wait["node"])}
    summary=dict(title="Base-game restored side and minor job entries",count=len(rows),save_sha256=save["sha256"],
                 active_manifest_sha256=sha(BASE),controllers=controllers,archive_count=providers["archive_count"],
                 captured_graph_depots=len({r["depot"] for r in providers["rows"]}),captured_provider_matches=len(providers["rows"]),
                 current_source_trace_sha256=sha(WORK/"bound_traces.json"),provider_readback_sha256=sha(WORK/"providers.json"),
                 root_states=dict(Counter(str(r["serialized_root"]) for r in rows)),
                 rows=rows)
    write(HERE/"entries.json",summary)
    print(len(rows),"rows,",len(set(o["depot"] for r in rows for o in r["owners"])),"distinct owner paths")
    print("Rows lacking indexed quest/child journal sites:",[(r["id"],r["title"]) for r in rows if not any(o["connected_journal_sites"] for o in r["owners"])])
    print("Rows with unbound saves:",[(r["id"],w["path"]) for r in rows for o in r["owners"] for w in o["saved_waits"] if not w["type"]])


if __name__=="__main__":
    REGISTRY=read(REG/"registry_02/registry.json")["records"]
    publish()
