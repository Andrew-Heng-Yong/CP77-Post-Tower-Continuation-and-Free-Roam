module PTFR.RestrictionsR2
import PTFR.RestrictionsR1.*
import PTFR.RestrictionsR3.*

// ORIGINAL: r6/scripts/PTFR_PreAlpha/PTFR_Restrictions_R2/BodyCatalogue.reds
// Read-only compatibility boundary for the audited stock 2.31 modern Body tree.
// This validates identity, ownership, rank counts, tiers and ordered dependencies;
// it does not establish effect teardown or live stat-pool behavior.
public abstract class BodyCatalogue {

  public static func Types() -> array<gamedataNewPerkType> {
    let result: array<gamedataNewPerkType>;
    ArrayPush(result, gamedataNewPerkType.Body_Central_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Body_Central_Perk_1_1);
    ArrayPush(result, gamedataNewPerkType.Body_Central_Perk_1_2);
    ArrayPush(result, gamedataNewPerkType.Body_Central_Perk_1_3);
    ArrayPush(result, gamedataNewPerkType.Body_Central_Perk_1_4);
    ArrayPush(result, gamedataNewPerkType.Body_Right_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Body_Left_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Body_Left_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Body_Left_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Body_Left_Perk_2_4);
    ArrayPush(result, gamedataNewPerkType.Body_Right_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Body_Right_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Body_Right_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Body_Right_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Body_Right_Perk_2_4);
    ArrayPush(result, gamedataNewPerkType.Body_Left_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Body_Left_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Body_Left_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Body_Left_Perk_3_3);
    ArrayPush(result, gamedataNewPerkType.Body_Left_Perk_3_4);
    ArrayPush(result, gamedataNewPerkType.Body_Inbetween_Left_3);
    ArrayPush(result, gamedataNewPerkType.Body_Central_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Body_Central_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Body_Central_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Body_Central_Perk_3_4);
    ArrayPush(result, gamedataNewPerkType.Body_Inbetween_Right_3);
    ArrayPush(result, gamedataNewPerkType.Body_Right_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Body_Right_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Body_Right_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Body_Master_Perk_1);
    ArrayPush(result, gamedataNewPerkType.Body_Master_Perk_2);
    ArrayPush(result, gamedataNewPerkType.Body_Master_Perk_3);
    ArrayPush(result, gamedataNewPerkType.Body_Master_Perk_5);
    return result;
  }

  public static func IsBody(type: gamedataNewPerkType) -> Bool {
    let record: ref<NewPerk_Record>;
    let attribute: wref<AttributeData_Record>;
    if EnumInt(type) < 0 || EnumInt(type) >= EnumInt(gamedataNewPerkType.Count) {
      return false;
    };
    record = RPGManager.GetNewPerkRecord(type);
    if !IsDefined(record) {
      return false;
    };
    attribute = record.Attribute();
    return IsDefined(attribute) && Equals(attribute.Type(), gamedataAttributeDataType.BodyAttributeData) && attribute.GetID() == t"NewPerks.BodyAttributeData";
  }

  public static func ExpectedRanks(type: gamedataNewPerkType) -> Int32 {
    switch type {
      case gamedataNewPerkType.Body_Central_Milestone_1:
        return 1;
      case gamedataNewPerkType.Body_Central_Perk_1_1:
        return 1;
      case gamedataNewPerkType.Body_Central_Perk_1_2:
        return 1;
      case gamedataNewPerkType.Body_Central_Perk_1_3:
        return 1;
      case gamedataNewPerkType.Body_Central_Perk_1_4:
        return 1;
      case gamedataNewPerkType.Body_Right_Milestone_1:
        return 1;
      case gamedataNewPerkType.Body_Left_Milestone_2:
        return 2;
      case gamedataNewPerkType.Body_Left_Perk_2_1:
        return 1;
      case gamedataNewPerkType.Body_Left_Perk_2_3:
        return 1;
      case gamedataNewPerkType.Body_Left_Perk_2_4:
        return 1;
      case gamedataNewPerkType.Body_Right_Milestone_2:
        return 2;
      case gamedataNewPerkType.Body_Right_Perk_2_1:
        return 1;
      case gamedataNewPerkType.Body_Right_Perk_2_2:
        return 1;
      case gamedataNewPerkType.Body_Right_Perk_2_3:
        return 1;
      case gamedataNewPerkType.Body_Right_Perk_2_4:
        return 1;
      case gamedataNewPerkType.Body_Left_Milestone_3:
        return 3;
      case gamedataNewPerkType.Body_Left_Perk_3_1:
        return 1;
      case gamedataNewPerkType.Body_Left_Perk_3_2:
        return 1;
      case gamedataNewPerkType.Body_Left_Perk_3_3:
        return 1;
      case gamedataNewPerkType.Body_Left_Perk_3_4:
        return 1;
      case gamedataNewPerkType.Body_Inbetween_Left_3:
        return 1;
      case gamedataNewPerkType.Body_Central_Milestone_3:
        return 3;
      case gamedataNewPerkType.Body_Central_Perk_3_1:
        return 1;
      case gamedataNewPerkType.Body_Central_Perk_3_2:
        return 1;
      case gamedataNewPerkType.Body_Central_Perk_3_4:
        return 1;
      case gamedataNewPerkType.Body_Inbetween_Right_3:
        return 1;
      case gamedataNewPerkType.Body_Right_Milestone_3:
        return 3;
      case gamedataNewPerkType.Body_Right_Perk_3_1:
        return 1;
      case gamedataNewPerkType.Body_Right_Perk_3_2:
        return 1;
      case gamedataNewPerkType.Body_Master_Perk_1:
        return 1;
      case gamedataNewPerkType.Body_Master_Perk_2:
        return 1;
      case gamedataNewPerkType.Body_Master_Perk_3:
        return 1;
      case gamedataNewPerkType.Body_Master_Perk_5:
        return 1;
      default:
        return 0;
    };
  }

  public static func ExpectedThreshold(type: gamedataNewPerkType) -> Int32 {
    switch type {
      case gamedataNewPerkType.Body_Central_Milestone_1:
        return 4;
      case gamedataNewPerkType.Body_Central_Perk_1_1:
        return 4;
      case gamedataNewPerkType.Body_Central_Perk_1_2:
        return 4;
      case gamedataNewPerkType.Body_Central_Perk_1_3:
        return 4;
      case gamedataNewPerkType.Body_Central_Perk_1_4:
        return 4;
      case gamedataNewPerkType.Body_Right_Milestone_1:
        return 4;
      case gamedataNewPerkType.Body_Left_Milestone_2:
        return 9;
      case gamedataNewPerkType.Body_Left_Perk_2_1:
        return 9;
      case gamedataNewPerkType.Body_Left_Perk_2_3:
        return 9;
      case gamedataNewPerkType.Body_Left_Perk_2_4:
        return 9;
      case gamedataNewPerkType.Body_Right_Milestone_2:
        return 9;
      case gamedataNewPerkType.Body_Right_Perk_2_1:
        return 9;
      case gamedataNewPerkType.Body_Right_Perk_2_2:
        return 9;
      case gamedataNewPerkType.Body_Right_Perk_2_3:
        return 9;
      case gamedataNewPerkType.Body_Right_Perk_2_4:
        return 9;
      case gamedataNewPerkType.Body_Left_Milestone_3:
        return 15;
      case gamedataNewPerkType.Body_Left_Perk_3_1:
        return 15;
      case gamedataNewPerkType.Body_Left_Perk_3_2:
        return 15;
      case gamedataNewPerkType.Body_Left_Perk_3_3:
        return 15;
      case gamedataNewPerkType.Body_Left_Perk_3_4:
        return 15;
      case gamedataNewPerkType.Body_Inbetween_Left_3:
        return 15;
      case gamedataNewPerkType.Body_Central_Milestone_3:
        return 15;
      case gamedataNewPerkType.Body_Central_Perk_3_1:
        return 15;
      case gamedataNewPerkType.Body_Central_Perk_3_2:
        return 15;
      case gamedataNewPerkType.Body_Central_Perk_3_4:
        return 15;
      case gamedataNewPerkType.Body_Inbetween_Right_3:
        return 15;
      case gamedataNewPerkType.Body_Right_Milestone_3:
        return 15;
      case gamedataNewPerkType.Body_Right_Perk_3_1:
        return 15;
      case gamedataNewPerkType.Body_Right_Perk_3_2:
        return 15;
      case gamedataNewPerkType.Body_Master_Perk_1:
        return 20;
      case gamedataNewPerkType.Body_Master_Perk_2:
        return 20;
      case gamedataNewPerkType.Body_Master_Perk_3:
        return 20;
      case gamedataNewPerkType.Body_Master_Perk_5:
        return 20;
      default:
        return 0;
    };
  }

