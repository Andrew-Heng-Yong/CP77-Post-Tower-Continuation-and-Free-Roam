"""Join the three independent audits by native quest ID and check coverage."""
from collections import Counter, defaultdict
from pathlib import Path
from inputs import BASE, HERE, POLICY, ROOT, WORK, read, sha, write

EP1_STARTS = {
    "q305_postcontent": "Earn a haunted crafting spec, then follow the native contact and crafting path.",
    "wst_ep1_09": "Roads to Redemption outcome and location sequence, including two 22-hour waits.",
    "sts_ep1_12_pickup": "Treating Symptoms outcome, 32-hour wait and leaving the area.",
    "mq305_combat_zone_report": "Dogtown’s first gig tier and Hands’ story conditions feed his briefing and the read-message objective.",
    "mq306_dumpster": "Dogtown’s first gig tier unlocks Coach Fred’s opening text. Its variant depends on V’s boxing history.",
    "q304_car_retrieval": "The q305 or q306 completion and the native content token lead to Ashley’s first message.",
    "q304_splinter_stash": "Stash information can earn a remote objective. The restored owner additionally waits for the loaded, closed stash door.",
    "wst_ep1_11_bill_meeting": "Waiting for Dodger outcome. The Dodger-dead route includes a 32-game-hour wait for Bill’s invitation.",
    "wst_ep1_05": "Hasan’s qualifying gig outcome, followed by the native 3-day 16-hour wait.",
    "wst_ep1_04": "The dog tag from The Man Who Killed Jason Foreman opens the native garage-objective route.",
    "sts_ep1_08_steven_meeting_night_city": "Spy in the Jungle outcome and the native Steven handoff, including a 66-game-hour wait.",
}


