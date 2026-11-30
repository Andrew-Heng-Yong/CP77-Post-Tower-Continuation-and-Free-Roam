"""Compare the packed graph to the live game donors and evaluate its saved conditions."""
import binascii
from collections import Counter
from copy import deepcopy
import operator
from pathlib import Path
import subprocess
import sys

from inputs import DEPOT, DIAG, HERE, WORK, provider_inventory, read

sys.path[:0] = [str(HERE.parent / "phone_support_ph1"), str(HERE.parent / "misty_rooftop_seat_20261117_01")]
import model
from build import ARCHIVE, GAME, XL, row, sha, verify_rows, write

PACK = WORK / "package_01"
PACKAGE = PACK / "package"
BASE = HERE.parent / "kerry_villa_approach_20261120_01/installed_manifest.json"
PWSH = Path(r"C:\Users\Ayong\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\powershell\pwsh.exe")
TOWER = "ep1/quests/main_quest/q307_before_tomorrow"
ISSUED = "PTFRNomadCamp_Issued"
OPS = {"Equal": operator.eq, "NotEqual": operator.ne, "Greater": operator.gt, "Less": operator.lt,
       "LessOrEqual": operator.le, "GreaterOrEqual": operator.ge}


def run_ps(script, *arguments):
    import json
    result = subprocess.run([str(PWSH), "-NoProfile", "-File", str(HERE / script), *arguments],
                            capture_output=True, text=True, check=True)
    return json.loads(result.stdout)


def source(label):
    path, = (DIAG / "source_01").glob("*." + label + ".json")
    return model.model(path)


def conditions(node, op, n):
    c = node["condition"]
    assert c["$type"] == "questLogicalCondition" and c["operation"] == op and len(c["conditions"]) == n
    return c["conditions"]


def fact_rows(c):
    return [(w["factName"], w["comparisonType"], w["value"]) for w in model.walk(c)
            if w.get("$type") == "questVarComparison_ConditionType"]


def evaluate(c, facts, journal, marker=100, actor=100, inside=False):
    kind = c["$type"]
    if kind == "questLogicalCondition":
        values = [evaluate(v, facts, journal, marker, actor, inside) for v in c["conditions"]]
        return {"AND": all, "OR": any}[c["operation"]](values)
    if kind == "questTriggerCondition":
        assert c["triggerAreaRef"]["$value"] == "#q114_tr_weapon_restriction_area" and c["isPlayerActivator"]
        return {"IsInside": inside, "IsOutside": not inside}[c["type"]]
    t = c["type"]
    if kind == "questDistanceCondition":
        assert t["distanceDefinition1"]["entityRef"]["refLocalPlayer"]
        ref = t["distanceDefinition1"]["nodeRef2"]
        distance = actor if ref["names"] else marker
        return OPS[t["comparisonType"]](distance, t["distanceDefinition2"]["distanceValue"])
    if kind == "questJournalCondition":
        assert (t["path"]["realPath"], t["inverted"], t["state"]) == (TOWER, 0, "Succeeded")
        return journal == 3
    assert kind == "questFactsDBCondition"
    return OPS[t["comparisonType"]](facts.get(t["factName"], 0), t["value"])