  private static func ExpectedDependencies(type: gamedataNewPerkType) -> array<gamedataNewPerkType> {
    let result: array<gamedataNewPerkType>;
    switch type {
      case gamedataNewPerkType.Body_Central_Perk_1_1:
        ArrayPush(result, gamedataNewPerkType.Body_Central_Milestone_1);
        return result;
      case gamedataNewPerkType.Body_Central_Perk_1_2:
        ArrayPush(result, gamedataNewPerkType.Body_Central_Milestone_1);
        return result;
      case gamedataNewPerkType.Body_Central_Perk_1_3:
        ArrayPush(result, gamedataNewPerkType.Body_Central_Milestone_1);
        return result;
      case gamedataNewPerkType.Body_Central_Perk_1_4:
        ArrayPush(result, gamedataNewPerkType.Body_Central_Milestone_1);
        return result;
      case gamedataNewPerkType.Body_Left_Perk_2_1:
        ArrayPush(result, gamedataNewPerkType.Body_Left_Milestone_2);
        return result;
      case gamedataNewPerkType.Body_Left_Perk_2_3:
        ArrayPush(result, gamedataNewPerkType.Body_Left_Milestone_2);
        return result;
      case gamedataNewPerkType.Body_Left_Perk_2_4:
        ArrayPush(result, gamedataNewPerkType.Body_Left_Milestone_2);
        return result;
      case gamedataNewPerkType.Body_Right_Perk_2_1:
        ArrayPush(result, gamedataNewPerkType.Body_Right_Milestone_2);
        return result;
      case gamedataNewPerkType.Body_Right_Perk_2_2:
        ArrayPush(result, gamedataNewPerkType.Body_Right_Milestone_2);
        return result;
      case gamedataNewPerkType.Body_Right_Perk_2_3:
        ArrayPush(result, gamedataNewPerkType.Body_Right_Milestone_2);
        return result;
      case gamedataNewPerkType.Body_Right_Perk_2_4:
        ArrayPush(result, gamedataNewPerkType.Body_Right_Milestone_2);
        return result;
      case gamedataNewPerkType.Body_Left_Milestone_3:
        ArrayPush(result, gamedataNewPerkType.Body_Left_Milestone_2);
        return result;
      case gamedataNewPerkType.Body_Left_Perk_3_1:
        ArrayPush(result, gamedataNewPerkType.Body_Left_Milestone_3);
        return result;
      case gamedataNewPerkType.Body_Left_Perk_3_2:
        ArrayPush(result, gamedataNewPerkType.Body_Left_Milestone_3);
        return result;
      case gamedataNewPerkType.Body_Left_Perk_3_3:
        ArrayPush(result, gamedataNewPerkType.Body_Left_Milestone_3);
        return result;
      case gamedataNewPerkType.Body_Left_Perk_3_4:
        ArrayPush(result, gamedataNewPerkType.Body_Left_Milestone_3);
        return result;
      case gamedataNewPerkType.Body_Inbetween_Left_3:
        ArrayPush(result, gamedataNewPerkType.Body_Central_Perk_3_2);
        ArrayPush(result, gamedataNewPerkType.Body_Left_Perk_3_1);
        return result;
      case gamedataNewPerkType.Body_Central_Milestone_3:
        ArrayPush(result, gamedataNewPerkType.Body_Central_Milestone_1);
        return result;
      case gamedataNewPerkType.Body_Central_Perk_3_1:
        ArrayPush(result, gamedataNewPerkType.Body_Central_Milestone_3);
        return result;
      case gamedataNewPerkType.Body_Central_Perk_3_2:
        ArrayPush(result, gamedataNewPerkType.Body_Central_Milestone_3);
        return result;
      case gamedataNewPerkType.Body_Central_Perk_3_4:
        ArrayPush(result, gamedataNewPerkType.Body_Central_Milestone_3);
        return result;
      case gamedataNewPerkType.Body_Inbetween_Right_3:
        ArrayPush(result, gamedataNewPerkType.Body_Central_Perk_3_1);
        ArrayPush(result, gamedataNewPerkType.Body_Right_Perk_3_2);
        return result;
      case gamedataNewPerkType.Body_Right_Milestone_3:
        ArrayPush(result, gamedataNewPerkType.Body_Right_Milestone_2);
        return result;
      case gamedataNewPerkType.Body_Right_Perk_3_1:
        ArrayPush(result, gamedataNewPerkType.Body_Right_Milestone_3);
        return result;
      case gamedataNewPerkType.Body_Right_Perk_3_2:
        ArrayPush(result, gamedataNewPerkType.Body_Right_Milestone_3);
        return result;
      case gamedataNewPerkType.Body_Master_Perk_1:
        ArrayPush(result, gamedataNewPerkType.Body_Left_Milestone_3);
        return result;
      case gamedataNewPerkType.Body_Master_Perk_2:
        ArrayPush(result, gamedataNewPerkType.Body_Left_Milestone_3);
        return result;
      case gamedataNewPerkType.Body_Master_Perk_3:
        ArrayPush(result, gamedataNewPerkType.Body_Central_Milestone_3);
        return result;
      case gamedataNewPerkType.Body_Master_Perk_5:
        ArrayPush(result, gamedataNewPerkType.Body_Right_Milestone_3);
        return result;
      default:
        return result;
    };
  }

  public static func Valid() -> Bool {
    let body: ref<AttributeData_Record>;
    let bodyStat: wref<Attribute_Record>;
    let roster: array<gamedataNewPerkType>;
    let expected: ref<NewPerk_Record>;
    let actual: wref<NewPerk_Record>;
    let attribute: wref<AttributeData_Record>;
    let tier: wref<NewPerkTier_Record>;
    let level: wref<NewPerkLevelData_Record>;
    let requires: array<wref<NewPerk_Record>>;
    let expectedRequires: array<gamedataNewPerkType>;
    let dependency: ref<NewPerk_Record>;
    let type: gamedataNewPerkType;
    let i: Int32;
    let j: Int32;
    if EnumInt(gamedataNewPerkType.Count) != 194 {
      return false;
    };
    body = RPGManager.GetAttributeDataRecord(gamedataAttributeDataType.BodyAttributeData);
    if !IsDefined(body) {
      return false;
    };
    bodyStat = body.Attribute();
    if body.GetID() != t"NewPerks.BodyAttributeData" || NotEquals(body.Type(), gamedataAttributeDataType.BodyAttributeData) || !IsDefined(bodyStat) {
      return false;
    };
    if bodyStat.GetID() != t"BaseStats.Strength" {
      return false;
    };
    roster = BodyCatalogue.Types();
    if body.GetPerksCount() != 33 || ArraySize(roster) != 33 {
      return false;
    };
    i = 0;
    while i < ArraySize(roster) {
      type = roster[i];
      expected = RPGManager.GetNewPerkRecord(type);
      actual = body.GetPerksItem(i);
      if !IsDefined(expected) || !IsDefined(actual) {
        return false;
      };
      if expected.GetID() != TDBID.Create("NewPerks." + EnumValueToString("gamedataNewPerkType", Cast<Int64>(EnumInt(type)))) || actual.GetID() != expected.GetID() || NotEquals(actual.Type(), type) || NotEquals(expected.Type(), type) {
        return false;
      };
      attribute = actual.Attribute();
      tier = actual.Tier();
      if !IsDefined(attribute) || !IsDefined(tier) {
        return false;
      };
      if attribute.GetID() != body.GetID() || NotEquals(attribute.Type(), gamedataAttributeDataType.BodyAttributeData) || actual.GetLevelsCount() != BodyCatalogue.ExpectedRanks(type) || tier.RequiredAttributePoints() != BodyCatalogue.ExpectedThreshold(type) {
        return false;
      };
      j = 0;
      while j < actual.GetLevelsCount() {
        level = actual.GetLevelsItem(j);
        if !IsDefined(level) {
          return false;
        };
        j += 1;
      };
      expectedRequires = BodyCatalogue.ExpectedDependencies(type);
      ArrayClear(requires);
      actual.RequiresPerks(requires);
      if ArraySize(requires) != ArraySize(expectedRequires) {
        return false;
      };
      j = 0;
      while j < ArraySize(requires) {
        dependency = RPGManager.GetNewPerkRecord(expectedRequires[j]);
        if !IsDefined(requires[j]) || !IsDefined(dependency) {
          return false;
        };
        if requires[j].GetID() != dependency.GetID() || NotEquals(requires[j].Type(), expectedRequires[j]) {
          return false;
        };
        j += 1;
      };
      i += 1;
    };

    // Native rank selling scans dependents only within the owning attribute.
    // Refuse any cross-tree dependency on Body, even if currently unpurchased.
    // The installed stock audit verified all 194 current enum records exist and no
    // non-Body record depends on Body. Do not silently accept an extended graph.
    i = 0;
    while i < EnumInt(gamedataNewPerkType.Count) {
      type = IntEnum<gamedataNewPerkType>(i);
      expected = RPGManager.GetNewPerkRecord(type);
      if !IsDefined(expected) {
        return false;
      };
      if expected.GetID() != TDBID.Create("NewPerks." + EnumValueToString("gamedataNewPerkType", Cast<Int64>(i))) || NotEquals(expected.Type(), type) {
        return false;
      };
      attribute = expected.Attribute();
      if !IsDefined(attribute) {
        return false;
      };
      if NotEquals(Equals(attribute.Type(), gamedataAttributeDataType.BodyAttributeData), ArrayContains(roster, type)) {
        return false;
      };
      ArrayClear(requires);
      expected.RequiresPerks(requires);
      j = 0;
      while j < ArraySize(requires) {
        if !IsDefined(requires[j]) {
          return false;
        };
        if EnumInt(requires[j].Type()) < 0 || EnumInt(requires[j].Type()) >= EnumInt(gamedataNewPerkType.Count) {
          return false;
        };
        dependency = RPGManager.GetNewPerkRecord(requires[j].Type());
        if !IsDefined(dependency) || dependency.GetID() != requires[j].GetID() {
          return false;
        };
        if !ArrayContains(roster, type) && ArrayContains(roster, requires[j].Type()) {
          return false;
        };
        j += 1;
      };
      i += 1;
    };
    return true;
  }
}

// ORIGINAL: r6/scripts/PTFR_PreAlpha/PTFR_Restrictions_R2/BodyPolicy.reds
// Opt-in, save-local, one-way progression migration. No Health/Stamina writes.
public class BodyPolicy extends ScriptableSystem {
  private persistent let enabled: Bool;
  private persistent let schema: Int32;
  private persistent let stage: Int32; // 0 unused, 1 admission, 2 refund, 3 settle, 4 done, 5 fault
  private persistent let inflight: Bool;
  private persistent let expected: BodySnapshot;
  private persistent let refundedRanks: Int32;
  private persistent let refundedAttributes: Int32;
  private persistent let startingBody: Int32;
  private persistent let startingRanks: Int32;
  // Defaults false in existing schema-1 saves. Explicit command opts them in.
  private persistent let relicEnabled: Bool;
  private persistent let refundedRelicRanks: Int32;
  private persistent let refundedRelicPoints: Int32;
  private persistent let startingRelicRanks: Int32;
  private let beforeVitals: String;
  private let afterVitals: String;
  private let detail: String;
  private let audit: String;
  private let running: Bool;
  private let epoch: Int32;
  private let queued: Bool;
  private let actor: wref<PlayerPuppet>;
  private let warmup: Int32;
  private let readyTicks: Int32;
  private let settleTicks: Int32;
  private let lc1StableSince: Float;
  private let previousHealth: Float;
  private let previousStamina: Float;
  private let previousHealthPool: Float;
  private let previousStaminaPool: Float;
  private let mutation: Int32; // 1 Body perk, 2 Body reset/relock, 3 Relic perk
  private let selected: gamedataNewPerkType;

