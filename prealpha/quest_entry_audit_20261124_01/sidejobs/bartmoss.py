"""Bind the displayed phone filter, guarded contact update and saved listeners."""
import json
import re
from prepare import GAME, HERE, ROOT, WORK, read, sha, write

source=GAME/"r6/scripts/PTFR_Consolidated/PTFR_SideJobsS29.reds"
code=source.read_text(encoding="utf-8-sig")
def column(name):
    return json.loads(re.search(r"func "+name+r"2\(\).*?return (\[[^\n;]*\])",code)[1])

def index(node,prefix,found):
    path="/".join(filter(None,[prefix,node.get("id","")]))
    if "/mq018_writer" in path or "bartmoss" in path:
        found[path]=node
    for child in node.get("entries",[]):
        if "Data" in child:index(child["Data"],path,found)

def main():
    probe=read(WORK/"bartmoss.json")
    snapshots=read(HERE.parent/"save.json")
    required=dict(zip(column("Paths"),column("Classes"),strict=True))
    assert len(required)==143 and column("StatesA")==column("StatesB")==[1]*143
    assert column("ItemNames")==column("VehicleNames")==[]
    records=[]
    src=ROOT/"research/sidejobs_s28/journal_variants_05/extraction.json"
    for row in read(src)["variants"]:
        prov,=[r for r in probe["journals"] if r["depot"]==row["depot"] and r["archive"]==row["archive"]]
        assert prov["sha256"]==sha(ROOT/row["raw"])==row["sha256"] and sha(ROOT/row["json"])==row["json_sha256"]
        root=read(ROOT/row["json"])["Data"]["RootChunk"]["entry"]["Data"]
        found={}
        index(root,"",found)
        for p,c in required.items():assert found[p]["$type"]==c
        contact=found["contacts/bartmoss"]
        assert (contact["type"],contact["isCallableDefault"],contact["journalEntryOverrideDataList"])==("Texter",0,[])
        records.append(dict(archive=row["archive"],sha256=row["sha256"],json_sha256=row["json_sha256"],contact_type="Texter",
                            callable_default=False,entry_overrides=0,mq018_path_and_class_matches=len(required)))
    assert len(records)==2
    ep=next(r for r in probe["journals"] if r["depot"].startswith("ep1"))
    path=src.parent/"ep1_2_gamedata/raw"/ep["depot"]
    assert sha(path)==ep["sha256"]
    found={}
    index(read(src.parent/"ep1_2_gamedata/json"/(ep["depot"]+".json"))["Data"]["RootChunk"]["entry"]["Data"],"",found)
    assert "contacts/bartmoss" not in found
    jstates={r["path"]:r["state"] for r in probe["paths"]}
    assert all(jstates[p] is None for p in required)
    messages={k:v for k,v in jstates.items() if k not in required}
    assert messages.pop("contacts/bartmoss")==[1] and len(messages)==6 and all(v==[2] for v in messages.values())
    checks={}
    for n,lo,hi in zip(column("FactNames"),column("FactMin"),column("FactMax"),strict=True):
        actual=snapshots["facts"].get(n)
        if n in ("mq018_started","mq018_active"):lo=hi=1
        checks[n]=dict(saved=actual,required=[lo,hi])
        assert lo <= (actual or 0) <= hi
    eight=["mq018_web_bartmosscollective_visited","mq018_debug","mq018_call_nancy_chicken","ep1_standalone",
           "q001_done","q003_done","q005_done","q101_done","q110_done"]
    old={n:snapshots["facts"].get(n) for n in eight}
    assert all(not old[n] for n in eight[:4]) and all(old[n]>0 for n in eight[4:])
    compiled=ROOT/"prealpha/kerry_front_door_20261124_01/work/compile_01"
    proof=read(compiled/"assessment.json")
    assert proof["source_after"][source.relative_to(GAME).as_posix()]==sha(source)
    image=(compiled/"compiled.script").read_text(encoding="utf-8-sig")
    method=lambda n: re.search(r"^  [^\n]*?func "+n+r"\([^\n]*\{\n([\s\S]*?)^  \}",image,re.M)[1]
    ui=method("GetSimpleContactDataArray")
    update=method("RestoreMQ018MessageContact")
    for token in ("context.stateFilter.active = true", "GetContacts(", "AddContactData("):assert token in ui
    for token in ("gameContactType.Texter","IsCallable(","this.Read(2).valid","ChangeEntryState(","JournalNotifyOption.DoNotNotify"):
        assert token in update
    assert "native const func IsCallable(journalManager: ref<IJournalManager>)" in image
    write(HERE/"bartmoss_contact.json",dict(save_sha256=snapshots["sha256"],provider_check_sha256=sha(WORK/"bartmoss.json"),
        contact_providers=records,ep1_catalogue_no_contact=ep["sha256"],active_only_filter=True,status_setter="native",
        runtime_callability="native",compiled_readback=sha(compiled/"compiled.script"),source_sha256=sha(source),
        persistent_parent_state=1,active_thread_and_messages=messages,unserialized_required_quest_paths=143,
        saved_sample_fact_checks=checks,additional_history_checks=old,limits="Absent fact rows were screened using zero as the gameplay default. Unserialized journal states, settled player safety, dynamic callability, mutation and actual menu display require runtime evidence."))

if __name__=="__main__":
    main()
