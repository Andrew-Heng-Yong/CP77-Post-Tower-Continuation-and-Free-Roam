"""Check the two packed phase graphs and exercise the entry boundaries on explicit states."""
from copy import deepcopy
from itertools import product
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent / "phone_support_ph1"), str(HERE.parent / "misty_rooftop_seat_20261117_01")]
from model import model, walk
from build import ARCHIVE, GAME, XL, plain, read, row, safe, sha, write

BASE = HERE.parent / "kerry_front_door_20261124_01/installed_manifest.json"
BASE_SHA = "5D1BC5CE517A7810310BF7FC8C7FC064F98BFC0852ECAF73B14D0B3CA6FF451E"
PACK = HERE / "work/package_03"
PACKAGE = PACK / "package"
REVIEW = PACK / "review"
QA = HERE / "verification.json"
HISTORY = HERE.parent / "voodoo_treasure_20261106_01"
AUDIT = HERE.parent / "quest_entry_audit_20261124_01"
BOOT = r"towercontinued\sidejobs_s23\ep1\voodoo_boot.questphase"
REMOTE = r"towercontinued\sidejobs_s23\ep1\voodoo_stash_remote.questphase"
NATIVE = r"ep1\quest\main_quests\q304\phases\q304_slider_stash.questphase"
PREFIX = "PTFRS23_VOODOO_"
INFO = "q304_05_slider_stash_info_downloaded"
KEYPAD = "941229"


def require(test, detail):
    if not test:
        raise ValueError(detail)


def assertions(old, new, native, remote):
    original, changed = old["root"], new["root"]
    a, b = original["nodes"], changed["nodes"]
    assert new.keys() == old.keys() and new["root/100"] == old["root/100"]
    assert b.keys() - a.keys() == set(range(93, 100)) and a.keys() <= b.keys()
    assert all(a[k] == b[k] for k in a if k not in (2, 3, 90))
    for k in (2, 3, 90):
        assert {f:v for f,v in a[k].items() if f != "condition"} == {f:v for f,v in b[k].items() if f != "condition"}
    assert set(original["edges"]) - set(changed["edges"]) == {(3,"False",2,"In"), (90,"False",91,"In")}
    assert set(changed["edges"]) - set(original["edges"]) == {
        (3,"False",93,"In"), (93,"False",2,"In"), (93,"True",94,"In"), (94,"Out",95,"In"), (95,"Out",96,"In"),
        (96,"Out",97,"In"), (97,"Out",98,"In1"), (98,"Out1",101,"In"), (90,"False",99,"In"), (99,"Out",90,"In")}
    c = lambda n, i: n[i]["condition"]
    donor = native["root"]["nodes"]
    assert remote.keys() == native.keys() and remote["root"]["edges"] == native["root"]["edges"]
    rebuilt = deepcopy(remote)
    only_change = rebuilt["root"]["nodes"][2]["condition"]
    assert only_change["operation"] == "AND"
    assert only_change["conditions"] == [c(donor, 2), {"$type":"questLogicalCondition","operation":"NOR","conditions":[c(donor,3)]}]
    rebuilt["root"]["nodes"][2]["condition"] = c(donor, 2)
    assert rebuilt == native
    assert c(a,2) == c(a,3) and c(b,95) == c(a,89)
    assert c(b,99) == c(b,90)
    for new_id, old_id in [(94,4),(97,92)]:
        assert b[new_id] == dict(a[old_id],id=new_id)
    assert b[98]["phaseResource"]["DepotPath"]["$value"] == REMOTE and b[98]["phaseInstancePrefabs"] == []
    assert new["root/100"]["nodes"][4]["phaseResource"]["DepotPath"]["$value"] == NATIVE

    # All four journal checks, all native common facts and the S23 permit survive.
    old_fresh = c(a,3)["conditions"]
    old_late = c(a,90)["conditions"]
    before_physical = old_fresh[:-2]
    after_issue = old_late[:-2]
    assert old_fresh[-2:] == old_late[-2:] == only_change["conditions"]
    assert c(b,3)["conditions"][:-2] == old_fresh
    extra = c(b,3)["conditions"][-2:]
    assert [(x["type"]["factName"],x["type"]["comparisonType"],x["type"]["value"]) for x in extra] == [
        (PREFIX+"Entered","Equal",0),(KEYPAD,"Equal",0)]
    away = dict(c(donor,2), inverted=1)
    remote_entry = {"$type":"questLogicalCondition","operation":"AND","conditions":[c(donor,14),away]}
    assert c(b,2)["conditions"] == before_physical + extra + [
        {"$type":"questLogicalCondition","operation":"OR","conditions":[only_change,remote_entry]}]
    assert c(b,93)["conditions"] == before_physical + extra + [remote_entry]
    assert c(b,90)["conditions"] == after_issue + [extra[0]]
    assert c(b,96)["conditions"] == after_issue + [extra[0],c(donor,14)]
    assert all(c(b,i)["operation"] == "AND" for i in (2,3,90,93,96,99))
    assert all(n["type"]["factName"].startswith(PREFIX) for n in b.values() if n["$type"]=="questFactsDBManagerNodeDefinition")
    loot = [(v["itemTDBID"]["$value"],v["quantity"]) for v in walk(donor[22]) if "itemTDBID" in v and "quantity" in v]
    assert loot == [("Items.money",8000),("Items.q304_slider_stash_shard",1),("Items.Preset_Lexington_Rook",1)]
    return loot