  public static func Get(game: GameInstance) -> ref<BodyPolicy> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"PTFR.RestrictionsR2.BodyPolicy") as BodyPolicy;
  }
  public static func BlockBody(owner: ref<GameObject>) -> Bool {
    if !IsDefined(owner) || !CyberwarePolicy.Active(owner) { return false; }
    let policy = BodyPolicy.Get(owner.GetGame());
    return IsDefined(policy) && policy.enabled;
  }
  public static func Busy(owner: ref<GameObject>) -> Bool {
    if ProfilePolicy.Busy(owner) { return true; }
    if !BodyPolicy.BlockBody(owner) { return false; }
    let policy = BodyPolicy.Get(owner.GetGame());
    return policy.stage >= 1 && policy.stage <= 3;
  }
  public static func BlockRelic(owner: ref<GameObject>) -> Bool {
    return BodyPolicy.BlockBody(owner) && BodyPolicy.Get(owner.GetGame()).relicEnabled;
  }
  public static func OwnMutation(owner: ref<GameObject>) -> Bool {
    if !IsDefined(owner) { return false; }
    let policy = BodyPolicy.Get(owner.GetGame());
    return IsDefined(policy) && policy.inflight && policy.actor == owner && policy.mutation > 0;
  }
  public static func OwnPerk(owner: ref<GameObject>, perk: gamedataNewPerkType) -> Bool {
    if ProfilePolicy.OwnPerk(owner, perk) { return true; }
    if !BodyPolicy.OwnMutation(owner) { return false; }
    let policy = BodyPolicy.Get(owner.GetGame());
    return (policy.mutation == 1 || (policy.mutation == 3 && policy.relicEnabled)) && Equals(policy.selected, perk);
  }
  public static func OwnRelicPerk(owner: ref<GameObject>, perk: gamedataNewPerkType) -> Bool {
    return BodyPolicy.OwnPerk(owner, perk) && BodyPolicy.BlockRelic(owner) && BodyPolicy.Get(owner.GetGame()).mutation == 3;
  }
  public static func OwnBodyReset(owner: ref<GameObject>) -> Bool {
    if !BodyPolicy.OwnMutation(owner) { return false; }
    return BodyPolicy.Get(owner.GetGame()).mutation == 2;
  }
  public static func Safe(player: ref<PlayerPuppet>) -> Bool {
    if !IsDefined(player) || !IsDefined(EquipmentSystem.GetData(player)) { return false; }
    if !CyberwarePolicy.Safe(player) { return false; }
    let pools = GameInstance.GetStatPoolsSystem(player.GetGame());
    // Do not respec during Adrenaline; native rank-sale owner events still run.
    return pools.GetStatPoolValue(Cast<StatsObjectID>(player.GetEntityID()), gamedataStatPoolType.Overshield, false) <= 0.00;
  }
  private func OnAttach() -> Void {
    this.running = true;
    this.Restored();
  }
  private func OnDetach() -> Void {
    this.running = false; this.epoch += 1; this.queued = false;
    this.actor = null; this.mutation = 0;
  }
  public func Restored() -> Void {
    this.epoch += 1; this.queued = false; this.actor = null; this.mutation = 0;
    this.warmup = 4; this.readyTicks = 0; this.settleTicks = 0; this.lc1StableSince = -1.0;
    if this.stage != 0 && this.schema != 1 { this.Fail("Unsupported saved migration schema; no replay."); }
    if this.stage == 4 { this.detail = "Previously completed; Measure() reads current HP/stamina without changing them."; }
    if this.stage == 5 { this.detail = "STOPPED in this save. No replay; consult the log or use the pre-test save."; }
    if this.inflight { this.Fail("Interrupted mutation journal. No replay or compensation; use the pre-test save."); }
    if this.running { this.Schedule(); }
  }
  private func LC1Interval() -> Float {
    // Only acknowledged refund work accelerates. Load/admission settling stays 1s.
    if this.warmup==0 && !this.queued && !this.inflight && (this.stage==2 || (this.stage==3 && this.relicEnabled && RelicCatalogue.Total(this.expected)>0)) { return 0.25; }
    return 1.0;
  }
  public func LC1Progress() -> String { return "Body ranks: "+ToString(this.refundedRanks)+" / "+ToString(this.startingRanks)+"; Relic ranks: "+ToString(this.refundedRelicRanks)+" / "+ToString(this.startingRelicRanks); }
  private func Schedule() -> Void {
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(BodyTick.Create(this, this.epoch), this.LC1Interval(), false);
  }
  public func Poll(epoch: Int32) -> Void {
    if !this.running || this.epoch != epoch { return; }
    this.Schedule();
    if !this.enabled || this.stage == 5 || this.queued { return; }
    let player = GameInstance.GetPlayerSystem(this.GetGameInstance()).GetLocalPlayerMainGameObject() as PlayerPuppet;
    if !IsDefined(player) { return; }
    if this.actor != player {
      this.actor = player; this.warmup = 4; this.readyTicks = 0; this.settleTicks = 0; this.lc1StableSince = -1.0;
    }
    if this.warmup > 0 { this.warmup -= 1; return; }
    if !BodyPolicy.BlockBody(player) { this.detail = "Inactive profile; refunded progression is not restored."; return; }
    if !BodyPolicy.Safe(player) {
      this.readyTicks = 0; this.settleTicks = 0; this.lc1StableSince = -1.0;
      this.detail = "Waiting: close menus, holster, leave combat/scene/workspot; no Overshield."; return;
    }
    let request = new BodyStep();
    request.epoch = this.epoch; request.player = player;
    this.queued = true;
    this.QueueRequest(request);
  }
  private func OnBodyStep(request: ref<BodyStep>) -> Void {
    if request.epoch != this.epoch { return; }
    this.queued = false;
    if !this.running || this.stage == 5 || !this.enabled || this.actor != request.player { return; }
    let player = request.player;
    if GameInstance.GetPlayerSystem(this.GetGameInstance()).GetLocalPlayerMainGameObject() != player ||
      !BodyPolicy.BlockBody(player) || !BodyPolicy.Safe(player) { return; }
    let chrome = CyberwarePolicy.Get(this.GetGameInstance());
    if !IsDefined(chrome) || !chrome.PTFRR2Healthy() {
      this.Fail("Cyberware policy fault; Body transaction stopped."); return;
    }
    if !chrome.PTFRR2Ready(player) {
      this.readyTicks = 0; this.settleTicks = 0; this.lc1StableSince = -1.0;
      this.detail = "Waiting for restricted cyberware removal and native equipment settling."; return;
    }
    let data = PlayerDevelopmentSystem.GetData(player);
    if !IsDefined(data) { this.Fail("Player development data unavailable."); return; }
    let current = data.PTFRR2Snapshot();
    if !current.valid || (this.stage != 4 && !BodyCatalogue.Valid()) { this.Fail("Unsupported progression ledger or modified Body catalogue."); return; }
    if this.relicEnabled && !RelicCatalogue.Valid() { this.Fail("Unsupported Relic catalogue; refund stopped."); return; }
    if this.stage == 4 {
      // A completed migration is never replayed, even if something else edits Body.
      if current.body != 3 || BodyPolicy.Total(current) != 0 || (this.relicEnabled && RelicCatalogue.Total(current) != 0) {
        this.Fail("Restricted attributes/perks changed after completion. Automatic repeat refund refused.");
      }
      return;
    }
    if this.stage == 1 {
      this.readyTicks += 1;
      if this.readyTicks < 3 { return; }
      if !data.PTFRR2CanResetBody() || !BodyPolicy.Headroom(current) { this.Fail("Body reset preflight failed: stored/live value, unit costs or attribute ledger."); return; }
      if this.relicEnabled && !RelicCatalogue.Headroom(current) { this.Fail("Relic point refund would overflow."); return; }
      this.expected = current;
      this.startingBody = current.body; this.startingRanks = BodyPolicy.Total(current);
      if this.relicEnabled { this.startingRelicRanks = RelicCatalogue.Total(current); }
      this.beforeVitals = this.Measure(); this.stage = 2;
      this.Note("Started: Body " + ToString(this.startingBody) + ", purchased Body ranks " + ToString(this.startingRanks) + ". " + this.beforeVitals);
      return;
    }
    if !BodyPolicy.Same(this.expected, current, -1, false) {
      this.Fail("Progression changed outside the expected step. No compensation or replay performed."); return;
    }
    if this.stage == 3 {
      if this.relicEnabled && RelicCatalogue.Total(current) > 0 { this.RefundRelicOne(player, data); return; }
      this.Settle(player); return;
    }
    if this.stage != 2 || this.inflight { this.Fail("Unexpected migration stage or outstanding mutation."); return; }
    if BodyPolicy.Total(current) > 0 { this.RefundOne(player, data); return; }
    this.ResetBody(player, data);
  }
  private func RefundOne(player: ref<PlayerPuppet>, data: ref<PlayerDevelopmentData>) -> Void {
    let types = BodyCatalogue.Types();
    let i = 0;
    while i < ArraySize(types) {
      let perk = types[i];
      let index = EnumInt(perk);
      if this.expected.perkRanks[index] > 0 && data.CheckIfAllnewPerkParentSold(perk) {
        let result = PlayerDevelopmentSystem.CanSellNewPerk(player, perk);
        if !result.success { this.Fail("Native perk refund admission refused."); return; }
        this.selected = perk; this.inflight = true; this.mutation = 1;
        // The native system method queues the normal owner/UI event synchronously.
        // No independently queued native mutation survives this journal step.
        let sold = PlayerDevelopmentSystem.GetInstance(player).PTFRR2SellBodyPerk(player, perk);
        this.mutation = 0;
        let after = data.PTFRR2Snapshot();
        if !sold || !BodyPolicy.Same(this.expected, after, index, false) {
          this.Fail("Perk rank/point/effect-path acknowledgement failed; no retry."); return;
        }
        this.expected = after; this.refundedRanks += 1; this.inflight = false;
        let notification = new SellNewPerk(); notification.Set(player, perk);
        UIInventoryScriptableSystem.GetInstance(player.GetGame()).QueueRequest(notification);
        data.PTFRR2PublishUI();
        this.Note("Refunded one " + EnumValueToString("gamedataNewPerkType", Cast<Int64>(index)) + " rank. Total " + ToString(this.refundedRanks) + "/" + ToString(this.startingRanks));
        return;
      }
      i += 1;
    }
    this.Fail("No ordinary dependency-safe Body refund available; force-selling refused.");
  }
  private func ResetBody(player: ref<PlayerPuppet>, data: ref<PlayerDevelopmentData>) -> Void {
    if !data.PTFRR2CanResetBody() { this.Fail("Body reset preflight no longer valid."); return; }
    let refund = this.expected.body - 3;
    this.inflight = true; this.mutation = 2;
    let reset = data.PTFRR2ResetBody();
    if reset { reset = data.PTFRR2RelockBody(); }
    this.mutation = 0;
    let after = data.PTFRR2Snapshot();
    if !reset || !BodyPolicy.Same(this.expected, after, -1, true) || BodyPolicy.Total(after) != 0 {
      this.Fail("Body reset/attribute accounting acknowledgement failed; no retry."); return;
    }
    this.expected = after; this.refundedAttributes += refund; this.inflight = false;
    this.stage = 3; this.settleTicks = 0; this.lc1StableSince = -1.0;
    data.PTFRR2PublishUI();
    this.Note("Body is 3. Refunded attribute points: " + ToString(this.refundedAttributes) + ". Waiting for native HP/stamina maxima to settle.");
  }
  private func RefundRelicOne(player: ref<PlayerPuppet>, data: ref<PlayerDevelopmentData>) -> Void {
    if this.inflight || !this.relicEnabled || this.stage != 3 || !RelicCatalogue.Headroom(this.expected) {
      this.Fail("Invalid Relic refund stage, journal or point headroom."); return;
    }
    let types = RelicCatalogue.Types();
    let i = 0;
    while i < ArraySize(types) {
      let perk = types[i];
      let index = EnumInt(perk);
      if this.expected.perkRanks[index] > 0 && data.CheckIfAllnewPerkParentSold(perk) {
        let result = PlayerDevelopmentSystem.CanSellNewPerk(player, perk);
        if !result.success { this.Fail("Native Relic refund admission refused."); return; }
        let cost = RelicCatalogue.Cost(perk);
        this.selected = perk; this.inflight = true; this.mutation = 3;
        let sold = PlayerDevelopmentSystem.GetInstance(player).PTFRR2SellRelicPerk(player, perk);
        this.mutation = 0;
        let after = data.PTFRR2Snapshot();
        if !sold || !BodyPolicy.Same(this.expected, after, index, false, cost) {
          this.Fail("Relic rank/point acknowledgement failed; no retry."); return;
        }
        this.expected = after; this.refundedRelicRanks += 1; this.refundedRelicPoints += cost; this.inflight = false;
        this.settleTicks = 0; this.lc1StableSince = -1.0;
        let notification = new SellNewPerk(); notification.Set(player, perk);
        UIInventoryScriptableSystem.GetInstance(player.GetGame()).QueueRequest(notification);
        data.PTFRR2PublishUI();
        this.Note("Refunded Relic perk " + EnumValueToString("gamedataNewPerkType", Cast<Int64>(index)) +
          ". Relic points returned: " + ToString(this.refundedRelicPoints));
        return;
      }
      i += 1;
    }
    this.Fail("No dependency-safe Relic refund available; force-selling refused.");
  }
  private func Settle(player: ref<PlayerPuppet>) -> Void {
    let id = Cast<StatsObjectID>(player.GetEntityID());
    let stats = GameInstance.GetStatsSystem(player.GetGame());
    let pools = GameInstance.GetStatPoolsSystem(player.GetGame());
    let hp = stats.GetStatValue(id, gamedataStatType.Health);
    let stamina = stats.GetStatValue(id, gamedataStatType.Stamina);
    let hpPool = pools.GetStatPoolMaxPointValue(id, gamedataStatPoolType.Health);
    let staminaPool = pools.GetStatPoolMaxPointValue(id, gamedataStatPoolType.Stamina);
    if !(hp > 0.00 && hp < 1000000.00 && stamina > 0.00 && stamina < 1000000.00 &&
      hpPool > 0.00 && hpPool < 1000000.00 && staminaPool > 0.00 && staminaPool < 1000000.00) {
      this.Fail("Invalid HP/stamina measurement; progression not reversed."); return;
    }
    if AbsF(hp - this.previousHealth) < 0.01 && AbsF(stamina - this.previousStamina) < 0.01 &&
      AbsF(hpPool - this.previousHealthPool) < 0.01 && AbsF(staminaPool - this.previousStaminaPool) < 0.01 {
      this.settleTicks += 1;
      if this.lc1StableSince < 0.0 { this.lc1StableSince = EngineTime.ToFloat(GameInstance.GetSimTime(this.GetGameInstance())); }
    } else { this.settleTicks = 0; this.lc1StableSince = -1.0; }
    this.previousHealth = hp; this.previousStamina = stamina;
    this.previousHealthPool = hpPool; this.previousStaminaPool = staminaPool;
    if this.settleTicks < 4 || this.lc1StableSince < 0.0 || EngineTime.ToFloat(GameInstance.GetSimTime(this.GetGameInstance())) - this.lc1StableSince < 4.0 { return; }
    this.afterVitals = this.Measure(); this.stage = 4;
    this.Note("COMPLETE. Native maxima stable for four samples; no direct HP/stamina override. " + this.afterVitals);
  }
  private func Fail(reason: String) -> Void {
    this.mutation = 0; this.stage = 5;
    this.Note("STOPPED: " + reason);
  }
  private func Note(message: String) -> Void {
    this.detail = message; this.audit += message + "\n";
    ModLog(n"PTFR_Restrictions_R2", message);
  }
  public func FullNerfWithoutVitals() -> String {
    return ProfilePolicy.Get(this.GetGameInstance()).FullNerfWithoutVitals();
  }
  public func PTFRR3Complete() -> Bool { return this.enabled && this.relicEnabled && this.stage == 4 && !this.inflight; }
  public func PTFRR3Faulted() -> Bool { return this.stage == 5 || this.inflight; }
  public func PTFRR3StartBodyRelic() -> String {
    if this.stage != 0 {
      if !this.relicEnabled { return this.IncludeRelic(); }
      return "Not replayed. " + this.GetStatus();
    }
    let game = this.GetGameInstance();
    if !CyberwarePolicy.Completed(game) { return "Refused: genuine completed Tower required; no story facts changed."; }
    let player = GameInstance.GetPlayerSystem(game).GetLocalPlayerMainGameObject() as PlayerPuppet;
    if !IsDefined(player) || !BodyPolicy.Safe(player) { return "Refused: normal V in safe gameplay required. Close menus, holster and leave combat/scene/Overshield."; }
    let data = PlayerDevelopmentSystem.GetData(player);
    if !IsDefined(data) { return "Refused: progression not ready."; }
    let snapshot = data.PTFRR2Snapshot();
    if !snapshot.valid || !BodyCatalogue.Valid() || !data.PTFRR2CanResetBody() || !BodyPolicy.Headroom(snapshot) {
      return "Refused: unsupported Body catalogue, progression ledger, effective Body or purchase costs.";
    }
    if !RelicCatalogue.Valid() || !RelicCatalogue.Headroom(snapshot) { return "Refused: unsupported Relic catalogue or point headroom."; }
    let chrome = CyberwarePolicy.Get(game);
    if !IsDefined(chrome) || !chrome.PTFRR2Healthy() { return "Refused: resolve cyberware policy fault first."; }
    let chromeStatus = chrome.Enable();
    if !CyberwarePolicy.Active(player) { return "Refused: " + chromeStatus; }
    this.enabled = true; this.schema = 1; this.stage = 1; this.actor = player; this.relicEnabled = true;
    this.warmup = 4; this.readyTicks = 0;
    this.Note("Queued ONE-WAY Body 3 / Body and Relic perk refunds; cyberware policy enabled. Restricted perk purchases blocked; HP/stamina overrides OFF. Keep menus closed until COMPLETE.");
    return this.GetStatus();
  }
  public func IncludeRelic() -> String {
    if this.relicEnabled { return "Not replayed. " + this.GetStatus(); }
    if !this.enabled || this.schema != 1 || this.stage < 1 || this.stage > 4 || this.inflight {
      return "Refused: an active, non-faulted Body migration with no in-flight step is required.";
    }
    let game = this.GetGameInstance();
    let player = GameInstance.GetPlayerSystem(game).GetLocalPlayerMainGameObject() as PlayerPuppet;
    if !CyberwarePolicy.Completed(game) || !BodyPolicy.BlockBody(player) || !BodyPolicy.Safe(player) {
      return "Refused: completed Tower, active Full Nerf and safe gameplay required.";
    }
    let chrome = CyberwarePolicy.Get(game);
    let data = PlayerDevelopmentSystem.GetData(player);
    if !IsDefined(chrome) || !chrome.PTFRR2Healthy() || !IsDefined(data) { return "Refused: policy or progression unavailable/faulted."; }
    let current = data.PTFRR2Snapshot();
    if !current.valid || !BodyCatalogue.Valid() || !RelicCatalogue.Valid() || !RelicCatalogue.Headroom(current) {
      return "Refused: unsupported progression, perk catalogue or Relic point headroom.";
    }
    if this.stage == 4 {
      if current.body != 3 || BodyPolicy.Total(current) != 0 { return "Refused: completed Body state changed; no repeat refund."; }
      // New Relic extension snapshots current legitimate non-Body progress;
      // it never re-enters Body refund/reset stages or zeroes old refund counts.
      this.expected = current; this.stage = 3;
    } else {
      if this.stage != 1 && !BodyPolicy.Same(this.expected, current, -1, false) { return "Refused: unfinished Body journal has external progression changes."; }
    }
    this.relicEnabled = true; this.startingRelicRanks = RelicCatalogue.Total(current);
    // Retire old queued ticks/steps before extending an existing journal.
    this.epoch += 1; this.queued = false;
    this.actor = player; this.warmup = 4; this.readyTicks = 0; this.settleTicks = 0; this.lc1StableSince = -1.0;
    if this.running { this.Schedule(); }
    this.Note("Relic extension queued. Native Relic points will be refunded; purchases blocked while Full Nerf is active. Body refunds are not replayed.");
    return this.GetStatus();
  }
  public func Measure() -> String {
    return ProfilePolicy.Get(this.GetGameInstance()).Measure();
  }
  public func PTFRR3MeasureNative() -> String {
    let player = GameInstance.GetPlayerSystem(this.GetGameInstance()).GetLocalPlayerMainGameObject() as PlayerPuppet;
    if !IsDefined(player) || player.IsReplacer() { return "No normal player to measure."; }
    let id = Cast<StatsObjectID>(player.GetEntityID());
    let stats = GameInstance.GetStatsSystem(player.GetGame());
    let pools = GameInstance.GetStatPoolsSystem(player.GetGame());
    let data = PlayerDevelopmentSystem.GetData(player);
    if !IsDefined(data) { return "Progression not ready."; }
    let snapshot = data.PTFRR2Snapshot();
    return "Body=" + ToString(snapshot.body) + " HP=" + ToString(pools.GetStatPoolValue(id, gamedataStatPoolType.Health, false)) +
      "/" + ToString(pools.GetStatPoolMaxPointValue(id, gamedataStatPoolType.Health)) + " (max stat=" + ToString(stats.GetStatValue(id, gamedataStatType.Health)) +
      ") Stamina=" + ToString(pools.GetStatPoolValue(id, gamedataStatPoolType.Stamina, false)) + "/" +
      ToString(pools.GetStatPoolMaxPointValue(id, gamedataStatPoolType.Stamina)) + " (max stat=" + ToString(stats.GetStatValue(id, gamedataStatType.Stamina)) +
      ") Attribute unspent=" + ToString(snapshot.attributeUnspent) + " Perk unspent=" + ToString(snapshot.primaryUnspent) +
      " Relic unspent=" + ToString(snapshot.relicUnspent);
  }
  public func GetStatus() -> String {
    let player = GameInstance.GetPlayerSystem(this.GetGameInstance()).GetLocalPlayerMainGameObject() as PlayerPuppet;
    return "Full Nerf R2 stage=" + ToString(this.stage) + " enabled=" + ToString(this.enabled) + " active=" + ToString(BodyPolicy.BlockBody(player)) + " inflight=" + ToString(this.inflight) +
      " Body perk ranks refunded=" + ToString(this.refundedRanks) + " Attribute points refunded=" + ToString(this.refundedAttributes) +
      " Relic enabled=" + ToString(this.relicEnabled) + " Relic perks refunded=" + ToString(this.refundedRelicRanks) +
      "/" + ToString(this.startingRelicRanks) + " Relic points refunded=" + ToString(this.refundedRelicPoints) +
      " | " + this.detail;
  }
  public func GetAudit() -> String { return this.audit; }
  public static func Headroom(snapshot: BodySnapshot) -> Bool {
    // Bounded stock maximum refunds (41 ranks, 17 attributes) cannot overflow.
    return snapshot.valid && snapshot.primaryUnspent <= 2147483606 && snapshot.attributeUnspent <= 2147483630;
  }
  public static func Total(snapshot: BodySnapshot) -> Int32 {
    let types = BodyCatalogue.Types();
    let total = 0;
    let i = 0;
    while i < ArraySize(types) { total += snapshot.perkRanks[EnumInt(types[i])]; i += 1; }
    return total;
  }
  // Compare the entire persistent progression view, allowing ONLY the one native
  // refund delta. Modern Primary.spent intentionally does not decrease on sale.
  public static func Same(a: BodySnapshot, b: BodySnapshot, soldIndex: Int32, reset: Bool, opt relicCost: Int32) -> Bool {
    if !a.valid || !b.valid { return false; }
    if relicCost != 0 && (reset || soldIndex < 0 || soldIndex >= EnumInt(gamedataNewPerkType.Count) ||
      RelicCatalogue.Cost(IntEnum<gamedataNewPerkType>(soldIndex)) != relicCost) { return false; }
    let attributeDelta = reset ? a.body - 3 : 0;
    let rankDelta = soldIndex >= 0 ? 1 : 0;
    let primaryDelta = relicCost == 0 ? rankDelta : 0;
    if b.body != a.body - attributeDelta || AbsF(b.liveBody - Cast<Float>(b.body)) > 0.01 ||
      b.attributeUnspent != a.attributeUnspent + attributeDelta || b.attributeSpent != a.attributeSpent - attributeDelta ||
      b.primaryUnspent != a.primaryUnspent + primaryDelta || b.primarySpent != a.primarySpent ||
      b.relicUnspent != a.relicUnspent + relicCost || b.relicSpent != a.relicSpent { return false; }
    if ArraySize(a.attributes) != ArraySize(b.attributes) || ArraySize(a.devPoints) != ArraySize(b.devPoints) ||
      ArraySize(a.perkRanks) != ArraySize(b.perkRanks) || ArraySize(a.profTypes) != ArraySize(b.profTypes) ||
      ArraySize(a.legacyPerkTypes) != ArraySize(b.legacyPerkTypes) { return false; }
    if ArraySize(a.perkRanks) != EnumInt(gamedataNewPerkType.Count) ||
      ArraySize(a.profTypes) != ArraySize(a.profLevels) || ArraySize(a.profTypes) != ArraySize(a.profXP) || ArraySize(a.profTypes) != ArraySize(a.profSpent) ||
      ArraySize(b.profTypes) != ArraySize(b.profLevels) || ArraySize(b.profTypes) != ArraySize(b.profXP) || ArraySize(b.profTypes) != ArraySize(b.profSpent) ||
      ArraySize(a.legacyPerkTypes) != ArraySize(a.legacyPerkRanks) || ArraySize(b.legacyPerkTypes) != ArraySize(b.legacyPerkRanks) { return false; }
    let i = 0;
    while i < ArraySize(a.attributes) {
      let delta = Equals(a.attributes[i].attributeName, gamedataStatType.Strength) ? attributeDelta : 0;
      if NotEquals(a.attributes[i].attributeName, b.attributes[i].attributeName) || a.attributes[i].id != b.attributes[i].id ||
        b.attributes[i].value != a.attributes[i].value - delta { return false; }
      i += 1;
    }
    i = 0;
    while i < ArraySize(a.devPoints) {
      let unspent = a.devPoints[i].unspent;
      let spent = a.devPoints[i].spent;
      if Equals(a.devPoints[i].type, gamedataDevelopmentPointType.Primary) { unspent += primaryDelta; }
      if Equals(a.devPoints[i].type, gamedataDevelopmentPointType.Espionage) { unspent += relicCost; }
      if Equals(a.devPoints[i].type, gamedataDevelopmentPointType.Attribute) { unspent += attributeDelta; spent -= attributeDelta; }
      if NotEquals(a.devPoints[i].type, b.devPoints[i].type) || b.devPoints[i].unspent != unspent || b.devPoints[i].spent != spent { return false; }
      i += 1;
    }
    i = 0;
    while i < ArraySize(a.perkRanks) {
      if b.perkRanks[i] != a.perkRanks[i] - (i == soldIndex ? 1 : 0) { return false; }
      i += 1;
    }
    i = 0;
    while i < ArraySize(a.profTypes) {
      if a.profTypes[i] != b.profTypes[i] || a.profLevels[i] != b.profLevels[i] ||
        a.profXP[i] != b.profXP[i] || a.profSpent[i] != b.profSpent[i] { return false; }
      i += 1;
    }
    i = 0;
    while i < ArraySize(a.legacyPerkTypes) {
      if a.legacyPerkTypes[i] != b.legacyPerkTypes[i] || a.legacyPerkRanks[i] != b.legacyPerkRanks[i] { return false; }
      i += 1;
    }
    return true;
  }
}

