"""Bind the Net tab fix to the current page resources, two saves and compiled browser methods."""
from copy import deepcopy
import re
import sys
from stage import (ARCHIVE, BASE, BASE_SHA, COMPILE, GAME, HERE, PACKAGE, PREV_PACKAGE, PROVIDERS,
                   QA, SCRIPT, WORK, read, render, require, row, safe, sha, write)
sys.path.append(str(HERE.parent / "phone_support_ph1"))
from model import model

ADDRESS = "NETdir://ncity.pub"
HOME = "ep1/internet_sites/ep1_home_page/"
NEWS = HOME + "01_nc_news"
DIRECTORY = HOME + "02_q307"
FUTURE = "ep1/internet_sites/internet_2_years_later/"
READ = "q307_nc_inquirer_accessed"
ATELIER = "r6/scripts/virtual-atelier-full/SetupNewTab.reds"
NORMAL = {
    "PostTowerFreeRoamActive":1, "PTFRP0_DR13":1, "q307_done":1, "q307_finished":1, "q307_2079":1,
    "q307_main_game_killed":1, "q307_ep1_killed":1, "q307_active":0, "q307_debug_reset":0,
    "PTFRPA2_Finished":1, "PTFRPA2_Fault":0,
}


def index(entry, result, parent=""):
    path = "/".join(filter(None, [parent,entry.get("id","")]))
    if entry["$type"]=="gameJournalInternetPage":
        require(path not in result, "Duplicate " + path)
        result[path]=entry
    for child in entry.get("entries",[]):
        if "Data" in child:
            index(child["Data"],result,path)


def addresses(page, field):
    return {e["Data"]["linkAddress"] for e in page[field] if e["Data"]["linkAddress"]}


def resource_evidence():
    manifest=read(PROVIDERS)
    selected={}
    for name in ("epjournal","epilogue","regular","media"):
        rec,=(r for r in manifest["members"] if r["name"]==name)
        file=PROVIDERS.parent/rec["file"]
        require(sha(file)==rec["sha256"],"Changed extracted bytes of "+name)
        selected[name]=file.with_name(file.name+".json")
    graph=model(selected["epilogue"])["root"]
    n=graph["nodes"]
    edges=set(graph["edges"])
    require({(71,"Out",66,"Active"),(66,"Out",67,"In"),(67,"Out",68,"Inactive"),(68,"Out",3,"Active")}<=edges,"Unexpected epilogue journal transition")
    require(n[3]["type"]["path"]["realPath"]==DIRECTORY and
            n[66]["type"]["path"]["realPath"]==n[68]["type"]["path"]["realPath"]==NEWS and
            n[67]["condition"]["type"]=={"$type":"questVarComparison_ConditionType","factName":READ,"comparisonType":"Greater","value":0},
            "Wrong native news-to-directory condition")
    pages={}
    index(read(selected["epjournal"])["Data"]["RootChunk"]["entry"]["Data"],pages)
    home,article=pages[DIRECTORY],pages[NEWS]
    require(home["address"]==article["address"]==ADDRESS and not home["activatedAtStart"] and
            not home["additionallyFilledFromScripts"] and not home["factsToSet"] and
            [(f["factName"]["$value"],f["factValue"]) for f in article["factsToSet"]]==[(READ,1)],"Unexpected home pages")
    urls=addresses(home,"images")
    require(urls==addresses(home,"texts") and len(urls)==8,"Directory links differ")
    selected_save=read(WORK/"AutoSave-8.json")
    early=read(WORK/"AutoSave-13.json")
    require(selected_save["journal"][NEWS]==[2] and DIRECTORY not in selected_save["journal"] and
            selected_save["facts"][READ]>0 and all(selected_save["facts"].get(k,0)==v for k,v in NORMAL.items()),"Unexpected H10 save")
    require(early["facts"].get("q307_active")==1 and not early["facts"].get("PostTowerFreeRoamActive"),"Unexpected ending control")
    destinations={}
    active_actions={n[target]["type"]["path"]["realPath"] for _,_,target,sock in edges
                    if sock=="Active" and n[target]["$type"]=="questJournalNodeDefinition"}
    for address in sorted(urls):
        target,=(p for p,v in pages.items() if p.startswith(FUTURE) and v["address"]==address and
                 p in active_actions and selected_save["journal"].get(p)==[2])
        destinations[address]=target
    return destinations,selected_save,early