def matches(c, facts, journal, loaded, opened):
    match c["$type"]:
        case "questLogicalCondition":
            values = [matches(ch,facts,journal,loaded,opened) for ch in c["conditions"]]
            return {"AND":all(values),"OR":any(values),"NOR":not any(values)}[c["operation"]]
        case "questFactsDBCondition":
            op = c["type"]
            actual = facts.get(op["factName"],0)
            return {"Equal":actual == op["value"],"GreaterOrEqual":actual >= op["value"]}[op["comparisonType"]]
        case "questJournalCondition":
            js = c["type"]
            return journal[js["path"]["realPath"]] == js["state"]
        case "questNodeLoadingCondition":
            return loaded != bool(c["inverted"])
        case "questObjectCondition":
            assert c["type"]["deviceConditionFunction"]["$value"] == "IsOpen"
            return loaded and opened
        case _:
            raise ValueError(c["$type"])


def fixtures(old, new, native, remote):
    b, a = new["root"]["nodes"], old["root"]["nodes"]
    conditions = a[3]["condition"]
    defaults = {n["factName"]:n["value"] for n in walk(conditions) if "factName" in n}
    journal = {n["path"]["realPath"]:"Inactive" for n in walk(conditions) if n.get("$type")=="questJournalEntryState_ConditionType"}
    assert len(journal)==4 and defaults[PREFIX+"Permit"]==1 and defaults[PREFIX+"Issued"]==0
    def test(node, changes=None, *, loaded=False, opened=False, states=None):
        return matches(node["condition"], defaults | (changes or {}), journal | (states or {}), loaded, opened)
    def admission(changes, loaded, opened, states=None):
        if not test(b[2],changes,loaded=loaded,opened=opened,states=states):
            return "wait"
        if test(b[3],changes,loaded=loaded,opened=opened,states=states):
            return "local"
        return "remote" if test(b[93],changes,loaded=loaded,opened=opened,states=states) else "wait"

    count=0
    for info, loaded, opened, prior_code, issued, entered, finished, fault, permit in product((0,1),repeat=9):
        facts = {INFO:info,KEYPAD:prior_code,PREFIX+"Issued":issued,PREFIX+"Entered":entered,
                 PREFIX+"Finished":finished,PREFIX+"Fault":fault,PREFIX+"Permit":permit}
        expected = "wait"
        if not any((prior_code,issued,entered,finished,fault)) and permit:
            expected = "local" if loaded and not opened else ("remote" if info and not loaded else "wait")
        assert admission(facts,loaded,opened) == expected
        count+=1
    for route in journal:
        for state in ("Active","Succeeded","Failed"):
            for loaded in (False, True):
                assert admission({INFO:1},loaded,False,{route:state})=="wait"
                assert not test(b[96],{INFO:1,PREFIX+"Issued":1},states={route:state})
                count+=1
    for name,value in defaults.items():
        assert admission({name:1-value,INFO:1},False,False)=="wait"
        count+=1

    # Both things the audit reproduced in the predecessor, then the same events on the successor.
    assert not test(a[2],{INFO:1}) and admission({INFO:1},False,False)=="remote"
    assert test(b[93],{INFO:2}) and not test(b[93],{INFO:-1})
    claimed = {PREFIX+"Issued":1}
    for loaded,opened in product((False,True),repeat=2):
        assert test(b[90],claimed | {KEYPAD:1},loaded=loaded,opened=opened)
        if not loaded or opened:
            assert not test(a[90],claimed,loaded=loaded,opened=opened)
    assert not test(b[99],claimed|{"q307_active":1}) and test(b[99],claimed)
    assert not test(b[96],claimed) and test(b[96],claimed|{INFO:1})
    assert not test(b[90],claimed|{PREFIX+"Entered":1})
    assert not test(b[96],claimed|{INFO:1,PREFIX+"Fault":1})

    # From the real concurrent input, stop at the native physical boundary (IsOpen)
    # and the two actual journal writers. No simulated item grant or hub dispatch.
    rb=remote["root"]["nodes"]
    assert (0,"Out",14,"In") in remote["root"]["edges"] and (0,"Out",2,"In") in remote["root"]["edges"]
    assert [(14,"Out",15,"Active"),(15,"Out",17,"Active")] == [e for e in remote["root"]["edges"] if e[0] in (14,15)]
    assert test(rb[14],{INFO:1}) and not test(rb[14],{}) and not test(rb[2],{INFO:1})
    assert not test(rb[2],{INFO:1},loaded=True,opened=True)
    assert test(rb[2],{INFO:1},loaded=True) and not test(rb[3],{INFO:1},loaded=True)
    assert test(rb[3],{INFO:1,KEYPAD:1},loaded=True,opened=True)
    assert test(native["root"]["nodes"][2],claimed,loaded=True,opened=True)

    projections={}
    early = read(HISTORY/"nov06_autosave_readback.json")["results"]
    during = read(HISTORY/"nov06_pass_readback.json")["results"]
    for label,s in [("pre-open",early[1]),("open and emptied before PTFR",early[2]),("partway through native loot",during)]:
        f = {item["name"]:item["value"] for item in s["fact_matches"]}
        door, = (x["parsed_properties"] for x in s["ps2_matches"] if x["parsed_class"]=="DoorControllerPS")
        opened = door["isOpened"]=="True"
        # The override is an explicit counterfactual testing whether eligibility could reissue.
        available = f | {PREFIX+"Permit":1,INFO:1}
        projections[label]={"save_sha256":s["sha256"],"observed_facts":f,"door_open":opened,
            "projected_remote":admission(available,False,False),"projected_loaded":admission(available,True,opened)}
    assert projections["pre-open"]["projected_remote"]=="remote" and projections["pre-open"]["projected_loaded"]=="local"
    assert all(result[k]=="wait" for key,result in projections.items() if key!="pre-open" for k in ("projected_remote","projected_loaded"))
    assert admission({KEYPAD:1,INFO:1},True,False)=="wait"  # synthetic reclosed, earlier authorization
    slots=read(HISTORY/"nov06_wait.json")
    assert slots["id"]==6479 and all(any(e["node"]==2 and e["logical_condition"] for e in s["event_slots"]) for s in slots["samples"])
    return count,projections