public class BodyStep extends ScriptableSystemRequest {
  public let epoch: Int32;
  public let player: wref<PlayerPuppet>;
}
public class BodyTick extends DelayCallback {
  private let policy: wref<BodyPolicy>;
  private let epoch: Int32;
  public static func Create(policy: ref<BodyPolicy>, epoch: Int32) -> ref<BodyTick> {
    let tick = new BodyTick(); tick.policy = policy; tick.epoch = epoch; return tick;
  }
  public func Call() -> Void { if IsDefined(this.policy) { this.policy.Poll(this.epoch); } }
}

// ORIGINAL: r6/scripts/PTFR_PreAlpha/PTFR_Restrictions_R2/DevelopmentHooks.reds
// Save-local evidence, not a snapshot that may be restored over later progress.
public struct BodySnapshot {
  public persistent let valid: Bool;
  public persistent let body: Int32;
  public persistent let liveBody: Float;
  public persistent let attributeSpent: Int32;
  public persistent let attributeUnspent: Int32;
  public persistent let primarySpent: Int32;
  public persistent let primaryUnspent: Int32;
  public persistent let relicSpent: Int32;
  public persistent let relicUnspent: Int32;
  public persistent let attributes: array<SAttribute>;
  public persistent let devPoints: array<SDevelopmentPoints>;
  public persistent let perkRanks: array<Int32>;
  public persistent let profTypes: array<Int32>;
  public persistent let profLevels: array<Int32>;
  public persistent let profXP: array<Int32>;
  public persistent let profSpent: array<Int32>;
  public persistent let legacyPerkTypes: array<Int32>;
  public persistent let legacyPerkRanks: array<Int32>;
}

