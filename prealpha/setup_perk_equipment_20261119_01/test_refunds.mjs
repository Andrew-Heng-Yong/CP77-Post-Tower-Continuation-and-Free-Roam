// Execute the production decision/transaction bodies with an in-memory game boundary.
// SCC separately checks REDscript syntax, signatures and the installed mod integrations.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const read = name => readFileSync(new URL(name, import.meta.url), "utf8");
const r3 = read("source/PTFR_RestrictionsR3.reds");
const r1 = read("source/PTFR_RestrictionsR1.reds");
const r2 = read("source/PTFR_RestrictionsR2.reds");

function body(source, name) {
  const start = source.indexOf("func " + name + "(");
  assert.ok(start >= 0, name);
  const first = source.indexOf("{", start);
  let depth = 1, pos = first + 1;
  while (depth > 0 && pos < source.length) {
    if (source[pos] === "{") depth++;
    if (source[pos] === "}") depth--;
    pos++;
  }
  assert.equal(depth, 0, name);
  return source.slice(first + 1, pos - 1);
}

function method(env, source, name, args) {
  let code = body(source, name)
    .replace(/\/\/[^\n]*/g, "")
    .replace(/\b(?:opt )?let (\w+): array<[^;]+>;/g, "let $1 = [];")
    .replace(/let moveDetail: String;/g, "let moveDetail = { value: '', toString() { return this.value; } };")
    .replace(/(^\s*)detail = EnumValueToString/gm, "$1detail.value = EnumValueToString")
    .replace(/let (\w+): Int32;/g, "let $1 = 0;")
    .replace(/let (\w+): Bool;/g, "let $1 = false;")
    .replace(/let (\w+): ItemID;/g, "let $1 = null;")
    .replace(/let (\w+): String;/g, "let $1 = '';")
    .replace(/GetLocalPlayerMainGameObject\(\) as PlayerPuppet/g, "GetLocalPlayerMainGameObject()")
    .replace(/([\w.[\]]+) as (\w+)/g, "cast($1, '$2')")
    .replace(/Cast<Int64>/g, "Number")
    .replace(/(?<![\w\\])[nt]"/g, '"')
    .replace(/let slots = this.m_equipment.equipAreas\[area\].equipSlots;/g,
      "let slots = this.m_equipment.equipAreas[area].equipSlots.map(slot => ({...slot}));")
    .replace(/\b(if|while)\s+([^{}]+?)\s*\{/g, "$1 ($2) {");
  // Native readback supplies value arrays, and a failed mutation returns an out rank of zero.
  code = code.replace(/perkLevelSold = 0/g, "perkLevelSold.value = 0");
  return Function(...Object.keys(env), "return function(" + args + ") {" + code + "}")(...Object.values(env));
}

const perkNames = ["Tech_Central_Milestone_2", "Tech_Central_Milestone_3", "Tech_Central_Perk_3_2",
  "Tech_Central_Perk_3_3", "Tech_Central_Perk_2_2", "Tech_Master_Perk_3", "Tech_Central_Perk_2_1"];
const P = Object.fromEntries(perkNames.map((p, i) => [p, i]));
P.Count = perkNames.length;
const [allCyber, chrome, ambi, built, renaissance, edgerunner, other] = perkNames.map(p => P[p]);
const A = {Invalid: -1, MusculoskeletalSystemCW: 0, HandsCW: 1, IntegumentarySystemCW: 2};
const policyRows = JSON.parse(read("../../research/restriction_profiles/body_stats_design/other_perk_policy.json")).perks;
const parents = perkNames.map(name => policyRows.find(r => r.id === name).requires
  .map(s => P[s.replace("NewPerks.", "")]).filter(v => v !== undefined));
assert.ok(parents[built].includes(chrome) && parents[chrome].includes(allCyber));
const always = () => ({kind:"AlwaysTruePrereq"});
const gate = (perk, level, invert = false) => ({kind:"PlayerIsNewPerkBoughtPrereq", m_perkType:perk, m_level:level, m_invert:invert});
const stockSlots = () => [[always(), always(), gate(chrome, 3)], [always(), gate(ambi, 1)], [always(), always(), always()]];
const copy = structuredClone;

function fixture({ranks = {}, slots = stockSlots(), gear = [], capacity = [], saved, fullHandoff = false} = {}) {
  const f = {safe:true, active:true, fitBusy:false, bodyDone:true, partsDamage:false, decline:false,
    points:4, ranks:Array(P.Count).fill(0), capacity:new Set(capacity), moves:[], sales:[], checks:[],
    facts:{PTFRPA2_Started:1,PTFRPA2_Prepared:0,PTFRPA2_Fault:0}, treated:new Set()};
  for (const [p,n] of Object.entries(ranks)) f.ranks[p] = n;
  const inv = new Map(), equipment = slots.map(area => ({equipSlots:area.map(unlockPrereq => ({unlockPrereq,itemID:null}))}));
  for (const [area,slot,id,spec = {}] of gear) {
    const item = {id,area,count:1,parts:[{id:"shard-"+id,slot:"shard"}], ...spec};
    item.GetID = () => id;
    item.HasTag = () => !!item.locked;
    item.GetItemParts = out => out.push(...copy(item.parts));
    inv.set(id,item); equipment[area].equipSlots[slot].itemID = id;
  }
  const idAt = (a,i) => equipment[a]?.equipSlots[i]?.itemID ?? null;
  const outstanding = (p) => !f.ranks.some((rank,i) => rank && parents[i].includes(p));
  const snapshot = () => ({valid:true,body:3,primaryUnspent:f.points,perkRanks:[...f.ranks]});
  const player = {kind:"PlayerPuppet",GetGame:()=>f};
  const chromePolicy = {actor:player,warmup:0,treatmentHandoff:1,fault:false,attempts:[],epoch:1,running:true,audit:"",
    Schedule(){},GetGameInstance:()=>f,RefreshPostTowerHands(){},ReportRefundReadiness(){},
    PTFRR2Healthy:()=>true,PTFRR2Ready:()=>!f.fitBusy};
  const policy = {enabled:true,running:true,stage:1,epoch:2,actor:player,settled:0,refunded:0,starting:0,
    blocked:perkNames.map(k => P[k]),expected:{valid:false,perkRanks:[]},inflight:false,mutation:false,
    MatchesDefinition:()=>true,Measure:()=>"",Note(s){this.detail=s;},Fail(s){this.stage=5;this.detail=s;}};
  const data = {PTFRR2Snapshot:snapshot,CheckIfAllnewPerkParentSold:outstanding,IsNewPerkBought:p=>f.ranks[p],
    PTFRR2PublishUI:()=>{}};
  const ts = {GetItemData:(_,id)=>inv.get(id),GetItemQuantity:(_,id)=>inv.get(id)?.count??0};
  const equip = {m_equipment:{equipAreas:equipment},m_owner:player,IsEquipPending:()=>f.fitBusy,GetEquipAreaIndex:a=>a,
    PTFRInstalledCyberware:()=>equipment.flatMap(a=>a.equipSlots.map(s=>s.itemID)).filter(id=>id!=null),
    PTFRFindTreatment:id=>f.treated.has(id)?0:-1,ptfrEffectsVerified:true,
    GetItemInEquipSlot:idAt,GetNumberOfSlots:a=>equipment[a].equipSlots.length,
    GetSlotIndex:id=>inv.has(id)?equipment[inv.get(id).area].equipSlots.findIndex(s=>s.itemID===id):-1,
    IsEquippable:item=>!item.unfittable,
    UnequipItem(a,i,force){
      assert.equal(force,false);
      const item=inv.get(idAt(a,i)); assert.ok(!item.locked); f.checks.push(item.id);
      if (f.decline) return;
      f.moves.push(item.id); equipment[a].equipSlots[i].itemID=null;
      if (f.partsDamage) item.parts=[];
    },
    EquipItem(id,i){const a=inv.get(id).area;assert.equal(idAt(a,i),null);equipment[a].equipSlots[i].itemID=id;}};
  const profile = {Get:()=>policy,Active:()=>f.active,PerkDenied:(_,p)=>policy.blocked.includes(p),
    ApprovedHandTattoo:id=>!!inv.get(id)?.tattoo};
  const system = {GetDevelopmentData:()=>data,SellNewPerk(_,p){
    assert.ok(profile.OwnPerk(player,p)); assert.ok(f.ranks[p]>0 && outstanding(p));
    f.ranks[p]--;if(!f.shortCredit)f.points++;f.sales.push(p);
    if(p===chrome) assert.ok(profile.NativeSalePreservesCyberware(player,p),"native post-decrement hook");
    if(p===ambi) assert.ok(!idAt(A.HandsCW,1),"native request to unequip hand 2");
    if(p===built) assert.ok(!equipment[A.IntegumentarySystemCW].equipSlots.some(s=>inv.get(s.itemID)?.adapter));
    return true;
  }};
  const env = {ProfilePolicy:profile,EquipmentSystem:{GetData:()=>equip,GetEquipAreaType:id=>inv.get(id)?.area??-1},
    PlayerDevelopmentSystem:{GetData:()=>data,GetInstance:()=>system,CanSellNewPerk(_,p){
      if(f.extraRefusal?.[0]===p) return {success:false,message:f.extraRefusal[1]};
      if(f.capacity.has(p)) return {success:false,message:"UI-Notifications-RespecCyberwareCapacityBlocked"};
      if(p===chrome && f.ranks[p]===3 && equipment[0].equipSlots.length===3 && idAt(0,2))
        return {success:false,message:"UI-Notifications-RespecCyberwareSlotBlocked"};
      return {success:true,message:""};
    }},
    GameInstance:{GetTransactionSystem:()=>ts,GetQuestsSystem:()=>({GetFact:key=>f.facts[key]??0}),
      GetPlayerSystem:()=>({GetLocalPlayerMainGameObject:()=>player}),GetSimTime:()=>f.seconds??0},
    EngineTime:{ToFloat:Number},TDBID:{ToStringDEBUG:String},ModLog(){},RPGManager:{IsItemAdaptiveStemCells:id=>!!inv.get(id)?.adapter,
      GetNewPerkRecord:p=>({GetRequiresPerksCount:()=>parents[p].length,GetRequiresPerksItem:i=>({Type:()=>parents[p][i]})})},
    CyberwareTreatment:{Disabled:1,Limited:2,Remove:3},
    CyberwareTreatmentSettings:{Level:id=>{const item=inv.get(id);if(!item||item.unmanaged)return 0;
      return item.tattoo?2:item.area===A.HandsCW?3:1;},Tattoo:id=>!!inv.get(id)?.tattoo},
    CyberwarePolicy:{Active:()=>f.active,Safe:()=>f.safe,ArmAppearanceSettled:()=>true,Get:()=>chromePolicy},
    BodyPolicy:{Safe:()=>f.safe,Total:()=>0,Busy:owner=>profile.Busy(owner),OwnPerk:(owner,p)=>profile.OwnPerk(owner,p),
      Get:()=>({PTFRR3Faulted:()=>false,PTFRR3Complete:()=>f.bodyDone,GetStatus:()=>""}),
      Same:(before,after,index)=>{
        const expected=copy(before);
        if(index>=0){expected.perkRanks[index]--;expected.primaryUnspent++;}
        return JSON.stringify(expected)===JSON.stringify(after);
      }},
    RelicCatalogue:{Total:()=>0},ProfileCatalogue:{Valid:()=>true},UIInventoryScriptableSystem:{GetInstance:()=>({QueueRequest(){}})},
    SellNewPerk:class {Set(){}},ItemID:{IsValid:id=>id!=null,GetTDBID:id=>id,None:()=>null},InnerItemData:{GetItemID:p=>p.id,GetSlotID:p=>p.slot},
    CyberwareDiagnosticsCD1:{Item:String,Parts:()=>""},gamedataEquipmentArea:A,gamedataNewPerkType:P,
    Equals:(a,b)=>a===b,NotEquals:(a,b)=>a!==b,EnumInt:Number,EnumValueToString:(_,x)=>String(x),ToString:String,
    ArraySize:a=>a.length,ArrayContains:(a,x)=>a.includes(x),ArrayPush:(a,x)=>a.push(x),ArrayErase:(a,i)=>a.splice(i,1),
    ArrayClear:a=>a.splice(0),ArrayRemove:(a,x)=>{const pos=a.indexOf(x);if(pos>=0)a.splice(pos,1);},
    IsDefined:v=>v!=null,StrLen:s=>s.length,cast:(v,type)=>v?.kind===type?v:null};
  for(const [target,methods] of [
    [profile,{PerkSlotArea:"perk",ManagesHandRefund:"owner",EquipmentAllowsSale:"player,perk,afterClearance",NativeSalePreservesCyberware:"player,perk",
      Busy:"owner",OwnPerk:"owner,perk",OwnSlotRemoval:"owner,perk",PendingPerk:"owner,perk"}],
    [equip,{PTFRR3RequiresRank:"slot,perk,rank",PTFRR3SlotDependsOn:"perk,rank,slot",PTFRR3ReservedHand:"id",PTFRR3ClosingSlot:"perk,rank,movableOnly",
      PTFRR3InventoryIntact:"id,count,before",PTFRR3StoreClosingSlot:"perk,detail"}],
    [policy,{OnProfileStep:"step",RefundOne:"player,data",OnlyEquipmentDependencies:"held",EquipmentLedgerValid:"current",Total:"snapshot",
      LC1LedgerValid:"player",PTFRPAComplete:"",PTFRPAConfigured:""}],
    [system,{PTFRR3SellPerk:"owner,perk"}],
  ]) for(const [name,args] of Object.entries(methods)) target[name]=method(env,r3,name,args);
  for (const [target,methods] of [
    [env.CyberwarePolicy,{MustUnequip:"owner,id",Suppresses:"owner,id"}],
    [equip,{PTFRR1RemovalReady:"id",PTFRR1Remove:"id",PTFRPendingCyberwareRemoval:"",PTFRCyberwareEffectsReady:"",PTFRCyberwareTreatmentReady:""}],
    [chromePolicy,{OnCyberwareTreatmentStep:"request"}],
  ]) for(const [name,args] of Object.entries(methods)) target[name]=method(env,r1,name,args);
  if(fullHandoff) chromePolicy.PTFRR2Ready=method(env,r1,"PTFRR2Ready","player");
  const sellHook = name => method({...env,wrappedMethod:()=>true},r2,name,"perkType,perkLevelSold").bind({m_owner:player});
  if(saved) {Object.assign(policy,copy(saved.policy)); f.ranks=[...saved.ranks];f.points=saved.points;}
  return Object.assign(f,{policy,player,equip,profile,inv,idAt,data,chromePolicy,cyberware:env.CyberwarePolicy,sellHook,
    step(){policy.OnProfileStep({epoch:2,player});},run(n=22){for(let i=0;i<n;i++)this.step();},
    save(){const p={};for(const k of ["stage","starting","refunded","settled","expected","equipmentRefundsPending","inflight"])p[k]=policy[k];
      return copy({policy:p,ranks:f.ranks,points:f.points});}});
}

let passed = 0;
function test(name, run) {run();passed++;console.log("PASS " + name);}
function finished(f,pending=false) {
  assert.equal(f.policy.stage,4,f.policy.detail);
  assert.equal(!!f.policy.equipmentRefundsPending,pending);
  assert.equal(f.policy.LC1LedgerValid(f.player),true);
}

test("third Skeleton slot retires once, conservative inventory readback, both permanent implants stay",()=>{
  const f=fixture({ranks:{[chrome]:3},gear:[[0,0,"first"],[0,1,"second"],[0,2,"third",{count:2}]]});
  f.run();finished(f);assert.deepEqual(f.moves,["third"]);assert.deepEqual(f.sales,[chrome,chrome,chrome]);
  assert.equal(f.points,7);assert.equal(f.idAt(0,0),"first");assert.equal(f.idAt(0,1),"second");
  assert.equal(f.inv.get("third").count,2);assert.equal(f.inv.get("third").parts[0].id,"shard-third");
  f.run();assert.equal(f.points,7);assert.equal(f.moves.length,1);
});
test("additional independently unlocked Skeleton slot survives; lower-rank prerequisite retires only at its own threshold",()=>{
  const slots=stockSlots();slots[0].push(always(),gate(chrome,2));
  const f=fixture({slots,ranks:{[chrome]:3},gear:[[0,2,"third"],[0,3,"mod-permanent"],[0,4,"rank-two"]]});
  f.run();finished(f);assert.deepEqual(f.moves,["third","rank-two"]);assert.equal(f.idAt(0,3),"mod-permanent");
});
test("independent stock-index slot / inverted prerequisite is never emptied to satisfy vanilla",()=>{
  for(const replacement of [always(),gate(chrome,3,true),{kind:"ForeignPrereq"}]){
    const slots=stockSlots();slots[0][2]=replacement;
    const f=fixture({slots,ranks:{[chrome]:3},gear:[[0,2,"permanent"]]});f.run();finished(f,true);
    assert.deepEqual(f.moves,[]);assert.deepEqual(f.sales,[]);assert.equal(f.idAt(0,2),"permanent");
  }
});
test("one closing implant stays fitted until the other closing slot and the native fixed-index check can both clear",()=>{
  const slots=stockSlots();slots[0].push(gate(chrome,3));
  const f=fixture({slots,ranks:{[chrome]:3},gear:[[0,2,"unlocked"],[0,3,"locked",{locked:true}]]});
  f.run();finished(f,true);assert.deepEqual(f.moves,[]);
  f.inv.get("locked").locked=false;f.run();finished(f);assert.deepEqual(f.moves,["unlocked","locked"]);
  const mixed=stockSlots();mixed[0]=[gate(chrome,3),always(),always()];
  const g=fixture({slots:mixed,ranks:{[chrome]:3},gear:[[0,0,"closing"],[0,2,"permanent"]]});
  g.run();finished(g,true);assert.deepEqual(g.moves,[]);
  const hands=stockSlots();hands[1]=[gate(ambi,1),gate(ambi,1)];
  const h=fixture({slots:hands,ranks:{[ambi]:1},gear:[[1,0,"left"],[1,1,"right"]]});
  h.run();finished(h);assert.deepEqual(h.moves,["left","right"]);
});
test("Hands slot clears only on an actual Ambidextrous sale; permanent first slot remains occupied",()=>{
  const f=fixture({ranks:{[ambi]:1},gear:[[1,0,"first"],[1,1,"second",{tattoo:true}]]});
  f.run();finished(f);assert.deepEqual(f.moves,["second"]);assert.equal(f.idAt(1,0),"first");assert.equal(f.points,5);
  const noPerk=fixture({gear:[[1,1,"independent"]]});noPerk.run();finished(noPerk);assert.deepEqual(noPerk.moves,[]);
});
test("cosmetic tattoo uses an empty permanent first Hands slot or stays in inventory if it cannot be refitted",()=>{
  for(const unfittable of [false,true]){const f=fixture({ranks:{[ambi]:1},gear:[[1,1,"ink",{tattoo:true,unfittable}]]});
    f.run();finished(f);assert.equal(f.idAt(1,0),unfittable?null:"ink");assert.equal(f.idAt(1,1),null);assert.equal(f.points,5);}
});
test("fitted Cellular Adapter and prerequisite ranks survive setup, resume on reload, refund once after voluntary removal",()=>{
  const gear=[[2,1,"adapter",{adapter:true}],[0,2,"skeleton"]];
  const f=fixture({ranks:{[allCyber]:2,[chrome]:3,[built]:1,[other]:1},gear});
  f.run();finished(f,true);assert.deepEqual(f.moves,[]);assert.ok(!f.sales.includes(built));assert.equal(f.idAt(2,1),"adapter");
  assert.ok(f.profile.PendingPerk(f.player,built));assert.equal(f.profile.PendingPerk(f.player,other),false);
  const g=fixture({saved:f.save(),gear});g.points+=8;g.run();finished(g,true);assert.equal(g.sales.length,0);
  g.equip.m_equipment.equipAreas[2].equipSlots[1].itemID=null;g.run();finished(g);assert.deepEqual(g.moves,["skeleton"]);
  assert.equal(g.points,4+7+8);assert.deepEqual(g.sales,[built,chrome,chrome,chrome,allCyber,allCyber]);
  const completed=fixture({saved:g.save()});completed.run();finished(completed);assert.equal(completed.sales.length,0);
});
test("each native capacity refusal defers its exact rank; unrelated gear and earned points survive",()=>{
  for(const p of [renaissance,edgerunner,allCyber]){
    const f=fixture({ranks:{[p]:1},gear:[[0,0,"bones"],[2,2,"armor"]],capacity:[p]});
    f.run();finished(f,true);assert.deepEqual(f.moves,[]);assert.equal(f.points,4);
    f.points+=7;f.capacity.clear();f.run();finished(f);assert.equal(f.points,12);assert.deepEqual(f.sales,[p]);
  }
});
test("a pre-update unfinished refund journal continues, and a previously faulted journal stays stopped",()=>{
  const gear=[[0,2,"bone"]];
  const before=fixture({ranks:{[chrome]:3},gear});before.step();
  const legacy=before.save();delete legacy.policy.equipmentRefundsPending;assert.equal(legacy.policy.stage,2);
  const resumed=fixture({saved:legacy,gear});resumed.run();finished(resumed);assert.equal(resumed.points,7);
  legacy.policy.stage=5;
  const faulted=fixture({saved:legacy,gear});faulted.run();assert.deepEqual(faulted.moves,[]);assert.deepEqual(faulted.sales,[]);
});
test("a sale that fails to credit the point stops before another rank or a duplicate refund",()=>{
  const f=fixture({ranks:{[renaissance]:1},capacity:[renaissance]});f.run();finished(f,true);
  f.capacity.clear();f.shortCredit=true;f.run();assert.equal(f.policy.stage,5);assert.equal(f.points,4);
  assert.deepEqual(f.sales,[renaissance]);assert.equal(f.policy.refunded,0);assert.equal(f.policy.LC1LedgerValid(f.player),false);
});
test("locked equipment can become removable later; failed part conservation halts before selling",()=>{
  const f=fixture({ranks:{[chrome]:3},gear:[[0,2,"locked",{locked:true}]]});f.run();finished(f,true);assert.deepEqual(f.moves,[]);
  f.inv.get("locked").locked=false;f.run();finished(f);assert.equal(f.points,7);
  const broken=fixture({ranks:{[chrome]:3},gear:[[0,2,"bone"]]});broken.partsDamage=true;broken.run();
  assert.equal(broken.policy.stage,5);assert.equal(broken.points,4);assert.equal(broken.moves.length,1);
});
test("unrelated or unrecognized refusals and increases in restricted ranks cannot enter the deferred ledger",()=>{
  const f=fixture({ranks:{[renaissance]:1},capacity:[renaissance]});f.run();finished(f,true);
  f.ranks[built]=1;assert.equal(f.policy.LC1LedgerValid(f.player),false);f.run();assert.equal(f.policy.stage,5);
  const unknown=fixture({ranks:{[other]:1}});unknown.extraRefusal=[other,"UNKNOWN"];unknown.run();
  assert.equal(unknown.policy.stage,5);assert.equal(unknown.sales.length,0);
});
test("already-completed and pre-Tower saves, equipment busy, and delayed Hands attachment",()=>{
  const f=fixture({ranks:{[chrome]:3},gear:[[0,2,"bone"],[1,1,"hand"]]});
  f.active=false;f.run();assert.deepEqual(f.moves,[]);f.active=true;f.fitBusy=true;f.run();assert.deepEqual(f.moves,[]);
  assert.equal(f.equip.PTFRR1RemovalReady("hand"),false);f.fitBusy=false;f.inv.get("hand").locked=true;
  assert.equal(f.equip.PTFRR1RemovalReady("hand"),false);f.inv.get("hand").locked=false;assert.equal(f.equip.PTFRR1RemovalReady("hand"),true);
  const old=fixture();old.policy.stage=4;old.run();finished(old);assert.deepEqual(old.sales,[]);assert.deepEqual(old.moves,[]);
});
test("early Hands cleanup delegates only the fitted, purchased-perk slot and still verifies treatment",()=>{
  const slots=stockSlots();slots[1].push(always());
  const f=fixture({slots,ranks:{[ambi]:1},gear:[[1,0,"base"],[1,1,"locked",{locked:true}],[1,2,"extra"]],fullHandoff:true});
  f.policy.enabled=false;
  assert.deepEqual(f.equip.PTFRPendingCyberwareRemoval(),["base","extra"]);
  assert.equal(f.cyberware.Suppresses(f.player,"locked"),true);
  assert.equal(f.cyberware.Suppresses(f.player,"base"),false);
  f.facts.PTFRPA2_Prepared=1;
  assert.deepEqual(f.equip.PTFRPendingCyberwareRemoval(),["base","locked","extra"]);
  f.policy.enabled=true;
  assert.deepEqual(f.equip.PTFRPendingCyberwareRemoval(),["base","extra"]);
  assert.equal(f.equip.PTFRR1RemovalReady("locked"),false);
  f.equip.m_equipment.equipAreas[1].equipSlots[0].itemID=null;
  f.equip.m_equipment.equipAreas[1].equipSlots[2].itemID=null;
  f.run();assert.equal(f.chromePolicy.PTFRR2Ready(f.player),false);assert.equal(f.policy.stage,1);
  f.treated.add("locked");assert.ok(f.chromePolicy.PTFRR2Ready(f.player));f.run();finished(f,true);
  assert.equal(f.idAt(1,1),"locked");assert.equal(f.points,4);
  f.inv.get("locked").locked=false;f.run();finished(f);assert.deepEqual(f.moves,["locked"]);assert.equal(f.points,5);
});
test("an unchanged native unequip refusal can settle, reload, and later refund without moving other equipment",()=>{
  const gear=[[1,1,"hand"]];
  const f=fixture({ranks:{[ambi]:1},gear,fullHandoff:true});f.treated.add("hand");f.decline=true;
  f.run();finished(f,true);assert.equal(f.idAt(1,1),"hand");assert.equal(f.points,4);assert.deepEqual(f.moves,[]);
  const g=fixture({saved:f.save(),gear,fullHandoff:true});g.treated.add("hand");
  g.run();finished(g);assert.equal(g.idAt(1,1),null);assert.deepEqual(g.moves,["hand"]);assert.equal(g.points,5);
});
test("ordinary handoff waits for live eligibility, spaces out no-op retries, and stops on damaged parts",()=>{
  const f=fixture({gear:[[1,0,"standard",{locked:true}]],fullHandoff:true});
  const tick=(seconds)=>{f.seconds=seconds;f.chromePolicy.OnCyberwareTreatmentStep({epoch:1});};
  tick(0);assert.deepEqual(f.checks,[]);assert.deepEqual(f.chromePolicy.attempts,[]);
  f.inv.get("standard").locked=false;f.decline=true;tick(1);tick(2);
  assert.deepEqual(f.checks,["standard"]);assert.deepEqual(f.chromePolicy.attempts,["standard"]);
  f.decline=false;tick(10);assert.equal(f.idAt(1,0),"standard");tick(11);tick(12);tick(13);
  assert.deepEqual(f.checks,["standard","standard"]);assert.equal(f.idAt(1,0),null);assert.ok(f.chromePolicy.PTFRR2Ready(f.player));
  const g=fixture({gear:[[1,0,"ordinary"]]});g.partsDamage=true;
  g.chromePolicy.OnCyberwareTreatmentStep({epoch:1});assert.equal(g.chromePolicy.fault,true);
  g.chromePolicy.OnCyberwareTreatmentStep({epoch:1});assert.deepEqual(g.checks,["ordinary"]);
});
test("manual and forced sale hooks protect only pending ranks and leave unrelated sales available",()=>{
  const f=fixture({ranks:{[renaissance]:1},capacity:[renaissance]});f.run();finished(f,true);
  for(const name of ["SellNewPerk","ForceSellNewPerk"]){
    const sold={value:8};assert.equal(f.sellHook(name)(renaissance,sold),false);assert.equal(sold.value,0);
    assert.equal(f.sellHook(name)(other,sold),true);
  }
  f.policy.inflight=true;f.policy.mutation=true;f.policy.selected=renaissance;
  assert.equal(f.sellHook("SellNewPerk")(renaissance,{}),true);
  assert.equal(f.sellHook("ForceSellNewPerk")(renaissance,{}),false);
  const step=body(r1,"OnCyberwareTreatmentStep");
  assert.ok(step.indexOf("if !data.PTFRR1RemovalReady(ids[i])") < step.indexOf("ArrayPush(this.attempts, ids[i])"));
});
console.log(passed+" fixture groups passed");