def class_code(code, name):
    match=re.search(r"(?m)^public (?:abstract )?class "+re.escape(name)+r"(?: extends | \{)",code)
    require(match is not None,"Missing compiled class "+name)
    return code[match.start():code.index("\n}",match.end())]


def method(code, name):
    found=re.search(r"(?m)^  [^\n]*\bfunc "+re.escape(name)+r"\([^\n]*\{\n",code)
    require(found is not None,"Missing method "+name)
    return code[found.end():code.index("\n  }",found.end())].strip()


def compiled_checks():
    code=(COMPILE/"compiled.script").read_text(encoding="utf-8-sig")
    browser=class_code(code,"BrowserController")
    housing=class_code(code,"PTFR.Housing.HousingState")
    # Follow the compiler-assigned wrapper/proxy labels instead of pinning their numbers.
    lookup=method(browser,"TryGetWebsiteData")
    wrapper=re.fullmatch(r"return this\.(wrapper\$\d+)\(address\);",lookup)[1]
    body=method(browser,wrapper)
    name=re.search(r"let page\$local\$\d+: wref<JournalInternetPage> = this\.(proxy\$\d+)\(address\);",body)[1]
    native=method(browser,name)
    require("context.stateFilter.active = true" in native and
            'TryGetWebsiteData("NETdir://page_not_found", context)' in native and
            "TryGetWebsiteData(Deref(address), context)" in native,"Original lookup lost")
    normalized=re.sub(r"\$local\$\d+","",body)
    checks=['!IsDefined(page) || !Equals(Deref(address), "'+ADDRESS+'") || !IsDefined(this.m_journalManager)',
            'GetEntryByString("'+NEWS+'", "gameJournalInternetPage")','if page != news',
            'if !IsDefined(state) || !state.CanShowTowerNetDirectory()',
            'GetEntryByString("'+DIRECTORY+'", "gameJournalInternetPage")',
            'if IsDefined(directory) && Equals(directory.GetAddress(), page.GetAddress())','return directory;']
    require([normalized.index(c) for c in checks]==sorted(normalized.index(c) for c in checks) and
            normalized.count("return page;")==4 and normalized.endswith("return page;") and
            not re.search(r"SetFact|ChangeEntryState|RequestEntryState|LoadWebPage",normalized),"Unexpected lookup side effect or fallback")
    gate=method(housing,"CanShowTowerNetDirectory")
    tower=method(housing,"Tower")
    require('this.Tower()' in gate and READ in gate and 'GameplayReleased(this.GetGameInstance())' in gate and
            re.findall(r'this.Fact\("([^"]+)"\) (==|>) (\d+)',gate)==[
                ("PTFRPA2_Finished","==","1"),("PTFRPA2_Fault","==","0"),(READ,">","0")],"Invalid display guard")
    watched={k:int(v) for k,v in re.findall(r'this.Fact\("([^"]+)"\) == (\d+)',tower)}
    require(watched=={k:v for k,v in NORMAL.items() if not k.startswith("PTFRPA2_")},"Tower readiness differs")
    require("this.LoadWebPage(linkController.GetLinkAddress());" in method(browser,"OnHomeButtonPressed") and
            "this.LoadWebPage(this.m_defaultDevicePage);" in method(browser,"SetDefaultContent") and
            "this.TryGetWebsiteData(address)" in browser and "this.SetFacts(this.m_currentRequestedPage);" in browser and
            "currentController.FillPage(this.m_currentRequestedPage" in browser and "PopulateAtelierView();" in browser and
            "PTFR.Housing.HousingWebsite.IsPurchaseAddress(address)" in browser,"Browser navigation, Atelier or housing compatibility drift")