public abstract class BodyHookScope {
  public static func IsRelicPerk(perk: gamedataNewPerkType) -> Bool {
    if EnumInt(perk) < 0 || EnumInt(perk) >= EnumInt(gamedataNewPerkType.Count) { return false; }
    let record = RPGManager.GetNewPerkRecord(perk);
    return IsDefined(record) && IsDefined(record.Attribute()) && Equals(record.Attribute().Type(), gamedataAttributeDataType.EspionageAttributeData);
  }
  public static func IsBodyPerk(perk: gamedataNewPerkType) -> Bool {
    if EnumInt(perk) < 0 || EnumInt(perk) >= EnumInt(gamedataNewPerkType.Count) { return false; }
    let record = RPGManager.GetNewPerkRecord(perk);
    return IsDefined(record) && IsDefined(record.Attribute()) && Equals(record.Attribute().Type(), gamedataAttributeDataType.BodyAttributeData);
  }
}

@addMethod(PlayerDevelopmentData)
public final func PTFRR2Snapshot() -> BodySnapshot {
  let result: BodySnapshot;
  let i: Int32;
  let j: Int32;
  let k: Int32;
  let index: Int32;
  let seenAttributes: array<gamedataStatType>;
  let seenPoints: array<gamedataDevelopmentPointType>;
  let seenBuckets: array<gamedataAttributeDataType>;
  let seenPerks: array<gamedataNewPerkType>;
  let seenProfs: array<gamedataProficiencyType>;
  let record: ref<NewPerk_Record>;
  if !IsDefined(this.m_owner) { return result; }
  result.attributes = this.m_attributes;
  result.devPoints = this.m_devPoints;
  while i < ArraySize(this.m_attributes) {
    if ArrayContains(seenAttributes, this.m_attributes[i].attributeName) { return result; }
    ArrayPush(seenAttributes, this.m_attributes[i].attributeName);
    if Equals(this.m_attributes[i].attributeName, gamedataStatType.Strength) { result.body = this.m_attributes[i].value; }
    i += 1;
  }
  if !ArrayContains(seenAttributes, gamedataStatType.Strength) || !ArrayContains(seenAttributes, gamedataStatType.Reflexes) ||
    !ArrayContains(seenAttributes, gamedataStatType.Intelligence) || !ArrayContains(seenAttributes, gamedataStatType.TechnicalAbility) ||
    !ArrayContains(seenAttributes, gamedataStatType.Cool) { return result; }
  result.liveBody = this.GetAttributeValue(gamedataStatType.Strength);
  if result.body < 3 || result.body > 20 || result.liveBody != Cast<Float>(result.body) { return result; }
  i = 0;
  while i < ArraySize(this.m_devPoints) {
    if ArrayContains(seenPoints, this.m_devPoints[i].type) || this.m_devPoints[i].unspent < 0 || this.m_devPoints[i].spent < 0 { return result; }
    ArrayPush(seenPoints, this.m_devPoints[i].type);
    i += 1;
  }
  index = this.GetDevPointsIndex(gamedataDevelopmentPointType.Attribute);
  if index < 0 { return result; }
  result.attributeSpent = this.m_devPoints[index].spent;
  result.attributeUnspent = this.m_devPoints[index].unspent;
  index = this.GetDevPointsIndex(gamedataDevelopmentPointType.Primary);
  if index < 0 { return result; }
  result.primarySpent = this.m_devPoints[index].spent;
  result.primaryUnspent = this.m_devPoints[index].unspent;
  index = this.GetDevPointsIndex(gamedataDevelopmentPointType.Espionage);
  if index < 0 { return result; }
  result.relicSpent = this.m_devPoints[index].spent;
  result.relicUnspent = this.m_devPoints[index].unspent;
  if result.attributeSpent < result.body - 3 { return result; }
  ArrayResize(result.perkRanks, EnumInt(gamedataNewPerkType.Count));
  i = 0;
  while i < ArraySize(this.m_attributesData) {
    if ArrayContains(seenBuckets, this.m_attributesData[i].type) || EnumInt(this.m_attributesData[i].type) < 0 ||
      EnumInt(this.m_attributesData[i].type) >= EnumInt(gamedataAttributeDataType.Count) { return result; }
    ArrayPush(seenBuckets, this.m_attributesData[i].type);
    j = 0;
    while j < ArraySize(this.m_attributesData[i].unlockedPerks) {
      let perk = this.m_attributesData[i].unlockedPerks[j];
      k = EnumInt(perk.type);
      if k < 0 || k >= EnumInt(gamedataNewPerkType.Count) || ArrayContains(seenPerks, perk.type) || perk.currLevel < 0 { return result; }
      ArrayPush(seenPerks, perk.type);
      record = RPGManager.GetNewPerkRecord(perk.type);
      if !IsDefined(record) || !IsDefined(record.Attribute()) || NotEquals(record.Attribute().Type(), this.m_attributesData[i].type) ||
        perk.currLevel > record.GetLevelsCount() { return result; }
      result.perkRanks[k] = perk.currLevel;
      j += 1;
    }
    i += 1;
  }
  if ArraySize(seenBuckets) != EnumInt(gamedataAttributeDataType.Count) { return result; }
  i = 0;
  while i < ArraySize(this.m_proficiencies) {
    if ArrayContains(seenProfs, this.m_proficiencies[i].type) { return result; }
    ArrayPush(seenProfs, this.m_proficiencies[i].type);
    ArrayPush(result.profTypes, EnumInt(this.m_proficiencies[i].type));
    ArrayPush(result.profLevels, this.m_proficiencies[i].currentLevel);
    ArrayPush(result.profXP, this.m_proficiencies[i].currentExp);
    ArrayPush(result.profSpent, this.m_proficiencies[i].spentPerkPoints);
    i += 1;
  }
  i = 0;
  while i < ArraySize(this.m_perkAreas) {
    j = 0;
    while j < ArraySize(this.m_perkAreas[i].boughtPerks) {
      ArrayPush(result.legacyPerkTypes, EnumInt(this.m_perkAreas[i].boughtPerks[j].type));
      ArrayPush(result.legacyPerkRanks, this.m_perkAreas[i].boughtPerks[j].currLevel);
      j += 1;
    }
    i += 1;
  }
  result.valid = true;
  return result;
}