def check_graph():
    path = PACK / "packed.questphase.json"
    graphs = model.model(path)
    nodes = graphs["root"]["nodes"]
    main = source("main")["root"]
    assert (106, "Out", 109, "In") in main["edges"] and (109, "Out", 107, "In") in main["edges"]
    assert main["nodes"][109]["type"]["factName"] == "q307_main_game_killed"
    assert main["nodes"][107]["type"] == "Terminating"
    assert set(graphs) == {"root", "root/17", "root/37", "root/57"}
    assert not read(path)["Data"]["RootChunk"]["phasePrefabs"]
    assert nodes[0]["socketName"]["$value"] == "In1"
    gate = nodes[1]["condition"]
    assert nodes[2]["condition"] == gate
    yes = {"PostTowerFreeRoamActive","PTFRPA2_Finished","q307_done","q307_finished","q307_2079",
           "q307_main_game_killed","q307_ep1_killed"}
    no = {"PTFRPA2_Fault","q307_active","q307_debug_reset","q115_point_of_no_return",ISSUED}
    assert set(fact_rows(gate)) == {(k,"Equal",1) for k in yes} | {(k,"Equal",0) for k in no}
    assert conditions(nodes[1], "AND", len(yes | no)+1)[-1] == main["nodes"][106]["condition"]
    assert nodes[3]["type"] == {"$type":"questSetVar_NodeType","factName":ISSUED,"setExactValue":1,"value":1}
    edges = {(0,"Out",1,"In"),(1,"Out",2,"In"),(2,"False",1,"In"),(2,"True",3,"In")}
    regional = source("regional")
    switch = model.model(WORK / "switch_source.json")
    donor_inland = read(next((DIAG/"source_01").glob("*.inland.json")))["Data"]["EmbeddedFiles"][0]
    assert read(WORK/"switch_source.json")["Data"]["RootChunk"] == donor_inland["Content"]
    services = {}
    for base, shop, donor, branch, setup, entry, child, far in (
        (10,"gunsmith",regional,"root/1/10",(13,16,9),24,18,11),
        (30,"ripperdoc",regional,"root/10/22",(10,8,9),18,12,16),
        (50,None,switch,"root/40",(31,8),2,4,2),
    ):
        outer = donor[branch]["nodes"]
        route = branch if shop else branch+"/72"
        near = donor[route]["nodes"][entry]["condition"]
        for j, original in enumerate(setup, 1):
            assert nodes[base+j] == dict(outer[original], id=base+j)
        allow = nodes[base]["condition"]
        acquire, lose = conditions(nodes[base+4], "OR", 2)
        assert near == acquire == nodes[base+6]["condition"] and nodes[base+5]["condition"] == allow
        active = {"PostTowerFreeRoamActive":("Equal",1),"PTFRPA2_Fault":("Equal",0),"sq027_done":("Greater",0),
                  "sq027_camp_moved":("Greater",0),"sq027_camp_abandoned":("Equal",0),
                  "nomad_camp_02_active_default":("Greater",0),"nomad_camp_01_active_default":("Equal",0)}
        if shop:
            active.update({f"bls_ina_se1_{shop}_01_default_on":("Greater",0),"nomad_camp_01_active_combat":("Less",1)})
        inverse = {"Equal":"NotEqual","Greater":"LessOrEqual","Less":"GreaterOrEqual"}
        assert allow["operation"] == "AND" and lose["operation"] == "OR"
        assert sorted(fact_rows(allow)) == sorted((k,op,v) for k,(op,v) in active.items())
        assert sorted(fact_rows(lose)) == sorted((k,inverse[op],v) for k,(op,v) in active.items())
        native_node = donor[route]["nodes"][child]
        private_node = nodes[base+7]
        assert {k:v for k,v in private_node.items() if k not in ("phaseGraph","id")} == {
            k:v for k,v in native_node.items() if k not in ("phaseGraph","id")}
        assert [r["prefabNodeRef"]["$value"] for r in private_node["phaseInstancePrefabs"]] == (
            [] if shop else ["#q114_pr_no_01_community"])
        expected = deepcopy(donor[route+"/"+str(child)])
        actual = graphs["root/"+str(base+7)]
        assert actual["edges"] == expected["edges"] and set(actual["nodes"]) == set(expected["nodes"])
        changed = {far:("OR",lose)}
        if shop:
            changed[3] = ("AND", allow)
        for i, (op, extra) in changed.items():
            native, guard = conditions(actual["nodes"][i], op, 2)
            assert native == expected["nodes"][i]["condition"] and guard == extra
            expected["nodes"][i]["condition"] = actual["nodes"][i]["condition"]
        assert expected == actual
        chain = [base, *(base+j for j in range(1,len(setup)+1)),base+4,base+5]
        edges.update((a,"Out",b,"In") for a,b in zip(chain,chain[1:]))
        edges.update(((3,"Out",base,"In"),(base+5,"False",base,"In"),(base+5,"True",base+6,"In"),
                      (base+6,"False",base+4,"In"),(base+6,"True",base+7,"In1"),(base+7,"Out1",base+4,"In")))
        services[base] = (allow,lose,near,actual["nodes"][far]["condition"],
                          actual["nodes"][3]["condition"] if shop else None)
    assert set(graphs["root"]["edges"]) == edges
    assert set(nodes) == {e[i] for i in (0,2) for e in edges}
    return gate, services