def combined():
    selection = read(POLICY)["decision_registry"]
    target = {x["id"]: x for x in selection if x["decision"] == "INCLUDE"}
    cohorts = {"gig": read(HERE / "gigs/entries.json"), "base side job": read(HERE / "sidejobs/entries.json")["rows"],
               "expansion side job": read(HERE / "expansion/entries.json")["entries"]}
    ids = [r["id"] for group in cohorts.values() for r in group]
    assert len(ids) == len(set(ids)) == len(target) == 160 and set(ids) == target.keys()
    assert set(EP1_STARTS) == {r["id"] for r in cohorts["expansion side job"]}
    journals = {r["id"]: r for r in read(HERE / "save.json")["roots"]}
    snapshot = read(HERE / "history_roots.json")["channels"]
    files = {"gig": "gigs/entries.json", "base side job": "sidejobs/entries.json", "expansion side job": "expansion/entries.json"}
    all_rows = []
    for family, rows in cohorts.items():
        for r in rows:
            ident = r["id"]
            hist = snapshot["1"]["roots"].get(ident, {})
            if family == "gig":
                tiers = sorted({t["fact"] for t in r["tier_predicates"]})
                hook = ("Dogtown content-area trigger and native fixer contact." if ident.startswith("sts_ep1_")
                        else "District fixer offer and the gig’s native approach conditions.")
                if tiers:
                    producers = r["private_district_tier_producers"].get(tiers[0], [])
                    minimums = {(t["fact"].split("_")[0], t["value"]) for p in producers for t in p["threshold"]
                                if t["fact"].endswith("_sts_counter") and t["op"] == "GreaterOrEqual"}
                    if len(tiers) == len(minimums) == 1:
                        region, n = minimums.pop()
                        districts = dict(bls="Badlands", cct="City Center", hey="Heywood", std="Santo Domingo", wat="Watson", wbr="Westbrook")
                        hook += f" The tier unlock checks for at least {n} on the {districts[region]} gig counter."
                    else:
                        hook += " Tier references " + ", ".join(f"`{t}`" for t in tiers) + "."
            elif family == "expansion side job":
                hook = EP1_STARTS[ident]
            else:
                hook = r["entry_channel"].strip().rstrip(".") + "."
                hook = hook[0].upper() + hook[1:]
            all_rows.append(dict(id=ident, title=target[ident]["title"], family=family, entry=hook,
                                 journal=target[ident]["journal_path"], registered_before_ending=hist.get("state"),
                                 current_serialized_states=journals[ident]["serialized_states"], evidence=files[family]))
    # The index is derived prose and can be regenerated from the pinned family ledgers.
    import json
    (HERE / "all_entries.json").write_text(json.dumps(sorted(all_rows, key=lambda r: r["id"]), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    states = {1: "Inactive", 2: "Active", 3: "Succeeded", 4: "Failed"}
    lines = ["# Restored quest and gig entries", "",
             "The rows link each selected title to its native journal ID. The first column of states comes from the pre-ending HS1 file named in AutoSave-10. The second comes from journal records physically present in AutoSave-10. A missing serialized row leaves the current state unknown. An Inactive history alone does not make a quest due.", "",
             "Tier names identify conditions used by a gig. The detailed ledger preserves the source nodes, branches and map conditions. A marker, call and journal objective can each have a different trigger.", ""]
    for family, group in cohorts.items():
        lines += [f"## {family.capitalize()} entries", "", f"[Detailed evidence for {len(group)} entries]({files[family]})", "",
                  "| Job | Entry or condition | Pre-ending root | Saved root |", "| --- | --- | --- | --- |"]
        for r in sorted((x for x in all_rows if x["family"] == family), key=lambda x: x["title"].casefold()):
            current = r["current_serialized_states"]
            lines.append(f"| {r['title']} (`{r['id']}`) | {r['entry'].replace('|', '/')} | "
                         f"{states.get(r['registered_before_ending'], 'Outside HS1 catalogue')} | "
                         f"{', '.join(states.get(i,str(i)) for i in current) if current else 'Unrecorded'} |")
        lines.append("")
    (HERE / "ENTRIES.md").write_text("\n".join(lines), encoding="utf-8")


def secondary():
    graphs = read(HERE / "graph_index.json")
    providers = read(HERE / "providers.json")["rows"]
    managed = {p["depot"]: p["sha256"] for p in providers if p["provider"] == "archive/pc/mod/zzzz_PTFR_Combined.archive"}
    evidence = {}
    for family in ("ncpd_scanner_n1", "ncpd_scanners_n2", "ncpd_repair_n21", "cyberpsycho_p1", "courier_c1", "races_r1", "airdrop_d1"):
        # Compare all preserved donor candidates. Selection depends on matches to today's archive.
        matches = []
        for p in sorted((ROOT / "prealpha" / family / "build").glob("*/build.json")):
            doc = read(p)
            relevant = {k: v for k,v in doc.get("resources", {}).items() if k.startswith("towercontinued\\" + family + "\\")}
            if relevant:
                same = sorted(k for k, v in relevant.items() if managed.get(k) == str(v).upper())
                matches.append(dict(source=str(p.relative_to(ROOT)), manifest_sha256=sha(p), matched=len(same), total=len(relevant)))
        rows = [r for r in graphs["registrations"] if r["depot"].split("\\")[1] == family]
        evidence[family] = dict(donor_comparisons=matches, registrations=[r["depot"] for r in rows],
                                roots_with_saved_handler=sum(bool(r["saved_handlers"]) for r in rows))
    reg = read(HERE / "registrations.json")
    callees = defaultdict(list)
    for p in read(HERE / "callee_inputs.json")["rows"]:
        callees[p["depot"]].append(p)
    missing, bad = set(), set()
    reached = set()
    for r in graphs["registrations"]:
        for dep, _, inp in r["outside_decoded_set"]:
            reached.add(dep)
            if dep not in callees:
                missing.add(dep)
            elif inp != "CutDestination" and any(p["error"] or inp not in p["inputs"] for p in callees[dep]):
                bad.add((dep,inp))
    assert not missing and not bad and not reg["missing_in_log"] and not reg["conflicts"] and not reg["unsupported_layouts"]
    assert all(s=="CutDestination" for r in graphs["registrations"] for _,_,s in r["unmatched_inputs"])
    assert len(managed)==1780 and all(sum(x["depot"]==p for x in providers)==1 for p in managed if p.startswith("towercontinued\\"))
    write(HERE / "checks.json", dict(installed_manifest=sha(BASE), selection=sha(POLICY), selected=160,
          separate_scope=[r["id"] for r in read(POLICY)["decision_registry"] if r["decision"]=="SEPARATE_SCOPE"],
          activity_families=evidence, private_graph_files=graphs["decoded_files"], embedded_and_root_graphs=graphs["graphs"],
          registrations_traversed=graphs["indexed_registrations"], matched_phase_targets_outside_decoded_set=len(reached),
          matched_providers_for_those_targets=sum(map(len,callees.values())), missing_phase_depots=sorted(missing),
          missing_named_gameplay_inputs=sorted(bad), native_cut_destination_is_control_signal=True,
          current_xl_files=len(reg["xl_files"]), root_registrations_in_log=reg["merged_from_combined"],
          current_archives=read(HERE / "providers.json")["archives"], managed_members=len(managed),
          live_session_started=False, game_writes=0, save_writes=0))


if __name__ == "__main__":
    combined()
    secondary()