@addMethod(PlayerDevelopmentSystem)
public final func PTFRR2SellRelicPerk(owner: ref<GameObject>, perk: gamedataNewPerkType) -> Bool {
  if !BodyPolicy.OwnRelicPerk(owner, perk) || !BodyPolicy.Safe(owner as PlayerPuppet) || !BodyHookScope.IsRelicPerk(perk) || RelicCatalogue.Cost(perk) == 0 { return false; }
  let chrome = CyberwarePolicy.Get(owner.GetGame());
  let equipment = EquipmentSystem.GetData(owner);
  // Jailbreak's native removal may queue Monowire part removal if an arm is
  // equipped. Require settled cyberware removal and an empty arm slot first.
  if !IsDefined(chrome) || !chrome.PTFRR2Ready(owner as PlayerPuppet) || !IsDefined(equipment) ||
    ItemID.IsValid(equipment.GetItemInEquipSlot(gamedataEquipmentArea.ArmsCW, 0)) { return false; }
  let data = this.GetDevelopmentData(owner);
  if !IsDefined(data) || data.IsNewPerkBought(perk) != 1 || !data.CheckIfAllnewPerkParentSold(perk) { return false; }
  let allowed = PlayerDevelopmentSystem.CanSellNewPerk(owner as PlayerPuppet, perk);
  if !allowed.success { return false; }
  return this.SellNewPerk(owner, perk);
}

@addMethod(PlayerDevelopmentData)
public final func PTFRR2CompatibleBodyCosts(body: Int32) -> Bool {
  if !IsDefined(this.m_owner) || body < 3 || body > 20 { return false; }
  // Native ResetAttribute refunds one point per level. Match the Int32 cost
  // used by GetAttributeNextLevelCost, not the curve's raw Float precision.
  let curve = GameInstance.GetStatsDataSystem(this.m_owner.GetGame());
  let statName = EnumValueToName(n"gamedataStatType", Cast<Int64>(EnumInt(gamedataStatType.Strength)));
  let i = 4;
  while i <= body {
    let rawCost = curve.GetValueFromCurve(n"player_attributeLevelToCostIncrease", Cast<Float>(i), statName);
    // Reject non-finite/out-of-range values before the native-style conversion.
    if !(rawCost > 0.00 && rawCost < 2.00) { return false; }
    if Cast<Int32>(rawCost) != 1 { return false; }
    i += 1;
  }
  return true;
}

@addMethod(PlayerDevelopmentData)
public final func PTFRR2CanResetBody() -> Bool {
  let snapshot = this.PTFRR2Snapshot();
  return snapshot.valid && this.PTFRR2CompatibleBodyCosts(snapshot.body);
}

@addMethod(PlayerDevelopmentData)
public final func PTFRR2ResetBody() -> Bool {
  if !BodyPolicy.OwnBodyReset(this.m_owner) || !BodyPolicy.Safe(this.m_owner as PlayerPuppet) { return false; }
  let before = this.PTFRR2Snapshot();
  if !before.valid || !this.PTFRR2CompatibleBodyCosts(before.body) { return false; }
  let i = 0;
  while i < ArraySize(before.perkRanks) {
    if before.perkRanks[i] > 0 && BodyHookScope.IsBodyPerk(IntEnum<gamedataNewPerkType>(i)) { return false; }
    i += 1;
  }
  if before.body > 3 { this.ResetAttribute(gamedataStatType.Strength); }
  let after = this.PTFRR2Snapshot();
  return after.valid && after.body == 3 && after.liveBody == 3.00 &&
    after.attributeUnspent == before.attributeUnspent + before.body - 3 &&
    after.attributeSpent == before.attributeSpent - before.body + 3;
}