def test_conditions(gate, services):
    results = {}
    observations = read(DIAG/"findings.json")["saved_waits"]
    for record in read(WORK/"save_checks.json"):
        assert all(len(set(v)) <= 1 for v in record["facts"].values())
        facts = {k:v[0] if v else 0 for k,v in record["facts"].items()}
        journal, = record["tower_journal"]
        admitted = evaluate(gate, facts, journal)
        slot = record["slot"]
        assert admitted == (slot in ("AutoSave-13","ManualSave-32")) and record["existing_private_contexts"] == 0
        old = observations[slot]
        assert len(old["shop_wait_nodes"]) == (0 if admitted else 4)
        assert len(old["camp_community_wait_nodes"]) == (0 if admitted else 1)
        results[slot] = {"sha256":record["sha256"],"tower_journal":journal,"admitted":admitted}
        if not admitted:
            continue
        assert not evaluate(gate, dict(facts, **{ISSUED:1}), journal)
        for name,_,v in fact_rows(gate):
            assert not evaluate(gate, {**facts,name:1-v}, journal)
        assert not evaluate(gate, facts, 2)
        for base,(allow,lose,near,release,scene) in services.items():
            assert evaluate(allow, facts, journal) and not evaluate(lose, facts, journal)
            for name,op,v in fact_rows(allow):
                off = {**facts, name:v if op in ("Greater","Less") else v+1}
                assert not evaluate(allow, off, journal) and evaluate(lose, off, journal)
                assert evaluate(release, off, journal, marker=1,actor=1,inside=True)
                if scene:
                    assert not evaluate(scene, off, journal, marker=1,actor=1)
                if "_default_on" in name:
                    other = services[40-base][0]
                    assert evaluate(other, off, journal) and evaluate(services[50][0], off, journal)
            if scene:
                assert [evaluate(near,facts,journal,marker=m) for m in (81,80,79,150,20)] == [False,False,True,False,True]
                assert [evaluate(release,facts,journal,marker=m) for m in (79,80,81)] == [False,False,True]
                assert [evaluate(scene,facts,journal,actor=m) for m in (12,11)] == [False,True]
            else:
                for inside in (False,True,False,True):
                    assert evaluate(near,facts,journal,inside=inside) == inside
                    assert evaluate(release,facts,journal,inside=inside) != inside
    return results


def check_placement():
    files = read(DIAG/"placement_01/index.json")
    descriptors = {}
    for r in files:
        if "matching_descriptor_export" in r:
            descriptors[r["archive"]] = {v["data"]["DepotPath"]["$value"].split("\\")[-1]:v
                for v in read(Path(r["matching_descriptor_export"]))["Data"]["RootChunk"]["descriptors"]}
    inventory = read(WORK/"inputs/providers.json")["members"]
    marked, bindings = Counter(), {}
    for path in sorted((WORK/"world").glob("*.json")):
        archive, sector = path.name[:-5].split(".archive.",1)
        archive += ".archive"
        original = WORK/"inputs"/path.name[:-5]
        assert any(r["archive"] == archive and r["sha256"] == sha(original) and r["depot"].endswith("\\"+sector) for r in inventory)
        desc = descriptors[archive][sector]
        variants = {v["rangeIndex"]:v for v in desc["variants"]}
        world = read(path)["Data"]["RootChunk"]
        groups = {int(row["nodeIdx"]):j for j,group in enumerate(world["variantNodes"],1) for row in group}
        for i,handle in enumerate(world["nodes"]):
            n=handle["Data"]
            name=n["debugName"]["$value"].strip("{}")
            marks={m["$value"] for m in n.get("markings",[])}
            resident=marks & {"#q114_ws_nomads_default","#q114_ws_nomads_default_f","#q114_ws_nomads_default_m","#q114_ws_nomads_child_default"}
            if resident:
                assert n["$type"] == "worldAISpotNode"
                if "quest_" in sector:
                    assert variants[groups[i]]["name"]["$value"] == "nomads"
                    assert desc["questPrefabNodeRef"]["$value"].endswith("/#q114_pr_no_01_community")
                    marked["leased adult"] += 1
                elif archive.startswith("ep1"):
                    assert i not in groups
                    marked["exterior child" if "#q114_ws_nomads_child_default" in resident else "exterior adult"] += 1
            if name == "q114_tr_weapon_restriction_area" or name in {
                f"bls_ina_se1_{s}_01b_mp" for s in ("gunsmith","ripperdoc")} | {
                f"bls_ina_se1_ws_{s}_01_2nd_camp" for s in ("gunsmith","ripperdoc")}:
                v=variants[groups[i]]
                suffix = "loc_q114_nomads_openworld" if name.startswith("q114") else (
                    "bls_ina_guns_01b_openworld" if "gunsmith" in name else "bls_ina_ripdoc_01b_openworld")
                assert (v["name"]["$value"],v["enabledByDefault"]) == ("nomads",0)
                assert v["nodeRef"]["$value"].endswith("/#"+suffix)
                bindings.setdefault(name,[]).append(archive)
    assert marked == {"leased adult":8,"exterior child":12,"exterior adult":70}
    assert len(bindings) == 5 and all(len(set(v)) == 2 for v in bindings.values())
    return dict(marked)