def fixture_checks(destinations, played, ending):
    # Model the compiled resolver with a supplied vanilla lookup result. Rendering and
    # actual clicks stay in the game. The same news article has a separate direct URL.
    def select(address, native, facts, *, released=True, manager=True, state=True, directory=ADDRESS):
        if not native or address!=ADDRESS or not manager or native!=NEWS or not state:
            return native
        if not released or facts.get(READ,0)<=0 or any(facts.get(k,0)!=v for k,v in NORMAL.items()):
            return native
        return DIRECTORY if directory==ADDRESS else native
    f=played["facts"]
    cases=[]
    def check(label,result,expected):
        require(result==expected,label)
        cases.append(label)
    check("H10 home on retained save",select(ADDRESS,NEWS,f),DIRECTORY)
    check("During the ending",select(ADDRESS,NEWS,ending["facts"]),NEWS)
    check("Pre-ending even after reading",select(ADDRESS,NEWS,ending["facts"]|{READ:1}),NEWS)
    check("First read",select(ADDRESS,NEWS,f|{READ:0}),NEWS)
    check("Negative read flag",select(ADDRESS,NEWS,f|{READ:-1}),NEWS)
    # Page spawn posts the real first-read receipt. The next home request then resolves the directory.
    first=f|{READ:0}
    check("Open first article",select(ADDRESS,NEWS,first),NEWS)
    first[READ]=1
    check("Click Home after first read",select(ADDRESS,NEWS,first),DIRECTORY)
    check("Reopen computer after modeled reload",select(ADDRESS,NEWS,deepcopy(first)),DIRECTORY)
    for key,v in NORMAL.items():
        check(key+" outside eligibility",select(ADDRESS,NEWS,f|{key:1-v}),NEWS)
    for key,bad in (("released",False),("manager",False),("state",False),("directory",None),("directory","NETdir://wrong.example")):
        check("Unavailable "+key+" "+str(bad),select(ADDRESS,NEWS,f,**{key:bad}),NEWS)
    for entry in (DIRECTORY,None,"internet_sites/home/00_home","ep1/internet_sites/ep1_home_page/00_home1","modded/home","page_not_found"):
        check("Keep native result "+str(entry),select(ADDRESS,entry,f),entry)
    for url,target in destinations.items():
        check(url,select(url,target,f),target)
    for url in ("NETdir://atelier.pub","NETdir://ezestates.web/for_rent/offers/watson/purchase","NETdir://page_not_found","", "NETdir://private-computer"):
        check("Device-specific or external "+url,select(url,NEWS,f),NEWS)
    return cases


def main():
    prior=read(BASE)
    require(sha(BASE)==BASE_SHA,"Baseline drift")
    rows=prior["core_files"]+prior["recap_companion"]
    changed=[r for old in rows if (r:=row(PACKAGE,old["path"]))!=old]
    require(len(rows)==53 and [r["path"] for r in changed]==[SCRIPT] and
            {r["path"] for r in rows}=={f.relative_to(PACKAGE).as_posix() for f in PACKAGE.rglob("*") if f.is_file()} and
            safe(PACKAGE,SCRIPT).read_bytes()==render(safe(PREV_PACKAGE,SCRIPT).read_bytes()),"Unexpected package contents")
    bindings,h10,ending=resource_evidence()
    compiled_checks()
    cases=fixture_checks(bindings,h10,ending)
    require(sha(safe(GAME,ATELIER))=="5743CDCD6F8CD46A58F9642002F75EBCA25D84BE340856C2E6D85B15DAD973F8","Unexpected Atelier source")
    compile_proof=read(COMPILE/"assessment.json")
    require(compile_proof["status"]=="PASS" and compile_proof["changed_sources"]==[SCRIPT] and
            compile_proof["source_after"][SCRIPT]==changed[0]["sha256"],"Unexpected compiler assessment")
    write(QA,dict(status="PASS",baseline_manifest=BASE_SHA,changed=changed,archive=sha(safe(PACKAGE,ARCHIVE)),
          archive_source=prior["archive_source"],compiled_sources=compile_proof["registered_sources"],
          compile_proof=sha(COMPILE/"assessment.json"),compiled_readback=sha(COMPILE/"compiled.script"),
          provider_readback=sha(PROVIDERS),providers=read(PROVIDERS),home_address=ADDRESS,landing_pages=bindings,
          save=dict(slot=h10["slot"],sha256=h10["sha256"],intro_state=h10["journal"][NEWS],accessed=h10["facts"][READ],
                    directory_state="not serialized",landing_states={p:h10["journal"][p] for p in bindings.values()}),
          in_ending_control=ending["sha256"],fixture_cases=cases,gameplay="Awaiting a visit to Net after installation."))
    print(f"Verified {len(bindings)} destination pages, {len(cases)} browser cases and the compiled lookup.")


if __name__=="__main__":
    main()