@addMethod(PlayerDevelopmentData)
public final func PTFRR2RelockBody() -> Bool {
  if !BodyPolicy.OwnMutation(this.m_owner) || !BodyPolicy.Safe(this.m_owner as PlayerPuppet) { return false; }
  let records: array<wref<NewPerk_Record>>;
  let body = RPGManager.GetAttributeDataRecord(gamedataAttributeDataType.BodyAttributeData);
  if !IsDefined(body) { return false; }
  body.Perks(records);
  let i = 0;
  while i < ArraySize(records) {
    if !IsDefined(records[i]) || !IsDefined(records[i].Tier()) || !BodyHookScope.IsBodyPerk(records[i].Type()) || this.IsNewPerkBought(records[i].Type()) != 0 { return false; }
    i += 1;
  }
  i = 0;
  while i < ArraySize(records) {
    if records[i].Tier().RequiredAttributePoints() > this.GetAttributePoints(gamedataAttributeDataType.BodyAttributeData) &&
      this.IsNewPerkUnlocked(records[i].Type()) {
      if !this.LockNewPerk(records[i].Type()) { return false; }
      let evt = new NewPerkLockedEvent();
      evt.perkType = records[i].Type();
      GameInstance.GetUISystem(this.m_owner.GetGame()).QueueEvent(evt);
    }
    i += 1;
  }
  return true;
}

@addMethod(PlayerDevelopmentData)
public final func PTFRR2PublishUI() -> Void {
  // Called after the policy has acknowledged the step and cleared authority.
  if BodyPolicy.BlockBody(this.m_owner) && BodyPolicy.Safe(this.m_owner as PlayerPuppet) { this.UpdateUIBB(); }
}

@addMethod(PlayerDevelopmentSystem)
public final func PTFRR2SellBodyPerk(owner: ref<GameObject>, perk: gamedataNewPerkType) -> Bool {
  if !BodyPolicy.OwnPerk(owner, perk) || !BodyPolicy.Safe(owner as PlayerPuppet) || !BodyHookScope.IsBodyPerk(perk) { return false; }
  let data = this.GetDevelopmentData(owner);
  if !IsDefined(data) || data.IsNewPerkBought(perk) <= 0 || !data.CheckIfAllnewPerkParentSold(perk) { return false; }
  let allowed = PlayerDevelopmentSystem.CanSellNewPerk(owner as PlayerPuppet, perk);
  if !allowed.success { return false; }
  // The SYSTEM method preserves telemetry and NewPerkSoldEvent for UI and owner.
  // The policy records readback acknowledgement before notifying UI inventory.
  return this.SellNewPerk(owner, perk);
}

@wrapMethod(PlayerDevelopmentData)
public final func OnRestored(gameInstance: GameInstance) -> Void {
  wrappedMethod(gameInstance);
  let policy = BodyPolicy.Get(gameInstance);
  if IsDefined(policy) { policy.Restored(); }
  let profile = ProfilePolicy.Get(gameInstance);
  if IsDefined(profile) { profile.Restored(); }
}

@wrapMethod(PlayerDevelopmentSystem)
private final func OnAttributeBuy(request: ref<BuyAttribute>) -> Void {
  // Admission precedes the native m_grantAttributePoint addition, not just buy.
  if IsDefined(request) && (BodyPolicy.Busy(request.owner) ||
    (BodyPolicy.BlockBody(request.owner) && Equals(request.m_attributeType, gamedataStatType.Strength))) { return; }
  wrappedMethod(request);
}

@wrapMethod(PlayerDevelopmentData)
public final const func CanAttributeBeBought(type: gamedataStatType) -> Bool {
  if BodyPolicy.Busy(this.m_owner) || (BodyPolicy.BlockBody(this.m_owner) && Equals(type, gamedataStatType.Strength)) { return false; }
  return wrappedMethod(type);
}

@wrapMethod(PlayerDevelopmentData)
public final const func BuyAttribute(type: gamedataStatType) -> Bool {
  if BodyPolicy.Busy(this.m_owner) || (BodyPolicy.BlockBody(this.m_owner) && Equals(type, gamedataStatType.Strength)) { return false; }
  return wrappedMethod(type);
}

@wrapMethod(PlayerDevelopmentData)
private final const func CanNewPerkBeBought(perkType: gamedataNewPerkType, isEspionagePerk: Bool, isEspionageMilestonePerk: Bool) -> Bool {
  if ProfilePolicy.PerkDenied(this.m_owner, perkType) { return false; }
  if BodyPolicy.Busy(this.m_owner) || (BodyPolicy.BlockBody(this.m_owner) && BodyHookScope.IsBodyPerk(perkType)) { return false; }
  if BodyPolicy.BlockRelic(this.m_owner) && (isEspionagePerk || BodyHookScope.IsRelicPerk(perkType)) { return false; }
  return wrappedMethod(perkType, isEspionagePerk, isEspionageMilestonePerk);
}

@wrapMethod(PlayerDevelopmentData)
public final func BuyNewPerk(perkType: gamedataNewPerkType, opt forceBuy: Bool) -> Bool {
  if ProfilePolicy.PerkDenied(this.m_owner, perkType) { return false; }
  // forceBuy bypasses native CanNewPerkBeBought; it must not bypass this policy.
  if BodyPolicy.Busy(this.m_owner) || (BodyPolicy.BlockBody(this.m_owner) && BodyHookScope.IsBodyPerk(perkType)) { return false; }
  if BodyPolicy.BlockRelic(this.m_owner) && BodyHookScope.IsRelicPerk(perkType) { return false; }
  return wrappedMethod(perkType, forceBuy);
}

@wrapMethod(PlayerDevelopmentData)
public final func SellNewPerk(perkType: gamedataNewPerkType, out perkLevelSold: Int32) -> Bool {
  if (BodyPolicy.Busy(this.m_owner) || ProfilePolicy.PendingPerk(this.m_owner, perkType)) &&
    !BodyPolicy.OwnPerk(this.m_owner, perkType) { perkLevelSold = 0; return false; }
  return wrappedMethod(perkType, perkLevelSold);
}

@wrapMethod(PlayerDevelopmentData)
public final func ForceSellNewPerk(perkType: gamedataNewPerkType, out perkLevelSold: Int32) -> Bool {
  if BodyPolicy.Busy(this.m_owner) || ProfilePolicy.PendingPerk(this.m_owner, perkType) { perkLevelSold = 0; return false; }
  return wrappedMethod(perkType, perkLevelSold);
}

@wrapMethod(PlayerDevelopmentData)
public final const func ResetAttribute(type: gamedataStatType) -> Void {
  if BodyPolicy.Busy(this.m_owner) && !(BodyPolicy.OwnBodyReset(this.m_owner) && Equals(type, gamedataStatType.Strength)) { return; }
  wrappedMethod(type);
}

@wrapMethod(PlayerDevelopmentData)
public final const func SellAttribute(type: gamedataStatType) -> Bool {
  if BodyPolicy.Busy(this.m_owner) { return false; }
  return wrappedMethod(type);
}

@wrapMethod(PlayerDevelopmentData)
public final const func ResetAttributes() -> Void {
  if BodyPolicy.Busy(this.m_owner) { return; }
  wrappedMethod();
}

@wrapMethod(PlayerDevelopmentData)
public final const func SellAllAttributes() -> Void {
  if BodyPolicy.Busy(this.m_owner) { return; }
  wrappedMethod();
}

@wrapMethod(PlayerDevelopmentData)
public final func ResetNewPerks() -> Void {
  if BodyPolicy.Busy(this.m_owner) { return; }
  wrappedMethod();
}

@wrapMethod(PlayerDevelopmentData)
public final const func ResetAllDevPoints() -> Void {
  if BodyPolicy.Busy(this.m_owner) { return; }
  wrappedMethod();
}

@wrapMethod(PlayerDevelopmentData)
public final const func ClearAllDevPoints() -> Void {
  if BodyPolicy.Busy(this.m_owner) { return; }
  wrappedMethod();
}

@wrapMethod(PlayerDevelopmentData)
public final const func SetDevelopmentsPoint(type: gamedataDevelopmentPointType, value: Int32) -> Void {
  if BodyPolicy.Busy(this.m_owner) { return; }
  wrappedMethod(type, value);
}

@wrapMethod(PlayerDevelopmentDataManager)
public final func IsPerkUpgradeable(data: ref<BasePerkDisplayData>, opt showNotification: Bool) -> Bool {
  let modern = data as NewPerkDisplayData;
  if BodyPolicy.Busy(this.m_player) || (IsDefined(modern) && (ProfilePolicy.PerkDenied(this.m_player, modern.m_type) || (BodyPolicy.BlockBody(this.m_player) && BodyHookScope.IsBodyPerk(modern.m_type)) ||
    (BodyPolicy.BlockRelic(this.m_player) && BodyHookScope.IsRelicPerk(modern.m_type)))) {
    if showNotification {
      let evt = new UIMenuNotificationEvent();
      evt.m_notificationType = UIMenuNotificationType.PerksLocked;
      GameInstance.GetUISystem(this.m_player.GetGame()).QueueEvent(evt);
    }
    return false;
  }
  return wrappedMethod(data, showNotification);
}

@wrapMethod(PlayerDevelopmentDataManager)
public final func IsNewPerkRefundable(data: ref<NewPerkDisplayData>) -> Bool {
  if BodyPolicy.Busy(this.m_player) { return false; }
  return wrappedMethod(data);
}