def verify():
    require(sys.flags.optimize == 0, "Verification requires enabled assertions")
    assert sha(BASE)==BASE_SHA
    baseline=read(BASE)
    rows=baseline["core_files"]+baseline["recap_companion"]
    assert {r["path"] for r in rows}=={f.relative_to(PACKAGE).as_posix() for f in PACKAGE.rglob("*") if f.is_file()}
    changed=[r for old in rows if (r:=row(PACKAGE,old["path"]))!=old]
    assert len(rows)==53 and [r["path"] for r in changed]==[ARCHIVE]
    proof=read(PACK/"readback.json")
    assert (proof["members"],proof["unchanged_members"])==(1781,1779) and proof["archive"]==changed[0]["sha256"]
    assert proof["predecessor"]==baseline["archive_sha256"]
    files=[REVIEW/(name+".questphase") for name in ("voodoo_boot","packed_voodoo_boot","q304_slider_stash","packed_voodoo_stash_remote")]
    assert [sha(f) for f in files]==[proof["providers"][BOOT]["sha256"],proof["wrapper"],proof["providers"][NATIVE]["sha256"],proof["remote_body"]]
    exports=[Path(str(f)+".json") for f in files]
    docs=[read(p)["Data"]["RootChunk"] for p in exports]
    for before,after in [(docs[0],docs[1]),(docs[2],docs[3])]:
        assert {k:v for k,v in before.items() if k!="graph"}=={k:v for k,v in after.items() if k!="graph"}
    assert [r["prefabNodeRef"]["$value"] for r in docs[3]["phasePrefabs"]]==["#q304_pr_slider_stash_quest"]
    graphs=[model(f) for f in exports]
    loot=assertions(*graphs)
    count,saves=fixtures(*graphs)
    regs=read(AUDIT/"registrations.json")
    for relative,digest in regs["xl_files"].items():
        assert sha(safe(GAME,relative.replace("\\","/")))==digest
    assert not regs["conflicts"] and not regs["unsupported_layouts"] and not regs["missing_in_log"]
    assert [r["id"] for r in regs["registrations"] if r["path"]==BOOT]==[6479]
    assert not any(r["path"]==REMOTE for r in regs["registrations"]) and row(GAME,XL)==row(PACKAGE,XL)
    inputs=[HERE/"quest.ps1",HERE/"build.ps1",Path(__file__),PACK/"readback.json",*exports,AUDIT/"registrations.json",
            HISTORY/"nov06_autosave_readback.json",HISTORY/"nov06_pass_readback.json",HISTORY/"nov06_wait.json"]
    write(QA,dict(status="PASS",baseline_manifest=BASE_SHA,changed=changed,packed=proof,registration=6479,
        authorized_package=PACK.name,admission_cases=count,save_projections=saves,native_loot_operations=loot,
        inputs={str(p):sha(p) for p in inputs},gameplay="Remote notification, streaming and save/reload await in-game observation."))
    print(f"PASS: {count} admission cases, packed graph and prefab comparison, original closed-door race and three save projections.")


if __name__=="__main__":
    verify()