def check_retail():
    shops={}
    for label,shop,identifier in (("gun","gunsmith","13321127887442223222"),("ripper","ripperdoc","5429054492373637911")):
        name = "bls_ina_se1_"+shop+"_01"
        path=WORK/"retail"/(label+".scene")
        donor, = (r for r in read(DIAG/"source_01/providers.json")["providers"] if r["label"] == label)
        assert sha(path) == donor["sha256"]
        scene = read(path.with_suffix(".scene.json"))["Data"]["RootChunk"]
        assert [a["actorName"] for a in scene["actors"]] == [name]
        assert [a["name"]["$value"] for a in scene["entryPoints"]] == [name]
        panel, = (w for w in model.walk(scene) if w.get("$type") == "questVendorPanel_NodeType")
        assert panel["openVendorPanel"] and panel["vendorId"] == "Vendors."+name
        for source_file in (DIAG/"community_01").glob("*_"+identifier+".json"):
            entry, = read(source_file)["template"]["Data"]["entries"]
            assert entry["Data"]["characterRecordId"]["$value"] == "Character."+name
            phase, = (p["Data"] for p in entry["Data"]["phases"] if p["Data"]["phaseName"]["$value"]=="2nd_camp")
            assert "#bls_ina_se1_ws_"+shop+"_01_2nd_camp" in {w.get("$value") for w in model.walk(phase) if w.get("$type")=="NodeRef"}
        shops[shop]=panel["vendorId"]
    return shops


def main():
    assert sha(BASE) == "68047E16978357E716891B44F472A5A86B134E29160AC86B1A36F68CBD654C36"
    baseline, packed = read(BASE),read(PACK/"readback.json")
    assert (packed["depot"],packed["preserved"],packed["members"]) == (DEPOT,1779,1780)
    assert sha(PACK/"packed.questphase") == packed["owner"] == sha(WORK/"cook_01/relocated_services.questphase")
    assert sha(PACKAGE/ARCHIVE) == packed["archive"] and sha(PACKAGE/XL) == packed["xl"]
    old = baseline["core_files"]+baseline["recap_companion"]
    verify_rows(GAME,old)
    verify_rows(PACKAGE,[r for r in old if r["path"] not in (ARCHIVE,XL)])
    assert sorted(r["path"] for r in old) == sorted(p.relative_to(PACKAGE).as_posix() for p in PACKAGE.rglob("*") if p.is_file())
    prev, current, addition = (GAME/XL).read_bytes(),(PACKAGE/XL).read_bytes(),packed["xl_addition"].encode()
    assert current.count(addition)==1 and current.replace(addition,b"",1)==prev
    providers=read(WORK/"inputs/providers.json")
    fresh=run_ps("capture.ps1","-CheckOnly")
    assert providers["archives"]==fresh["archives"] and provider_inventory(providers["members"])==provider_inventory(fresh["members"])
    registration=run_ps("registrations.ps1")
    assert binascii.crc_hqx((DEPOT+":1").encode(),65535)==registration["camp_id"]==4842
    gate,services=check_graph()
    fixtures=test_conditions(gate,services)
    placements=check_placement()
    shops=check_retail()
    write(HERE/"verification.json",{"status":"PASS","packed":packed,"registration":registration,
        "archive_providers":providers["archives"],"source_member_matches":len(providers["members"]),
        "save_fixtures":fixtures,"workspots":placements,"retail":shops,"baseline_manifest":sha(BASE),
        "inputs":{p.relative_to(HERE).as_posix():sha(p) for p in (PACK/"readback.json",PACK/"packed.questphase.json",
                 WORK/"save_checks.json",WORK/"inputs/providers.json",WORK/"switch_source.json")},
        "managed_files":len(old),"changed":[row(PACKAGE,k) for k in (ARCHIVE,XL)],"gameplay":"PENDING"})
    print("Serialized graph, camp and shop bindings, saved admission, cleanup, package and registration checks passed.")


if __name__ == "__main__":
    main()