@wrapMethod(NewPerksCategoriesGameController)
protected cb func OnResetConfirmed(data: ref<inkGameNotificationData>) -> Bool {
  // Native UI consumes its one-time respec fact after both data calls, even if
  // either declined. Reject before that callback's own state/fact side effects.
  if BodyPolicy.Busy(this.m_player) {
    this.m_resetConfirmationToken = null;
    return false;
  }
  return wrappedMethod(data);
}

// ORIGINAL: r6/scripts/PTFR_PreAlpha/PTFR_Restrictions_R2/RelicCatalogue.reds
// Stock Relic tree: nine one-rank perks, three 3-point milestones and six
// 1-point children. Native script costs, not the unused level.pointsCost flat.
public abstract class RelicCatalogue {
  public static func Types() -> array<gamedataNewPerkType> {
    let result: array<gamedataNewPerkType>;
    ArrayPush(result, gamedataNewPerkType.Espionage_Central_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Espionage_Central_Perk_1_1);
    ArrayPush(result, gamedataNewPerkType.Espionage_Central_Perk_1_2);
    ArrayPush(result, gamedataNewPerkType.Espionage_Central_Perk_1_3);
    ArrayPush(result, gamedataNewPerkType.Espionage_Central_Perk_1_4);
    ArrayPush(result, gamedataNewPerkType.Espionage_Left_Milestone_Perk);
    ArrayPush(result, gamedataNewPerkType.Espionage_Left_Perk_1_2);
    ArrayPush(result, gamedataNewPerkType.Espionage_Right_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Espionage_Right_Perk_1_1);
    return result;
  }
  public static func Cost(perk: gamedataNewPerkType) -> Int32 {
    let types = RelicCatalogue.Types();
    if !ArrayContains(types, perk) { return 0; }
    return Equals(perk, gamedataNewPerkType.Espionage_Central_Milestone_1) ||
      Equals(perk, gamedataNewPerkType.Espionage_Left_Milestone_Perk) ||
      Equals(perk, gamedataNewPerkType.Espionage_Right_Milestone_1) ? 3 : 1;
  }
  public static func Dependencies(perk: gamedataNewPerkType) -> array<gamedataNewPerkType> {
    let result: array<gamedataNewPerkType>;
    switch perk {
      case gamedataNewPerkType.Espionage_Central_Perk_1_1:
      case gamedataNewPerkType.Espionage_Central_Perk_1_2:
      case gamedataNewPerkType.Espionage_Central_Perk_1_3:
      case gamedataNewPerkType.Espionage_Central_Perk_1_4:
        ArrayPush(result, gamedataNewPerkType.Espionage_Central_Milestone_1); break;
      case gamedataNewPerkType.Espionage_Left_Perk_1_2:
        ArrayPush(result, gamedataNewPerkType.Espionage_Left_Milestone_Perk); break;
      case gamedataNewPerkType.Espionage_Right_Perk_1_1:
        ArrayPush(result, gamedataNewPerkType.Espionage_Right_Milestone_1); break;
    }
    return result;
  }
  public static func Total(snapshot: BodySnapshot) -> Int32 {
    let types = RelicCatalogue.Types();
    let total = 0;
    let i = 0;
    while i < ArraySize(types) { total += snapshot.perkRanks[EnumInt(types[i])]; i += 1; }
    return total;
  }
  public static func Headroom(snapshot: BodySnapshot) -> Bool {
    if !snapshot.valid || ArraySize(snapshot.perkRanks) != EnumInt(gamedataNewPerkType.Count) { return false; }
    let types = RelicCatalogue.Types();
    let points = 0;
    let i = 0;
    while i < ArraySize(types) {
      let rank = snapshot.perkRanks[EnumInt(types[i])];
      if rank < 0 || rank > 1 { return false; }
      points += rank * RelicCatalogue.Cost(types[i]);
      i += 1;
    }
    return snapshot.relicUnspent >= 0 && snapshot.relicUnspent <= 2147483647 - points;
  }
  public static func Valid() -> Bool {
    if EnumInt(gamedataNewPerkType.Count) != 194 { return false; }
    let tree = RPGManager.GetAttributeDataRecord(gamedataAttributeDataType.EspionageAttributeData);
    if !IsDefined(tree) || tree.GetID() != t"NewPerks.EspionageAttributeData" ||
      NotEquals(tree.Type(), gamedataAttributeDataType.EspionageAttributeData) || !IsDefined(tree.Attribute()) { return false; }
    if tree.Attribute().GetID() != t"BaseStats.Espionage" || tree.GetPerksCount() != 9 { return false; }
    let types = RelicCatalogue.Types();
    let i = 0;
    let j: Int32;
    let requires: array<wref<NewPerk_Record>>;
    while i < ArraySize(types) {
      let expected = RPGManager.GetNewPerkRecord(types[i]);
      let actual = tree.GetPerksItem(i);
      if !IsDefined(expected) || !IsDefined(actual) || actual.GetID() != expected.GetID() || NotEquals(actual.Type(), types[i]) ||
        expected.GetID() != TDBID.Create("NewPerks." + EnumValueToString("gamedataNewPerkType", Cast<Int64>(EnumInt(types[i])))) { return false; }
      if !IsDefined(actual.Attribute()) || actual.Attribute().GetID() != tree.GetID() ||
        actual.GetLevelsCount() != 1 || !IsDefined(actual.GetLevelsItem(0)) ||
        !IsDefined(actual.Tier()) || actual.Tier().RequiredAttributePoints() != 0 { return false; }
      let deps = RelicCatalogue.Dependencies(types[i]);
      ArrayClear(requires); actual.RequiresPerks(requires);
      if ArraySize(requires) != ArraySize(deps) { return false; }
      j = 0;
      while j < ArraySize(deps) {
        let dependency = RPGManager.GetNewPerkRecord(deps[j]);
        if !IsDefined(requires[j]) || !IsDefined(dependency) || requires[j].GetID() != dependency.GetID() || NotEquals(requires[j].Type(), deps[j]) { return false; }
        j += 1;
      }
      i += 1;
    }
    // Native dependency checks are tree-local: refuse cross-tree dependents.
    i = 0;
    while i < EnumInt(gamedataNewPerkType.Count) {
      let type = IntEnum<gamedataNewPerkType>(i);
      let record = RPGManager.GetNewPerkRecord(type);
      if !IsDefined(record) || !IsDefined(record.Attribute()) || NotEquals(record.Type(), type) ||
        record.GetID() != TDBID.Create("NewPerks." + EnumValueToString("gamedataNewPerkType", Cast<Int64>(i))) { return false; }
      if NotEquals(Equals(record.Attribute().Type(), gamedataAttributeDataType.EspionageAttributeData), ArrayContains(types, type)) { return false; }
      ArrayClear(requires); record.RequiresPerks(requires);
      j = 0;
      while j < ArraySize(requires) {
        if !IsDefined(requires[j]) { return false; }
        if EnumInt(requires[j].Type()) < 0 || EnumInt(requires[j].Type()) >= EnumInt(gamedataNewPerkType.Count) { return false; }
        let dependency = RPGManager.GetNewPerkRecord(requires[j].Type());
        if !IsDefined(dependency) || requires[j].GetID() != dependency.GetID() { return false; }
        if !ArrayContains(types, type) && ArrayContains(types, requires[j].Type()) { return false; }
        j += 1;
      }
      i += 1;
    }
    return true;
  }
}

// ORIGINAL: r6/scripts/PTFR_PreAlpha/PTFR_Restrictions_R2/RelicMenu.reds
// Menu-only policy mask. Never writes ep1_tree_unlocked or any quest fact.
@addMethod(NewPerksCategoriesGameController)
private final func PTFRR2RelicClosed() -> Bool {
  let player = this.m_player;
  if !IsDefined(player) { player = this.GetPlayerControlledObject() as PlayerPuppet; }
  return BodyPolicy.BlockRelic(player);
}

@wrapMethod(NewPerksCategoriesGameController)
private final func UpdateJohnnyEspionageAttribute() -> Void {
  let closed = this.PTFRR2RelicClosed();
  if closed { this.m_isEspionageUnlocked = false; }
  wrappedMethod();
  if !closed { return; }
  inkWidgetRef.SetVisible(this.m_espionagePointsRef, false);
  let i = 0;
  while i < ArraySize(this.m_attributesControllersList) {
    // Do not expose the pre-expansion Johnny placeholder instead of the tree.
    if Equals(this.m_attributesControllersList[i].GetAttributeType(), PerkMenuAttribute.Espionage) ||
      Equals(this.m_attributesControllersList[i].GetAttributeType(), PerkMenuAttribute.Johnny) {
      this.m_attributesControllersList[i].GetRootWidget().SetVisible(false);
    }
    i += 1;
  }
}

@wrapMethod(NewPerksCategoriesGameController)
private final func OpenPerksScreen(statType: gamedataStatType, direction: NewPerkTabsArrowDirection) -> Void {
  if this.PTFRR2RelicClosed() && Equals(statType, gamedataStatType.Espionage) { return; }
  wrappedMethod(statType, direction);
}

@wrapMethod(NewPerksCategoriesGameController)
private final func InitializePerkScreen() -> Void {
  if this.PTFRR2RelicClosed() {
    this.m_isEspionageUnlocked = false;
    if Equals(this.m_currentStatScreen, gamedataStatType.Espionage) {
      this.CloseActiveScreen(); return;
    }
  }
  wrappedMethod();
}

@wrapMethod(NewPerksCategoriesGameController)
protected cb func OnTabMenuArrowClicked(evt: ref<NewPerksTabArrowClickedEvent>) -> Bool {
  // Native modulo then cycles five ordinary attributes, not six with Relic.
  if this.PTFRR2RelicClosed() { this.m_isEspionageUnlocked = false; }
  return wrappedMethod(evt);
}

@wrapMethod(NewPerksCategoriesGameController)
private final func PlayRelicIntroAnim() -> Void {
  if this.PTFRR2RelicClosed() { return; }
  wrappedMethod();
}
