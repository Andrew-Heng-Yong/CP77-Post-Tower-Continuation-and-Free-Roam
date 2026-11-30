module PTFR.RestrictionsR3
import PTFR.RestrictionsR1.*
import PTFR.RestrictionsR2.*

// ORIGINAL: r6/scripts/PTFR_PreAlpha/PA1/ProfileEntryPA1.reds
// PA1 read-only getters live inside the staged ProfilePolicy.reds clone.
// REDscript does not allow @addMethod on a newly declared scripted class.
// This compatibility file contains no declarations or runtime behavior.

// ORIGINAL: r6/scripts/PTFR_PreAlpha/PTFR_Restrictions_R3/ProfileDefinition.generated.reds
// Frozen profile policy retained. LC2 binds its catalogue checks to audited 2.5 records.
// Reproduce with prealpha/loading_cover_lc2/prepare_01.py; no hot reload.
public abstract class ProfileDefinition {
  public static func ID() -> String { return "tower_implant_focused"; }
  public static func Revision() -> Int32 { return 1; }
  public static func Fingerprint() -> String { return "EA4423FBE8A6DF1A3977417061BB8E582522C4EA9DFACCA5BC92F3906EDFD7D0"; }
  public static func Health() -> Float { return 150.000000; }
  public static func CyberwareAllowed(id: TweakDBID) -> Bool {
    return id == t"Items.AdvancedCasiusTattoo" ||
      id == t"Items.AdvancedKiroshiOpticsBareCommon" ||
      id == t"Items.AdvancedKiroshiOpticsBareCommonPlus" ||
      id == t"Items.AdvancedKiroshiOpticsBareEpic" ||
      id == t"Items.AdvancedKiroshiOpticsBareEpicPlus" ||
      id == t"Items.AdvancedKiroshiOpticsBareLegendary" ||
      id == t"Items.AdvancedKiroshiOpticsBareLegendaryPlus" ||
      id == t"Items.AdvancedKiroshiOpticsBareLegendaryPlusPlus" ||
      id == t"Items.AdvancedKiroshiOpticsBareRare" ||
      id == t"Items.AdvancedKiroshiOpticsBareRarePlus" ||
      id == t"Items.AdvancedKiroshiOpticsBareUncommon" ||
      id == t"Items.AdvancedKiroshiOpticsBareUncommonPlus" ||
      id == t"Items.CasiusTattoo";
  }
  public static func AllowedPerks() -> array<gamedataNewPerkType> {
    let result: array<gamedataNewPerkType>;
    ArrayPush(result, gamedataNewPerkType.Cool_Central_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Cool_Central_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Cool_Central_Perk_1_1);
    ArrayPush(result, gamedataNewPerkType.Cool_Central_Perk_1_2);
    ArrayPush(result, gamedataNewPerkType.Cool_Central_Perk_1_4);
    ArrayPush(result, gamedataNewPerkType.Cool_Central_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Cool_Central_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Cool_Central_Perk_3_4);
    ArrayPush(result, gamedataNewPerkType.Cool_Inbetween_Left_2);
    ArrayPush(result, gamedataNewPerkType.Cool_Inbetween_Right_3);
    ArrayPush(result, gamedataNewPerkType.Cool_Left_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Cool_Left_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Cool_Left_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Cool_Left_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Cool_Left_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Cool_Left_Perk_2_4);
    ArrayPush(result, gamedataNewPerkType.Cool_Left_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Cool_Left_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Cool_Left_Perk_3_3);
    ArrayPush(result, gamedataNewPerkType.Cool_Left_Perk_3_4);
    ArrayPush(result, gamedataNewPerkType.Cool_Master_Perk_1);
    ArrayPush(result, gamedataNewPerkType.Cool_Master_Perk_2);
    ArrayPush(result, gamedataNewPerkType.Cool_Master_Perk_4);
    ArrayPush(result, gamedataNewPerkType.Cool_Right_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Cool_Right_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Cool_Right_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Cool_Right_Perk_1_1);
    ArrayPush(result, gamedataNewPerkType.Cool_Right_Perk_1_2);
    ArrayPush(result, gamedataNewPerkType.Cool_Right_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Cool_Right_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Cool_Right_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Cool_Right_Perk_2_4);
    ArrayPush(result, gamedataNewPerkType.Cool_Right_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Cool_Right_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Cool_Right_Perk_3_4);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_1_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_1_1);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_1_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_1_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_1_4);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_2_4);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_3_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Inbetween_Right_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Left_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Left_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Left_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Left_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Left_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Left_Perk_2_4);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Left_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Left_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Left_Perk_3_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Left_Perk_3_4);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Master_Perk_1);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Master_Perk_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Master_Perk_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Master_Perk_5);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Perk_3_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Perk_3_4);
    ArrayPush(result, gamedataNewPerkType.Tech_Left_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Tech_Left_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Tech_Left_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Tech_Left_Perk_1_1);
    ArrayPush(result, gamedataNewPerkType.Tech_Left_Perk_1_2);
    ArrayPush(result, gamedataNewPerkType.Tech_Left_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Tech_Left_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Tech_Left_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Tech_Left_Perk_2_4);
    ArrayPush(result, gamedataNewPerkType.Tech_Left_Perk_3_01);
    ArrayPush(result, gamedataNewPerkType.Tech_Left_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Tech_Left_Perk_3_3);
    ArrayPush(result, gamedataNewPerkType.Tech_Left_Perk_3_4);
    ArrayPush(result, gamedataNewPerkType.Tech_Master_Perk_5);
    ArrayPush(result, gamedataNewPerkType.Tech_Right_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Tech_Right_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Tech_Right_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Tech_Right_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Tech_Right_Perk_3_3);
    ArrayPush(result, gamedataNewPerkType.Tech_Right_Perk_3_4);
    return result;
  }
  public static func OtherBlocked() -> array<gamedataNewPerkType> {
    let result: array<gamedataNewPerkType>;
    ArrayPush(result, gamedataNewPerkType.Cool_Inbetween_Left_3);
    ArrayPush(result, gamedataNewPerkType.Cool_Left_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_1_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_1_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_1_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_2_4);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_3_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Inbetween_Left_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Inbetween_Left_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Inbetween_Right_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_1_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_2_4);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_3_4);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Master_Perk_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Master_Perk_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Master_Perk_4);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Right_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Right_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Right_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Right_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Right_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Right_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Right_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Inbetween_Left_3);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_2_4);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_3_3);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_3_4);
    ArrayPush(result, gamedataNewPerkType.Tech_Inbetween_Left_3);
    ArrayPush(result, gamedataNewPerkType.Tech_Inbetween_Right_2);
    ArrayPush(result, gamedataNewPerkType.Tech_Master_Perk_2);
    ArrayPush(result, gamedataNewPerkType.Tech_Master_Perk_3);
    return result;
  }
  public static func PreviousStrictBlocked() -> array<gamedataNewPerkType> {
    let result: array<gamedataNewPerkType>;
    ArrayPush(result, gamedataNewPerkType.Cool_Inbetween_Left_2);
    ArrayPush(result, gamedataNewPerkType.Cool_Inbetween_Left_3);
    ArrayPush(result, gamedataNewPerkType.Cool_Left_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Cool_Left_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_1_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_1_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_1_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_2_4);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Central_Perk_3_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Inbetween_Left_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Inbetween_Left_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Inbetween_Right_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_1_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_2_4);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Left_Perk_3_4);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Master_Perk_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Master_Perk_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Master_Perk_4);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Right_Milestone_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Right_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Right_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Right_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Right_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Right_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Intelligence_Right_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_2_4);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Central_Perk_3_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Inbetween_Left_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Inbetween_Right_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Master_Perk_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Master_Perk_5);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Perk_3_3);
    ArrayPush(result, gamedataNewPerkType.Reflexes_Right_Perk_3_4);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Milestone_2);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Milestone_3);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_2_1);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_2_2);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_2_3);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_2_4);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_3_1);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_3_2);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_3_3);
    ArrayPush(result, gamedataNewPerkType.Tech_Central_Perk_3_4);
    ArrayPush(result, gamedataNewPerkType.Tech_Inbetween_Left_3);
    ArrayPush(result, gamedataNewPerkType.Tech_Inbetween_Right_2);
    ArrayPush(result, gamedataNewPerkType.Tech_Master_Perk_2);
    ArrayPush(result, gamedataNewPerkType.Tech_Master_Perk_3);
    return result;
  }
}

public abstract class ProfileCatalogue {
  public static func Valid() -> Bool {
    if EnumInt(gamedataNewPerkType.Count) != 194 { return false; }
    let treeBody = TweakDBInterface.GetAttributeDataRecord(t"NewPerks.BodyAttributeData");
    if !IsDefined(treeBody) || treeBody.GetPerksCount() != 33 { return false; }
    let treeEspionage = TweakDBInterface.GetAttributeDataRecord(t"NewPerks.EspionageAttributeData");
    if !IsDefined(treeEspionage) || treeEspionage.GetPerksCount() != 9 { return false; }
    let treeCool = TweakDBInterface.GetAttributeDataRecord(t"NewPerks.CoolAttributeData");
    if !IsDefined(treeCool) || treeCool.GetPerksCount() != 42 { return false; }
    let treeTech = TweakDBInterface.GetAttributeDataRecord(t"NewPerks.TechnicalAbilityAttributeData");
    if !IsDefined(treeTech) || treeTech.GetPerksCount() != 34 { return false; }
    let treeIntelligence = TweakDBInterface.GetAttributeDataRecord(t"NewPerks.IntelligenceAttributeData");
    if !IsDefined(treeIntelligence) || treeIntelligence.GetPerksCount() != 38 { return false; }
    let treeReflexes = TweakDBInterface.GetAttributeDataRecord(t"NewPerks.ReflexesAttributeData");
    if !IsDefined(treeReflexes) || treeReflexes.GetPerksCount() != 37 { return false; }
    if !ProfileCatalogue.R0() { return false; }
    if !ProfileCatalogue.R1() { return false; }
    if !ProfileCatalogue.R2() { return false; }
    if !ProfileCatalogue.R3() { return false; }
    if !ProfileCatalogue.R4() { return false; }
    if !ProfileCatalogue.R5() { return false; }
    if !ProfileCatalogue.R6() { return false; }
    if !ProfileCatalogue.R7() { return false; }
    if !ProfileCatalogue.R8() { return false; }
    if !ProfileCatalogue.R9() { return false; }
    if !ProfileCatalogue.R10() { return false; }
    if !ProfileCatalogue.R11() { return false; }
    if !ProfileCatalogue.R12() { return false; }
    if !ProfileCatalogue.R13() { return false; }
    if !ProfileCatalogue.R14() { return false; }
    if !ProfileCatalogue.R15() { return false; }
    if !ProfileCatalogue.R16() { return false; }
    if !ProfileCatalogue.R17() { return false; }
    if !ProfileCatalogue.R18() { return false; }
    if !ProfileCatalogue.R19() { return false; }
    if !ProfileCatalogue.R20() { return false; }
    if !ProfileCatalogue.R21() { return false; }
    if !ProfileCatalogue.R22() { return false; }
    if !ProfileCatalogue.R23() { return false; }
    if !ProfileCatalogue.R24() { return false; }
    if !ProfileCatalogue.R25() { return false; }
    if !ProfileCatalogue.R26() { return false; }
    if !ProfileCatalogue.R27() { return false; }
    if !ProfileCatalogue.R28() { return false; }
    if !ProfileCatalogue.R29() { return false; }
    if !ProfileCatalogue.R30() { return false; }
    if !ProfileCatalogue.R31() { return false; }
    if !ProfileCatalogue.R32() { return false; }
    if !ProfileCatalogue.R33() { return false; }
    if !ProfileCatalogue.R34() { return false; }
    if !ProfileCatalogue.R35() { return false; }
    if !ProfileCatalogue.R36() { return false; }
    if !ProfileCatalogue.R37() { return false; }
    if !ProfileCatalogue.R38() { return false; }
    if !ProfileCatalogue.R39() { return false; }
    if !ProfileCatalogue.R40() { return false; }
    if !ProfileCatalogue.R41() { return false; }
    if !ProfileCatalogue.R42() { return false; }
    if !ProfileCatalogue.R43() { return false; }
    if !ProfileCatalogue.R44() { return false; }
    if !ProfileCatalogue.R45() { return false; }
    if !ProfileCatalogue.R46() { return false; }
    if !ProfileCatalogue.R47() { return false; }
    if !ProfileCatalogue.R48() { return false; }
    if !ProfileCatalogue.R49() { return false; }
    if !ProfileCatalogue.R50() { return false; }
    if !ProfileCatalogue.R51() { return false; }
    if !ProfileCatalogue.R52() { return false; }
    if !ProfileCatalogue.R53() { return false; }
    if !ProfileCatalogue.R54() { return false; }
    if !ProfileCatalogue.R55() { return false; }
    if !ProfileCatalogue.R56() { return false; }
    if !ProfileCatalogue.R57() { return false; }
    if !ProfileCatalogue.R58() { return false; }
    if !ProfileCatalogue.R59() { return false; }
    if !ProfileCatalogue.R60() { return false; }
    if !ProfileCatalogue.R61() { return false; }
    if !ProfileCatalogue.R62() { return false; }
    if !ProfileCatalogue.R63() { return false; }
    if !ProfileCatalogue.R64() { return false; }
    if !ProfileCatalogue.R65() { return false; }
    if !ProfileCatalogue.R66() { return false; }
    if !ProfileCatalogue.R67() { return false; }
    if !ProfileCatalogue.R68() { return false; }
    if !ProfileCatalogue.R69() { return false; }
    if !ProfileCatalogue.R70() { return false; }
    if !ProfileCatalogue.R71() { return false; }
    if !ProfileCatalogue.R72() { return false; }
    if !ProfileCatalogue.R73() { return false; }
    if !ProfileCatalogue.R74() { return false; }
    if !ProfileCatalogue.R75() { return false; }
    if !ProfileCatalogue.R76() { return false; }
    if !ProfileCatalogue.R77() { return false; }
    if !ProfileCatalogue.R78() { return false; }
    if !ProfileCatalogue.R79() { return false; }
    if !ProfileCatalogue.R80() { return false; }
    if !ProfileCatalogue.R81() { return false; }
    if !ProfileCatalogue.R82() { return false; }
    if !ProfileCatalogue.R83() { return false; }
    if !ProfileCatalogue.R84() { return false; }
    if !ProfileCatalogue.R85() { return false; }
    if !ProfileCatalogue.R86() { return false; }
    if !ProfileCatalogue.R87() { return false; }
    if !ProfileCatalogue.R88() { return false; }
    if !ProfileCatalogue.R89() { return false; }
    if !ProfileCatalogue.R90() { return false; }
    if !ProfileCatalogue.R91() { return false; }
    if !ProfileCatalogue.R92() { return false; }
    if !ProfileCatalogue.R93() { return false; }
    if !ProfileCatalogue.R94() { return false; }
    if !ProfileCatalogue.R95() { return false; }
    if !ProfileCatalogue.R96() { return false; }
    if !ProfileCatalogue.R97() { return false; }
    if !ProfileCatalogue.R98() { return false; }
    if !ProfileCatalogue.R99() { return false; }
    if !ProfileCatalogue.R100() { return false; }
    if !ProfileCatalogue.R101() { return false; }
    if !ProfileCatalogue.R102() { return false; }
    if !ProfileCatalogue.R103() { return false; }
    if !ProfileCatalogue.R104() { return false; }
    if !ProfileCatalogue.R105() { return false; }
    if !ProfileCatalogue.R106() { return false; }
    if !ProfileCatalogue.R107() { return false; }
    if !ProfileCatalogue.R108() { return false; }
    if !ProfileCatalogue.R109() { return false; }
    if !ProfileCatalogue.R110() { return false; }
    if !ProfileCatalogue.R111() { return false; }
    if !ProfileCatalogue.R112() { return false; }
    if !ProfileCatalogue.R113() { return false; }
    if !ProfileCatalogue.R114() { return false; }
    if !ProfileCatalogue.R115() { return false; }
    if !ProfileCatalogue.R116() { return false; }
    if !ProfileCatalogue.R117() { return false; }
    if !ProfileCatalogue.R118() { return false; }
    if !ProfileCatalogue.R119() { return false; }
    if !ProfileCatalogue.R120() { return false; }
    if !ProfileCatalogue.R121() { return false; }
    if !ProfileCatalogue.R122() { return false; }
    if !ProfileCatalogue.R123() { return false; }
    if !ProfileCatalogue.R124() { return false; }
    if !ProfileCatalogue.R125() { return false; }
    if !ProfileCatalogue.R126() { return false; }
    if !ProfileCatalogue.R127() { return false; }
    if !ProfileCatalogue.R128() { return false; }
    if !ProfileCatalogue.R129() { return false; }
    if !ProfileCatalogue.R130() { return false; }
    if !ProfileCatalogue.R131() { return false; }
    if !ProfileCatalogue.R132() { return false; }
    if !ProfileCatalogue.R133() { return false; }
    if !ProfileCatalogue.R134() { return false; }
    if !ProfileCatalogue.R135() { return false; }
    if !ProfileCatalogue.R136() { return false; }
    if !ProfileCatalogue.R137() { return false; }
    if !ProfileCatalogue.R138() { return false; }
    if !ProfileCatalogue.R139() { return false; }
    if !ProfileCatalogue.R140() { return false; }
    if !ProfileCatalogue.R141() { return false; }
    if !ProfileCatalogue.R142() { return false; }
    if !ProfileCatalogue.R143() { return false; }
    if !ProfileCatalogue.R144() { return false; }
    if !ProfileCatalogue.R145() { return false; }
    if !ProfileCatalogue.R146() { return false; }
    if !ProfileCatalogue.R147() { return false; }
    if !ProfileCatalogue.R148() { return false; }
    if !ProfileCatalogue.R149() { return false; }
    if !ProfileCatalogue.R150() { return false; }
    if !ProfileCatalogue.R151() { return false; }
    if !ProfileCatalogue.R152() { return false; }
    if !ProfileCatalogue.R153() { return false; }
    if !ProfileCatalogue.R154() { return false; }
    if !ProfileCatalogue.R155() { return false; }
    if !ProfileCatalogue.R156() { return false; }
    if !ProfileCatalogue.R157() { return false; }
    if !ProfileCatalogue.R158() { return false; }
    if !ProfileCatalogue.R159() { return false; }
    if !ProfileCatalogue.R160() { return false; }
    if !ProfileCatalogue.R161() { return false; }
    if !ProfileCatalogue.R162() { return false; }
    if !ProfileCatalogue.R163() { return false; }
    if !ProfileCatalogue.R164() { return false; }
    if !ProfileCatalogue.R165() { return false; }
    if !ProfileCatalogue.R166() { return false; }
    if !ProfileCatalogue.R167() { return false; }
    if !ProfileCatalogue.R168() { return false; }
    if !ProfileCatalogue.R169() { return false; }
    if !ProfileCatalogue.R170() { return false; }
    if !ProfileCatalogue.R171() { return false; }
    if !ProfileCatalogue.R172() { return false; }
    if !ProfileCatalogue.R173() { return false; }
    if !ProfileCatalogue.R174() { return false; }
    if !ProfileCatalogue.R175() { return false; }
    if !ProfileCatalogue.R176() { return false; }
    if !ProfileCatalogue.R177() { return false; }
    if !ProfileCatalogue.R178() { return false; }
    if !ProfileCatalogue.R179() { return false; }
    if !ProfileCatalogue.R180() { return false; }
    if !ProfileCatalogue.R181() { return false; }
    if !ProfileCatalogue.R182() { return false; }
    if !ProfileCatalogue.R183() { return false; }
    if !ProfileCatalogue.R184() { return false; }
    if !ProfileCatalogue.R185() { return false; }
    if !ProfileCatalogue.R186() { return false; }
    if !ProfileCatalogue.R187() { return false; }
    if !ProfileCatalogue.LC2NewCool0() { return false; }
    if !ProfileCatalogue.LC2NewCool1() { return false; }
    if !ProfileCatalogue.LC2NewCool2() { return false; }
    if !ProfileCatalogue.LC2NewCool3() { return false; }
    if !ProfileCatalogue.LC2NewCool4() { return false; }
    return true;
  }
  private static func R0() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Central_Milestone_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Central_Milestone_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 179128377566ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 179380228168ul { return false; }
    return true;
  }
  private static func R1() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Central_Milestone_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Central_Milestone_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 3 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 3 { return false; }
    if TDBID.ToNumber(levels[0]) != 178678663256ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 178041547124ul { return false; }
    if TDBID.ToNumber(levels[1]) != 178735664193ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 178030882157ul { return false; }
    if TDBID.ToNumber(levels[2]) != 178590285930ul { return false; }
    if !IsDefined(record.GetLevelsItem(2)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[2] + t".dataPackage")) != 182685672366ul { return false; }
    return true;
  }
  private static func R2() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Central_Perk_1_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Central_Perk_1_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 165359360536ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 163630730146ul { return false; }
    return true;
  }
  private static func R3() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Central_Perk_1_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Central_Perk_1_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 166323201757ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 163756898151ul { return false; }
    return true;
  }
  private static func R4() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Central_Perk_1_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Central_Perk_1_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 166142259870ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 164145193764ul { return false; }
    return true;
  }
  private static func R5() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Central_Perk_1_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Central_Perk_1_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 166609870679ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 164612902637ul { return false; }
    return true;
  }
  private static func R6() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Central_Perk_3_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Central_Perk_3_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 166837035993ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 164304155235ul { return false; }
    return true;
  }
  private static func R7() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Central_Perk_3_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Central_Perk_3_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 166997139228ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 165235084966ul { return false; }
    return true;
  }
  private static func R8() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Central_Perk_3_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Central_Perk_3_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 167064589824ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 165672150678ul { return false; }
    return true;
  }
  private static func R9() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Inbetween_Left_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Inbetween_Left_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 2 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Central_Perk_3_2" { return false; }
    if !IsDefined(deps[1]) || deps[1].GetID() != t"NewPerks.Body_Left_Perk_3_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 166782899850ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 164483843888ul { return false; }
    return true;
  }
  private static func R10() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Inbetween_Right_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Inbetween_Right_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 2 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Central_Perk_3_1" { return false; }
    if !IsDefined(deps[1]) || deps[1].GetID() != t"NewPerks.Body_Right_Perk_3_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 168599320746ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 171132070160ul { return false; }
    return true;
  }
  private static func R11() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Left_Milestone_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Left_Milestone_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 2 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 2 { return false; }
    if TDBID.ToNumber(levels[0]) != 167013530646ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 163423083834ul { return false; }
    if TDBID.ToNumber(levels[1]) != 163404552483ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 167169471524ul { return false; }
    return true;
  }
  private static func R12() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Left_Milestone_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Left_Milestone_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 3 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 3 { return false; }
    if TDBID.ToNumber(levels[0]) != 167330916437ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 163674147193ul { return false; }
    if TDBID.ToNumber(levels[1]) != 163692186976ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 167426695271ul { return false; }
    if TDBID.ToNumber(levels[2]) != 171552881706ul { return false; }
    if !IsDefined(record.GetLevelsItem(2)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[2] + t".dataPackage")) != 168029543686ul { return false; }
    return true;
  }
  private static func R13() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Left_Perk_2_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Left_Perk_2_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 152986287123ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 150453366185ul { return false; }
    return true;
  }
  private static func R14() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Left_Perk_2_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Left_Perk_2_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 153281320085ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 151016834351ul { return false; }
    return true;
  }
  private static func R15() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Left_Perk_2_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Left_Perk_2_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 153883130204ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 151618808038ul { return false; }
    return true;
  }
  private static func R16() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Left_Perk_3_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Left_Perk_3_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 151921861587ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 153649345129ul { return false; }
    return true;
  }
  private static func R17() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Left_Perk_3_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Left_Perk_3_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 152046837526ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 154614353580ul { return false; }
    return true;
  }
  private static func R18() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Left_Perk_3_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Left_Perk_3_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 152232889173ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 154228808431ul { return false; }
    return true;
  }
  private static func R19() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Left_Perk_3_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Left_Perk_3_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 150687245980ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 152683263782ul { return false; }
    return true;
  }
  private static func R20() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Master_Perk_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Master_Perk_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 150343179537ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 152877108395ul { return false; }
    return true;
  }
  private static func R21() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Master_Perk_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Master_Perk_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 151274643924ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 153035649134ul { return false; }
    return true;
  }
  private static func R22() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Master_Perk_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Master_Perk_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 151126078871ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 153391572013ul { return false; }
    return true;
  }
  private static func R23() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Master_Perk_5);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Master_Perk_5" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 151880633373ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 153641803175ul { return false; }
    return true;
  }
  private static func R24() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Right_Milestone_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Right_Milestone_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 168207040699ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 170471362817ul { return false; }
    return true;
  }
  private static func R25() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Right_Milestone_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Right_Milestone_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 2 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 2 { return false; }
    if TDBID.ToNumber(levels[0]) != 169238187240ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 169809522116ul { return false; }
    if TDBID.ToNumber(levels[1]) != 172678567280ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 174709048522ul { return false; }
    return true;
  }
  private static func R26() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Right_Milestone_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Right_Milestone_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 3 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 3 { return false; }
    if TDBID.ToNumber(levels[0]) != 169384532139ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 170155882887ul { return false; }
    if TDBID.ToNumber(levels[1]) != 175484681806ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 172700327778ul { return false; }
    if TDBID.ToNumber(levels[2]) != 172651191163ul { return false; }
    if !IsDefined(record.GetLevelsItem(2)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[2] + t".dataPackage")) != 174523877098ul { return false; }
    return true;
  }
  private static func R27() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Right_Perk_2_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Right_Perk_2_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 157890469287ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 156129299485ul { return false; }
    return true;
  }
  private static func R28() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Right_Perk_2_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Right_Perk_2_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 158822326626ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 156288495832ul { return false; }
    return true;
  }
  private static func R29() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Right_Perk_2_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Right_Perk_2_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 158611240225ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 156581635227ul { return false; }
    return true;
  }
  private static func R30() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Right_Perk_2_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Right_Perk_2_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 156927138024ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 154897697106ul { return false; }
    return true;
  }
  private static func R31() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Right_Perk_3_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Right_Perk_3_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 156590715633ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R32() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Body_Right_Perk_3_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Body_Right_Perk_3_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.BodyAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Body_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 155608858274ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 157337513752ul { return false; }
    return true;
  }
  private static func R33() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Central_Milestone_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Central_Milestone_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 180326307851ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 177792371121ul { return false; }
    return true;
  }
  private static func R34() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Central_Milestone_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Central_Milestone_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 3 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 3 { return false; }
    if TDBID.ToNumber(levels[0]) != 178873958427ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 177363902775ul { return false; }
    if TDBID.ToNumber(levels[1]) != 177383122222ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 178969085993ul { return false; }
    if TDBID.ToNumber(levels[2]) != 182688087712ul { return false; }
    if !IsDefined(record.GetLevelsItem(2)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[2] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R35() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Central_Perk_1_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Central_Perk_1_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 167334236996ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 165036196606ul { return false; }
    return true;
  }
  private static func R36() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Central_Perk_1_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Central_Perk_1_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 166638186369ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 164641226299ul { return false; }
    return true;
  }
  private static func R37() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Central_Perk_1_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Central_Perk_1_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 166571910813ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 166420715019ul { return false; }
    return true;
  }
  private static func R38() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Central_Perk_3_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Central_Perk_3_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 166120221317ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 164089576255ul { return false; }
    return true;
  }
  private static func R39() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Central_Perk_3_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Central_Perk_3_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 165692069440ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 163427715066ul { return false; }
    return true;
  }
  private static func R40() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Central_Perk_3_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Central_Perk_3_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 167086272458ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R41() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Inbetween_Left_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Inbetween_Left_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Left_Perk_2_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 166291065749ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R42() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Inbetween_Left_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Inbetween_Left_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Central_Perk_3_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 166828732224ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 165905915862ul { return false; }
    return true;
  }
  private static func R43() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Inbetween_Right_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Inbetween_Right_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Right_Perk_3_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 168927862698ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 168105979708ul { return false; }
    return true;
  }
  private static func R44() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Left_Milestone_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Left_Milestone_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 166858357017ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 164290963619ul { return false; }
    return true;
  }
  private static func R45() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Left_Milestone_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Left_Milestone_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 2 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 2 { return false; }
    if TDBID.ToNumber(levels[0]) != 166967199196ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 163444368624ul { return false; }
    if TDBID.ToNumber(levels[1]) != 165789957496ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R46() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Left_Milestone_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Left_Milestone_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 3 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 3 { return false; }
    if TDBID.ToNumber(levels[0]) != 167361008031ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 163635540147ul { return false; }
    if TDBID.ToNumber(levels[1]) != 165601798459ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 169996988325ul { return false; }
    if TDBID.ToNumber(levels[2]) != 167687797254ul { return false; }
    if !IsDefined(record.GetLevelsItem(2)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[2] + t".dataPackage")) != 171484157697ul { return false; }
    return true;
  }
  private static func R47() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Left_Perk_2_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Left_Perk_2_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 150842225295ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 152100307481ul { return false; }
    return true;
  }
  private static func R48() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Left_Perk_2_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Left_Perk_2_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 151673355996ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 153702821734ul { return false; }
    return true;
  }
  private static func R49() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Left_Perk_2_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Left_Perk_2_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 151130446345ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 151516392095ul { return false; }
    return true;
  }
  private static func R50() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Left_Perk_2_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Left_Perk_2_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 150918776662ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 153452582636ul { return false; }
    return true;
  }
  private static func R51() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Left_Perk_3_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Left_Perk_3_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 153149529561ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 151152561251ul { return false; }
    return true;
  }
  private static func R52() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Left_Perk_3_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Left_Perk_3_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 152771322140ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 150473289894ul { return false; }
    return true;
  }
  private static func R53() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Left_Perk_3_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Left_Perk_3_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 154377471433ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 152582124895ul { return false; }
    return true;
  }
  private static func R54() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Left_Perk_3_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Left_Perk_3_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 154131962006ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 152403331372ul { return false; }
    return true;
  }
  private static func R55() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Master_Perk_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Master_Perk_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 154458727195ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 152194282145ul { return false; }
    return true;
  }
  private static func R56() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Master_Perk_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Master_Perk_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 153813000158ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 151782510180ul { return false; }
    return true;
  }
  private static func R57() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Master_Perk_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Master_Perk_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 2 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Central_Milestone_3" { return false; }
    if !IsDefined(deps[1]) || deps[1].GetID() != t"NewPerks.Cool_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 153744660162ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 153492809300ul { return false; }
    return true;
  }
  private static func R58() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Right_Milestone_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Right_Milestone_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 168766412589ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 171031807639ul { return false; }
    return true;
  }
  private static func R59() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Right_Milestone_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Right_Milestone_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 2 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 2 { return false; }
    if TDBID.ToNumber(levels[0]) != 167600790398ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 171459443282ul { return false; }
    if TDBID.ToNumber(levels[1]) != 171474337355ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 167689491276ul { return false; }
    return true;
  }
  private static func R60() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Right_Milestone_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Right_Milestone_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 3 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 3 { return false; }
    if TDBID.ToNumber(levels[0]) != 167817383741ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 171743931921ul { return false; }
    if TDBID.ToNumber(levels[1]) != 171728546312ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 167980402447ul { return false; }
    if TDBID.ToNumber(levels[2]) != 172548637124ul { return false; }
    if !IsDefined(record.GetLevelsItem(2)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[2] + t".dataPackage")) != 174799180903ul { return false; }
    return true;
  }
  private static func R61() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Right_Perk_1_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Right_Perk_1_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Right_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 158071173584ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 157752066374ul { return false; }
    return true;
  }
  private static func R62() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Right_Perk_1_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Right_Perk_1_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Right_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 156821667203ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 155059612729ul { return false; }
    return true;
  }
  private static func R63() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Right_Perk_2_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Right_Perk_2_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 156030523345ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R64() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Right_Perk_2_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Right_Perk_2_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 155066489730ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 156827617848ul { return false; }
    return true;
  }
  private static func R65() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Right_Perk_2_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Right_Perk_2_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 156679470935ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 154850938817ul { return false; }
    return true;
  }
  private static func R66() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Right_Perk_2_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Right_Perk_2_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 156392268296ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 158657803186ul { return false; }
    return true;
  }
  private static func R67() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Right_Perk_3_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Right_Perk_3_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 158421825671ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R68() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Right_Perk_3_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Right_Perk_3_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 158295131202ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 155728827896ul { return false; }
    return true;
  }
  private static func R69() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Right_Perk_3_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Cool_Right_Perk_3_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Cool_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 157441228232ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R70() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Espionage_Central_Milestone_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Espionage_Central_Milestone_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.EspionageAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 0 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 198853080668ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 198568183498ul { return false; }
    return true;
  }
  private static func R71() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Espionage_Central_Perk_1_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Espionage_Central_Perk_1_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.EspionageAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 0 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Espionage_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 184792270958ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 187358714324ul { return false; }
    return true;
  }
  private static func R72() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Espionage_Central_Perk_1_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Espionage_Central_Perk_1_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.EspionageAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 0 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Espionage_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 185907299389ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 185756775595ul { return false; }
    return true;
  }
  private static func R73() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Espionage_Central_Perk_1_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Espionage_Central_Perk_1_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.EspionageAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 0 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Espionage_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 186286559358ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 185363882216ul { return false; }
    return true;
  }
  private static func R74() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Espionage_Central_Perk_1_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Espionage_Central_Perk_1_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.EspionageAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 0 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Espionage_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 185974197537ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 188272106651ul { return false; }
    return true;
  }
  private static func R75() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Espionage_Left_Milestone_Perk);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Espionage_Left_Milestone_Perk" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.EspionageAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 0 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 200503312945ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 201224549031ul { return false; }
    return true;
  }
  private static func R76() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Espionage_Left_Perk_1_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Espionage_Left_Perk_1_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.EspionageAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 0 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Espionage_Left_Milestone_Perk" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 174351846832ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 171818048522ul { return false; }
    return true;
  }
  private static func R77() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Espionage_Right_Milestone_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Espionage_Right_Milestone_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.EspionageAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 0 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 191395217760ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 189129691354ul { return false; }
    return true;
  }
  private static func R78() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Espionage_Right_Perk_1_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Espionage_Right_Perk_1_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.EspionageAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 0 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Espionage_Right_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 178401787766ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R79() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Central_Milestone_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Central_Milestone_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 211053589430ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 213587550732ul { return false; }
    return true;
  }
  private static func R80() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Central_Milestone_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Central_Milestone_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 2 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 2 { return false; }
    if TDBID.ToNumber(levels[0]) != 212287111141ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 212655562441ul { return false; }
    if TDBID.ToNumber(levels[1]) != 212234009596ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 212671109840ul { return false; }
    return true;
  }
  private static func R81() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Central_Milestone_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Central_Milestone_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 3 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 3 { return false; }
    if TDBID.ToNumber(levels[0]) != 212503833510ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 212940180106ul { return false; }
    if TDBID.ToNumber(levels[1]) != 212556509119ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 212925189779ul { return false; }
    if TDBID.ToNumber(levels[2]) != 212415062932ul { return false; }
    if !IsDefined(record.GetLevelsItem(2)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[2] + t".dataPackage")) != 218272620438ul { return false; }
    return true;
  }
  private static func R82() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Central_Perk_1_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Central_Perk_1_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 200159055007ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 197625224485ul { return false; }
    return true;
  }
  private static func R83() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Central_Perk_1_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Central_Perk_1_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 200318251098ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 198557082080ul { return false; }
    return true;
  }
  private static func R84() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Central_Perk_1_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Central_Perk_1_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 200598807577ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 198333412771ul { return false; }
    return true;
  }
  private static func R85() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Central_Perk_2_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Central_Perk_2_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 197627914910ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 200160836388ul { return false; }
    return true;
  }
  private static func R86() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Central_Perk_2_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Central_Perk_2_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 198542071387ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R87() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Central_Perk_2_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Central_Perk_2_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 198331630104ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 200596116386ul { return false; }
    return true;
  }
  private static func R88() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Central_Perk_2_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Central_Perk_2_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 198795194321ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 201059516011ul { return false; }
    return true;
  }
  private static func R89() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Central_Perk_3_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Central_Perk_3_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 200823567710ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 199096083684ul { return false; }
    return true;
  }
  private static func R90() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Central_Perk_3_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Central_Perk_3_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 199926642957ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 201788574107ul { return false; }
    return true;
  }
  private static func R91() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Central_Perk_3_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Central_Perk_3_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 201543802328ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 199547882594ul { return false; }
    return true;
  }
  private static func R92() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Inbetween_Left_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Inbetween_Left_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Perk_2_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 201195869262ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 198662948340ul { return false; }
    return true;
  }
  private static func R93() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Inbetween_Left_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Inbetween_Left_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 2 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Left_Perk_3_1" { return false; }
    if !IsDefined(deps[1]) || deps[1].GetID() != t"NewPerks.Intelligence_Central_Perk_3_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 201046507533ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 199015993783ul { return false; }
    return true;
  }
  private static func R94() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Inbetween_Right_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Inbetween_Right_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 2 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Perk_2_1" { return false; }
    if !IsDefined(deps[1]) || deps[1].GetID() != t"NewPerks.Intelligence_Right_Perk_2_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 202499964220ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 205033925766ul { return false; }
    return true;
  }
  private static func R95() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Left_Milestone_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Left_Milestone_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 200622302914ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 198357825400ul { return false; }
    return true;
  }
  private static func R96() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Left_Milestone_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Left_Milestone_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 2 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Left_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 2 { return false; }
    if TDBID.ToNumber(levels[0]) != 201738644113ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 197946051517ul { return false; }
    if TDBID.ToNumber(levels[1]) != 201861541512ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 197869227940ul { return false; }
    return true;
  }
  private static func R97() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Left_Milestone_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Left_Milestone_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 3 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 3 { return false; }
    if TDBID.ToNumber(levels[0]) != 201594273490ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 197601665022ul { return false; }
    if TDBID.ToNumber(levels[1]) != 201470884555ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 197679111143ul { return false; }
    if TDBID.ToNumber(levels[2]) != 201346512608ul { return false; }
    if !IsDefined(record.GetLevelsItem(2)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[2] + t".dataPackage")) != 204110735846ul { return false; }
    return true;
  }
  private static func R98() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Left_Perk_1_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Left_Perk_1_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Left_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 187092804450ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 185062191832ul { return false; }
    return true;
  }
  private static func R99() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Left_Perk_1_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Left_Perk_1_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Left_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 187738398631ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 185474076189ul { return false; }
    return true;
  }
  private static func R100() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Left_Perk_2_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Left_Perk_2_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 185060803939ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 187090244825ul { return false; }
    return true;
  }
  private static func R101() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Left_Perk_2_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Left_Perk_2_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 185488308646ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R102() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Left_Perk_2_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Left_Perk_2_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Left_Perk_2_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 186018094451ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 185632419301ul { return false; }
    return true;
  }
  private static func R103() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Left_Perk_2_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Left_Perk_2_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 186242596908ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 188003766678ul { return false; }
    return true;
  }
  private static func R104() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Left_Perk_3_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Left_Perk_3_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 188306758307ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 186008750873ul { return false; }
    return true;
  }
  private static func R105() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Left_Perk_3_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Left_Perk_3_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 188684445286ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 186687518684ul { return false; }
    return true;
  }
  private static func R106() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Left_Perk_3_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Left_Perk_3_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 188616109946ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 187324063724ul { return false; }
    return true;
  }
  private static func R107() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Master_Perk_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Master_Perk_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 186997564513ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 184967050715ul { return false; }
    return true;
  }
  private static func R108() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Master_Perk_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Master_Perk_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 187487112423ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 185725033821ul { return false; }
    return true;
  }
  private static func R109() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Master_Perk_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Master_Perk_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 2 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Central_Milestone_3" { return false; }
    if !IsDefined(deps[1]) || deps[1].GetID() != t"NewPerks.Intelligence_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 187963220270ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 186201043092ul { return false; }
    return true;
  }
  private static func R110() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Right_Milestone_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Right_Milestone_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 202621231608ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 203376398702ul { return false; }
    return true;
  }
  private static func R111() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Right_Milestone_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Right_Milestone_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 2 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 2 { return false; }
    if TDBID.ToNumber(levels[0]) != 202209991997ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 206068907025ul { return false; }
    if TDBID.ToNumber(levels[1]) != 206908511318ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 209477628259ul { return false; }
    return true;
  }
  private static func R112() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Right_Milestone_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Right_Milestone_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 3 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 3 { return false; }
    if TDBID.ToNumber(levels[0]) != 201928247678ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 205853485138ul { return false; }
    if TDBID.ToNumber(levels[1]) != 209437802344ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 207720000203ul { return false; }
    if TDBID.ToNumber(levels[2]) != 207578588896ul { return false; }
    if !IsDefined(record.GetLevelsItem(2)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[2] + t".dataPackage")) != 206756304502ul { return false; }
    return true;
  }
  private static func R113() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Right_Perk_2_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Right_Perk_2_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 192812930740ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 191454045730ul { return false; }
    return true;
  }
  private static func R114() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Right_Perk_2_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Right_Perk_2_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 191830809319ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 189834759005ul { return false; }
    return true;
  }
  private static func R115() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Right_Perk_3_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Right_Perk_3_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 190354438626ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 192385083480ul { return false; }
    return true;
  }
  private static func R116() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Intelligence_Right_Perk_3_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Intelligence_Right_Perk_3_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.IntelligenceAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Intelligence_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 190783096103ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 193047450781ul { return false; }
    return true;
  }
  private static func R117() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Central_Milestone_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Central_Milestone_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 196800710788ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 196045682706ul { return false; }
    return true;
  }
  private static func R118() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Central_Milestone_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Central_Milestone_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 2 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 2 { return false; }
    if TDBID.ToNumber(levels[0]) != 197227820097ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 193369986413ul { return false; }
    if TDBID.ToNumber(levels[1]) != 193320849780ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 195250430434ul { return false; }
    return true;
  }
  private static func R119() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Central_Milestone_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Central_Milestone_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 3 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Central_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 3 { return false; }
    if TDBID.ToNumber(levels[0]) != 197514665986ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 193588412718ul { return false; }
    if TDBID.ToNumber(levels[1]) != 193636926775ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 197334738992ul { return false; }
    if TDBID.ToNumber(levels[2]) != 201548637376ul { return false; }
    if !IsDefined(record.GetLevelsItem(2)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[2] + t".dataPackage")) != 200156058710ul { return false; }
    return true;
  }
  private static func R120() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Central_Perk_1_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Central_Perk_1_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 181072142729ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 181994688799ul { return false; }
    return true;
  }
  private static func R121() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Central_Perk_1_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Central_Perk_1_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 180677025100ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 182103551450ul { return false; }
    return true;
  }
  private static func R122() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Central_Perk_1_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Central_Perk_1_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 180494240015ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 182289480089ul { return false; }
    return true;
  }
  private static func R123() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Central_Perk_1_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Central_Perk_1_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 182035604678ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 180743951440ul { return false; }
    return true;
  }
  private static func R124() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Central_Perk_2_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Central_Perk_2_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Central_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 183716345630ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 181987813028ul { return false; }
    return true;
  }
  private static func R125() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Central_Perk_2_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Central_Perk_2_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Central_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 184680827867ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 182114359905ul { return false; }
    return true;
  }
  private static func R126() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Central_Perk_2_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Central_Perk_2_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Central_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 184292401048ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 182295432738ul { return false; }
    return true;
  }
  private static func R127() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Central_Perk_2_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Central_Perk_2_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Central_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 184612848327ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 182751048273ul { return false; }
    return true;
  }
  private static func R128() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Central_Perk_3_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Central_Perk_3_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 181619401869ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 181434782747ul { return false; }
    return true;
  }
  private static func R129() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Central_Perk_3_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Central_Perk_3_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 181078589528ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 183344124386ul { return false; }
    return true;
  }
  private static func R130() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Inbetween_Left_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Inbetween_Left_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 2 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Left_Perk_3_1" { return false; }
    if !IsDefined(deps[1]) || deps[1].GetID() != t"NewPerks.Reflexes_Central_Perk_3_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 182495948059ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 180566629773ul { return false; }
    return true;
  }
  private static func R131() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Inbetween_Right_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Inbetween_Right_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 2 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Central_Perk_2_1" { return false; }
    if !IsDefined(deps[1]) || deps[1].GetID() != t"NewPerks.Reflexes_Right_Perk_2_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 188048305217ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 186051214843ul { return false; }
    return true;
  }
  private static func R132() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Left_Milestone_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Left_Milestone_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 182332111682ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 184329071352ul { return false; }
    return true;
  }
  private static func R133() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Left_Milestone_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Left_Milestone_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 2 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 2 { return false; }
    if TDBID.ToNumber(levels[0]) != 181418145553ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 183934080573ul { return false; }
    if TDBID.ToNumber(levels[1]) != 183127089842ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 181537968053ul { return false; }
    return true;
  }
  private static func R134() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Left_Milestone_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Left_Milestone_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 3 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 3 { return false; }
    if TDBID.ToNumber(levels[0]) != 181095768914ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 183679599230ul { return false; }
    if TDBID.ToNumber(levels[1]) != 181797559286ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 186437859483ul { return false; }
    if TDBID.ToNumber(levels[2]) != 184974262335ul { return false; }
    if !IsDefined(record.GetLevelsItem(2)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[2] + t".dataPackage")) != 185566862286ul { return false; }
    return true;
  }
  private static func R135() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Left_Perk_2_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Left_Perk_2_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 170354878483ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 168325314985ul { return false; }
    return true;
  }
  private static func R136() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Left_Perk_2_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Left_Perk_2_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 170700454992ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 168166649322ul { return false; }
    return true;
  }
  private static func R137() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Left_Perk_2_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Left_Perk_2_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 171176579481ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 168642609187ul { return false; }
    return true;
  }
  private static func R138() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Left_Perk_3_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Left_Perk_3_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 168157379456ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 168878590742ul { return false; }
    return true;
  }
  private static func R139() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Left_Perk_3_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Left_Perk_3_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 169256941523ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 171554809449ul { return false; }
    return true;
  }
  private static func R140() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Left_Perk_3_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Left_Perk_3_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 169634751376ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 171363381802ul { return false; }
    return true;
  }
  private static func R141() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Left_Perk_3_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Left_Perk_3_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 167963364953ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 169691897827ul { return false; }
    return true;
  }
  private static func R142() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Master_Perk_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Master_Perk_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 167770830292ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 170035176558ul { return false; }
    return true;
  }
  private static func R143() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Master_Perk_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Master_Perk_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 168416413969ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 170447067307ul { return false; }
    return true;
  }
  private static func R144() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Master_Perk_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Master_Perk_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 168948313540ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 170592095464ul { return false; }
    return true;
  }
  private static func R145() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Master_Perk_5);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Master_Perk_5" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 168879973592ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 170910463330ul { return false; }
    return true;
  }
  private static func R146() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Right_Milestone_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Right_Milestone_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 2 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Central_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 2 { return false; }
    if TDBID.ToNumber(levels[0]) != 188875459648ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 185083407724ul { return false; }
    if TDBID.ToNumber(levels[1]) != 191482494222ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 192774000024ul { return false; }
    return true;
  }
  private static func R147() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Right_Milestone_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Right_Milestone_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 3 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 3 { return false; }
    if TDBID.ToNumber(levels[0]) != 188687177731ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 184695109935ul { return false; }
    if TDBID.ToNumber(levels[1]) != 190927281666ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 191564971822ul { return false; }
    if TDBID.ToNumber(levels[2]) != 191617088311ul { return false; }
    if !IsDefined(record.GetLevelsItem(2)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[2] + t".dataPackage")) != 191041934896ul { return false; }
    return true;
  }
  private static func R148() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Right_Perk_2_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Right_Perk_2_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 172469888752ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 174768846666ul { return false; }
    return true;
  }
  private static func R149() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Right_Perk_2_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Right_Perk_2_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Right_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 173519121059ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 172093119029ul { return false; }
    return true;
  }
  private static func R150() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Right_Perk_2_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Right_Perk_2_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Right_Perk_2_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 173710294752ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 171915578998ul { return false; }
    return true;
  }
  private static func R151() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Right_Perk_3_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Right_Perk_3_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 175717185840ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 173686532234ul { return false; }
    return true;
  }
  private static func R152() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Right_Perk_3_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Right_Perk_3_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 174759764256ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 175145308598ul { return false; }
    return true;
  }
  private static func R153() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Reflexes_Right_Perk_3_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Reflexes_Right_Perk_3_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.ReflexesAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Reflexes_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 175357496553ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 174534966399ul { return false; }
    return true;
  }
  private static func R154() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Central_Milestone_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Central_Milestone_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 2 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 2 { return false; }
    if TDBID.ToNumber(levels[0]) != 179908644862ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 176318738130ul { return false; }
    if TDBID.ToNumber(levels[1]) != 176261933771ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 180082411468ul { return false; }
    return true;
  }
  private static func R155() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Central_Milestone_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Central_Milestone_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 3 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Central_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 3 { return false; }
    if TDBID.ToNumber(levels[0]) != 180189338557ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 176531012241ul { return false; }
    if TDBID.ToNumber(levels[1]) != 176588373640ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 180300845967ul { return false; }
    if TDBID.ToNumber(levels[2]) != 183457439590ul { return false; }
    if !IsDefined(record.GetLevelsItem(2)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[2] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R156() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Central_Perk_2_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Central_Perk_2_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Central_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 167105083560ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 165880137790ul { return false; }
    return true;
  }
  private static func R157() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Central_Perk_2_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Central_Perk_2_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Central_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 166005781755ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 164278199617ul { return false; }
    return true;
  }
  private static func R158() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Central_Perk_2_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Central_Perk_2_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Central_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 166191702200ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R159() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Central_Perk_2_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Central_Perk_2_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Central_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 166793661809ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 164494580939ul { return false; }
    return true;
  }
  private static func R160() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Central_Perk_3_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Central_Perk_3_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 164797667326ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 166559843908ul { return false; }
    return true;
  }
  private static func R161() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Central_Perk_3_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Central_Perk_3_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 163481312173ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R162() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Central_Perk_3_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Central_Perk_3_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 91068214685ul { return false; }
    if IsDefined(record.GetLevelsItem(0)) { return false; } // exact stock absent binding
    return true;
  }
  private static func R163() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Central_Perk_3_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Central_Perk_3_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 163546632881ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 165577147147ul { return false; }
    return true;
  }
  private static func R164() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Inbetween_Left_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Inbetween_Left_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 2 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Left_Perk_3_01" { return false; }
    if !IsDefined(deps[1]) || deps[1].GetID() != t"NewPerks.Tech_Central_Perk_3_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 164617970349ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 166613988119ul { return false; }
    return true;
  }
  private static func R165() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Inbetween_Right_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Inbetween_Right_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Central_Perk_2_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 171592789622ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R166() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Left_Milestone_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Left_Milestone_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 163925312610ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 166224238040ul { return false; }
    return true;
  }
  private static func R167() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Left_Milestone_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Left_Milestone_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 2 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Left_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 2 { return false; }
    if TDBID.ToNumber(levels[0]) != 164890658865ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 165527267613ul { return false; }
    if TDBID.ToNumber(levels[1]) != 167409048978ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 163710202005ul { return false; }
    return true;
  }
  private static func R168() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Left_Milestone_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Left_Milestone_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 3 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 3 { return false; }
    if TDBID.ToNumber(levels[0]) != 165142649970ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 165847678302ul { return false; }
    if TDBID.ToNumber(levels[1]) != 167187073489ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 163386516694ul { return false; }
    if TDBID.ToNumber(levels[2]) != 170904382230ul { return false; }
    if !IsDefined(record.GetLevelsItem(2)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[2] + t".dataPackage")) != 168104709667ul { return false; }
    return true;
  }
  private static func R169() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Left_Perk_1_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Left_Perk_1_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Left_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 152566461150ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 150804243300ul { return false; }
    return true;
  }
  private static func R170() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Left_Perk_1_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Left_Perk_1_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Left_Milestone_1" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 153480482331ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 150947700641ul { return false; }
    return true;
  }
  private static func R171() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Left_Perk_2_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Left_Perk_2_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 150798406879ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 152559437157ul { return false; }
    return true;
  }
  private static func R172() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Left_Perk_2_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Left_Perk_2_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 150957467674ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 153491437984ul { return false; }
    return true;
  }
  private static func R173() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Left_Perk_2_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Left_Perk_2_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 151175248985ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 0ul { return false; }
    return true;
  }
  private static func R174() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Left_Perk_2_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Left_Perk_2_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 9 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Left_Milestone_2" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 151781265808ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 153810829354ul { return false; }
    return true;
  }
  private static func R175() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Left_Perk_3_01);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Left_Perk_3_01" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 155576308102ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 157304963132ul { return false; }
    return true;
  }
  private static func R176() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Left_Perk_3_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Left_Perk_3_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 154153973722ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 152425440864ul { return false; }
    return true;
  }
  private static func R177() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Left_Perk_3_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Left_Perk_3_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 154403988377ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 152105955875ul { return false; }
    return true;
  }
  private static func R178() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Left_Perk_3_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Left_Perk_3_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Left_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 152862494288ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 150564626410ul { return false; }
    return true;
  }
  private static func R179() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Master_Perk_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Master_Perk_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 2 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Left_Milestone_3" { return false; }
    if !IsDefined(deps[1]) || deps[1].GetID() != t"NewPerks.Tech_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 153449892120ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 150917011618ul { return false; }
    return true;
  }
  private static func R180() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Master_Perk_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Master_Perk_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Central_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 153228975451ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 151198485729ul { return false; }
    return true;
  }
  private static func R181() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Master_Perk_5);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Master_Perk_5" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 20 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 154051732689ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 151518950763ul { return false; }
    return true;
  }
  private static func R182() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Right_Milestone_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Right_Milestone_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 4 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 169859318308ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 167863309214ul { return false; }
    return true;
  }
  private static func R183() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Right_Milestone_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Right_Milestone_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 3 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 0 { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 3 { return false; }
    if TDBID.ToNumber(levels[0]) != 171087141428ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 168503606040ul { return false; }
    if TDBID.ToNumber(levels[1]) != 168526429953ul { return false; }
    if !IsDefined(record.GetLevelsItem(1)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1] + t".dataPackage")) != 171182985734ul { return false; }
    if TDBID.ToNumber(levels[2]) != 172380646755ul { return false; }
    if !IsDefined(record.GetLevelsItem(2)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[2] + t".dataPackage")) != 175217854550ul { return false; }
    return true;
  }
  private static func R184() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Right_Perk_3_1);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Right_Perk_3_1" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 158508565506ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 157049418900ul { return false; }
    return true;
  }
  private static func R185() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Right_Perk_3_2);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Right_Perk_3_2" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 158348998855ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 157459597393ul { return false; }
    return true;
  }
  private static func R186() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Right_Perk_3_3);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Right_Perk_3_3" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 157994118276ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 157809237010ul { return false; }
    return true;
  }
  private static func R187() -> Bool {
    let record = RPGManager.GetNewPerkRecord(gamedataNewPerkType.Tech_Right_Perk_3_4);
    if !IsDefined(record) || record.GetID() != t"NewPerks.Tech_Right_Perk_3_4" || !IsDefined(record.Attribute()) ||
      record.Attribute().GetID() != t"NewPerks.TechnicalAbilityAttributeData" ||
      record.GetLevelsCount() != 1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints() != 15 { return false; }
    let deps: array<wref<NewPerk_Record>>; record.RequiresPerks(deps);
    if ArraySize(deps) != 1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID() != t"NewPerks.Tech_Right_Milestone_3" { return false; }
    let levels = TweakDBInterface.GetForeignKeyArray(record.GetID() + t".levels");
    if ArraySize(levels) != 1 { return false; }
    if TDBID.ToNumber(levels[0]) != 158281019867ul { return false; }
    if !IsDefined(record.GetLevelsItem(0)) { return false; }
    if TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0] + t".dataPackage")) != 155747213409ul { return false; }
    return true;
  }

  private static func LC2NewCool0() -> Bool {
    let record=RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Central_Milestone_2);
    if !IsDefined(record) || record.GetID()!=t"NewPerks.Cool_Central_Milestone_2" || NotEquals(record.Type(),gamedataNewPerkType.Cool_Central_Milestone_2) || !IsDefined(record.Attribute()) || record.Attribute().GetID()!=t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount()!=2 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints()!=9 { return false; }
    let deps:array<wref<NewPerk_Record>>;record.RequiresPerks(deps);
    if ArraySize(deps)!=0 { return false; }
    let levels=TweakDBInterface.GetForeignKeyArray(record.GetID()+t".levels");
    if ArraySize(levels)!=2 { return false; }
    if TDBID.ToNumber(levels[0])!=179092788312ul || !IsDefined(record.GetLevelsItem(0)) || TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0]+t".dataPackage"))!=177650627956ul { return false; }
    if TDBID.ToNumber(levels[1])!=179141791809ul || !IsDefined(record.GetLevelsItem(1)) || TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[1]+t".dataPackage"))!=177630916973ul { return false; }
    return true;
  }
  private static func LC2NewCool1() -> Bool {
    let record=RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Central_Perk_2_1);
    if !IsDefined(record) || record.GetID()!=t"NewPerks.Cool_Central_Perk_2_1" || NotEquals(record.Type(),gamedataNewPerkType.Cool_Central_Perk_2_1) || !IsDefined(record.Attribute()) || record.Attribute().GetID()!=t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount()!=1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints()!=9 { return false; }
    let deps:array<wref<NewPerk_Record>>;record.RequiresPerks(deps);
    if ArraySize(deps)!=1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID()!=t"NewPerks.Cool_Central_Milestone_2" { return false; }
    let levels=TweakDBInterface.GetForeignKeyArray(record.GetID()+t".levels");
    if ArraySize(levels)!=1 { return false; }
    if TDBID.ToNumber(levels[0])!=163661776339ul || !IsDefined(record.GetLevelsItem(0)) || TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0]+t".dataPackage"))!=167320151295ul { return false; }
    return true;
  }
  private static func LC2NewCool2() -> Bool {
    let record=RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Central_Perk_2_2);
    if !IsDefined(record) || record.GetID()!=t"NewPerks.Cool_Central_Perk_2_2" || NotEquals(record.Type(),gamedataNewPerkType.Cool_Central_Perk_2_2) || !IsDefined(record.Attribute()) || record.Attribute().GetID()!=t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount()!=1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints()!=9 { return false; }
    let deps:array<wref<NewPerk_Record>>;record.RequiresPerks(deps);
    if ArraySize(deps)!=1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID()!=t"NewPerks.Cool_Central_Milestone_2" { return false; }
    let levels=TweakDBInterface.GetForeignKeyArray(record.GetID()+t".levels");
    if ArraySize(levels)!=1 { return false; }
    if TDBID.ToNumber(levels[0])!=163788470550ul || !IsDefined(record.GetLevelsItem(0)) || TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0]+t".dataPackage"))!=166639949882ul { return false; }
    return true;
  }
  private static func LC2NewCool3() -> Bool {
    let record=RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Central_Perk_2_3);
    if !IsDefined(record) || record.GetID()!=t"NewPerks.Cool_Central_Perk_2_3" || NotEquals(record.Type(),gamedataNewPerkType.Cool_Central_Perk_2_3) || !IsDefined(record.Attribute()) || record.Attribute().GetID()!=t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount()!=1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints()!=9 { return false; }
    let deps:array<wref<NewPerk_Record>>;record.RequiresPerks(deps);
    if ArraySize(deps)!=1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID()!=t"NewPerks.Cool_Central_Milestone_2" { return false; }
    let levels=TweakDBInterface.GetForeignKeyArray(record.GetID()+t".levels");
    if ArraySize(levels)!=1 { return false; }
    if TDBID.ToNumber(levels[0])!=164114115925ul || !IsDefined(record.GetLevelsItem(0)) || TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0]+t".dataPackage"))!=166899272825ul { return false; }
    return true;
  }
  private static func LC2NewCool4() -> Bool {
    let record=RPGManager.GetNewPerkRecord(gamedataNewPerkType.Cool_Central_Perk_2_4);
    if !IsDefined(record) || record.GetID()!=t"NewPerks.Cool_Central_Perk_2_4" || NotEquals(record.Type(),gamedataNewPerkType.Cool_Central_Perk_2_4) || !IsDefined(record.Attribute()) || record.Attribute().GetID()!=t"NewPerks.CoolAttributeData" ||
      record.GetLevelsCount()!=1 || !IsDefined(record.Tier()) || record.Tier().RequiredAttributePoints()!=9 { return false; }
    let deps:array<wref<NewPerk_Record>>;record.RequiresPerks(deps);
    if ArraySize(deps)!=1 { return false; }
    if !IsDefined(deps[0]) || deps[0].GetID()!=t"NewPerks.Cool_Central_Milestone_2" { return false; }
    let levels=TweakDBInterface.GetForeignKeyArray(record.GetID()+t".levels");
    if ArraySize(levels)!=1 { return false; }
    if TDBID.ToNumber(levels[0])!=164577656988ul || !IsDefined(record.GetLevelsItem(0)) || TDBID.ToNumber(TweakDBInterface.GetForeignKeyDefault(levels[0]+t".dataPackage"))!=166423273904ul { return false; }
    return true;
  }
}

// ORIGINAL: r6/scripts/PTFR_PreAlpha/PTFR_Restrictions_R3/ProfileHooks.reds
@addMethod(PlayerDevelopmentSystem)
public final func PTFRR3SellPerk(owner: ref<GameObject>, perk: gamedataNewPerkType) -> Bool {
  if !ProfilePolicy.OwnPerk(owner, perk) || !BodyPolicy.Safe(owner as PlayerPuppet) ||
    !ProfilePolicy.PerkDenied(owner, perk) || !ProfilePolicy.NativeSalePreservesCyberware(owner as PlayerPuppet, perk) { return false; }
  let data = this.GetDevelopmentData(owner);
  if !IsDefined(data) || data.IsNewPerkBought(perk) <= 0 || !data.CheckIfAllnewPerkParentSold(perk) { return false; }
  let admission = PlayerDevelopmentSystem.CanSellNewPerk(owner as PlayerPuppet, perk);
  if !admission.success { return false; }
  return this.SellNewPerk(owner, perk);
}

@wrapMethod(PlayerDevelopmentData)
private final func HandleRemovingTech_Central_Milestone_3(playerData: ref<EquipmentSystemPlayerData>) -> Void {
  let perk = gamedataNewPerkType.Tech_Central_Milestone_3;
  if ProfilePolicy.OwnPerk(this.m_owner, perk) && playerData == EquipmentSystem.GetData(this.m_owner) &&
    ProfilePolicy.NativeSalePreservesCyberware(this.m_owner as PlayerPuppet, perk) {
    // Keep the inert instances in the two permanent slots. The native sale
    // still removes the perk package and credits the development point.
    return;
  }
  wrappedMethod(playerData);
}

@wrapMethod(PlayerDevelopmentData)
private final const func GetNewPerkGLPackageTDBID(perkType: gamedataNewPerkType, perkLevel: Int32) -> TweakDBID {
  // Stock Built Different has one level pointing at absent record 91068214685.
  // Its purchase-rank gate is its behavior. Avoid the native-script null
  // dereference ONLY in our acknowledged sale, never invent a replacement GLP.
  if ProfilePolicy.OwnPerk(this.m_owner, perkType) && Equals(perkType, gamedataNewPerkType.Tech_Central_Perk_3_3) && perkLevel == 0 {
    let record = RPGManager.GetNewPerkRecord(perkType);
    let levels = TweakDBInterface.GetForeignKeyArray(t"NewPerks.Tech_Central_Perk_3_3.levels");
    if IsDefined(record) && ArraySize(levels) == 1 && TDBID.ToNumber(levels[0]) == 91068214685ul && !IsDefined(record.GetLevelsItem(0)) {
      return TDBID.None();
    }
  }
  return wrappedMethod(perkType, perkLevel);
}

@addMethod(EquipmentSystemPlayerData)
public final func PTFRR3MoveTattooToFirst() -> Bool {
  return this.PTFRR3ClearSecondHand(false);
}

@addMethod(EquipmentSystemPlayerData)
public final func PTFRR3ClearSecondHand(allowInventory: Bool) -> Bool {
  let perk = gamedataNewPerkType.Tech_Central_Perk_3_2;
  if !ProfilePolicy.OwnHand(this.m_owner) || this.PTFRR3ClosingSlot(perk, 1, true) != 1 { return false; }
  let area = this.GetEquipAreaIndex(gamedataEquipmentArea.HandsCW);
  let id = this.GetItemInEquipSlot(area, 1);
  if !ProfilePolicy.ApprovedHandTattoo(id) || (!allowInventory && ItemID.IsValid(this.GetItemInEquipSlot(area, 0))) { return false; }
  let detail: String;
  let stored = this.PTFRR3StoreClosingSlot(perk, detail);
  return stored == 1 && (allowInventory || this.GetItemInEquipSlot(area, 0) == id);
}

@addMethod(EquipmentSystemPlayerData)
private final func PTFRR3InventoryIntact(id: ItemID, count: Int32, before: array<InnerItemData>) -> Bool {
  let ts = GameInstance.GetTransactionSystem(this.m_owner.GetGame());
  let readback = ts.GetItemData(this.m_owner, id);
  if !IsDefined(readback) || readback.GetID() != id || ts.GetItemQuantity(this.m_owner, id) != count { return false; }
  let after: array<InnerItemData>;
  readback.GetItemParts(after);
  if ArraySize(before) != ArraySize(after) { return false; }
  let i = 0;
  while i < ArraySize(before) {
    let j = 0;
    while j < ArraySize(after) {
      if InnerItemData.GetItemID(before[i]) == InnerItemData.GetItemID(after[j]) &&
        InnerItemData.GetSlotID(before[i]) == InnerItemData.GetSlotID(after[j]) { break; }
      j += 1;
    }
    if j == ArraySize(after) { return false; }
    ArrayErase(after, j);
    i += 1;
  }
  return true;
}

// Inspect the prerequisite actually bound to the occupied slot on this player.
// A permanent slot, an inverted condition or an independently unlocked extra slot stays fitted.
@addMethod(EquipmentSystemPlayerData)
private final const func PTFRR3RequiresRank(slot: SEquipSlot, perk: gamedataNewPerkType, rank: Int32) -> Bool {
  let gate = slot.unlockPrereq as PlayerIsNewPerkBoughtPrereq;
  return rank > 0 && IsDefined(gate) && !gate.m_invert && Equals(gate.m_perkType, perk) && gate.m_level == rank;
}

@addMethod(EquipmentSystemPlayerData)
public final const func PTFRR3SlotDependsOn(perk: gamedataNewPerkType, rank: Int32, slot: Int32) -> Bool {
  let area = this.GetEquipAreaIndex(ProfilePolicy.PerkSlotArea(perk));
  return area >= 0 && slot >= 0 && slot < ArraySize(this.m_equipment.equipAreas[area].equipSlots) &&
    this.PTFRR3RequiresRank(this.m_equipment.equipAreas[area].equipSlots[slot], perk, rank);
}

@addMethod(EquipmentSystemPlayerData)
public final const func PTFRR3ReservedHand(id: ItemID) -> Bool {
  if !ItemID.IsValid(id) || NotEquals(EquipmentSystem.GetEquipAreaType(id), gamedataEquipmentArea.HandsCW) { return false; }
  let perk = gamedataNewPerkType.Tech_Central_Perk_3_2;
  if !ProfilePolicy.ManagesHandRefund(this.m_owner) { return false; }
  let data = PlayerDevelopmentSystem.GetData(this.m_owner as PlayerPuppet);
  let slot = this.GetSlotIndex(id);
  return IsDefined(data) && this.PTFRR3SlotDependsOn(perk, data.IsNewPerkBought(perk), slot) &&
    this.GetItemInEquipSlot(gamedataEquipmentArea.HandsCW, slot) == id;
}

@addMethod(EquipmentSystemPlayerData)
public final const func PTFRR3ClosingSlot(perk: gamedataNewPerkType, rank: Int32, opt movableOnly: Bool) -> Int32 {
  let area = this.GetEquipAreaIndex(ProfilePolicy.PerkSlotArea(perk));
  if rank <= 0 || area < 0 { return -1; }
  let slots = this.m_equipment.equipAreas[area].equipSlots;
  let i = 0;
  let first = -1;
  while i < ArraySize(slots) {
    if ItemID.IsValid(slots[i].itemID) && this.PTFRR3RequiresRank(slots[i], perk, rank) {
      if !movableOnly { return i; }
      let ts = GameInstance.GetTransactionSystem(this.m_owner.GetGame());
      let item = ts.GetItemData(this.m_owner, slots[i].itemID);
      if !IsDefined(item) || item.GetID() != slots[i].itemID || item.HasTag(n"UnequipBlocked") ||
        this.GetSlotIndex(slots[i].itemID) != i || NotEquals(EquipmentSystem.GetEquipAreaType(slots[i].itemID), ProfilePolicy.PerkSlotArea(perk)) ||
        ts.GetItemQuantity(this.m_owner, slots[i].itemID) <= 0 { return -1; }
      if first < 0 { first = i; }
    }
    i += 1;
  }
  return first;
}

// 1 = verified move, 0 = untouched or native refusal, -1 = failed conservation.
@addMethod(EquipmentSystemPlayerData)
public final func PTFRR3StoreClosingSlot(perk: gamedataNewPerkType, out detail: String) -> Int32 {
  let player = this.m_owner as PlayerPuppet;
  if !ProfilePolicy.OwnSlotRemoval(player, perk) || !BodyPolicy.Safe(player) || this.IsEquipPending() { return 0; }
  let areaType = ProfilePolicy.PerkSlotArea(perk);
  let rank = PlayerDevelopmentSystem.GetData(player).IsNewPerkBought(perk);
  let slot = this.PTFRR3ClosingSlot(perk, rank, true);
  if slot < 0 { return 0; }
  let area = this.GetEquipAreaIndex(areaType);
  let id = this.GetItemInEquipSlot(area, slot);
  let ts = GameInstance.GetTransactionSystem(player.GetGame());
  let item = ts.GetItemData(player, id);
  detail = EnumValueToString("gamedataEquipmentArea", Cast<Int64>(EnumInt(areaType))) + " slot " +
    ToString(slot + 1) + " " + CyberwareDiagnosticsCD1.Item(id);
  if !IsDefined(item) || item.GetID() != id || this.GetSlotIndex(id) != slot ||
    NotEquals(EquipmentSystem.GetEquipAreaType(id), areaType) || item.HasTag(n"UnequipBlocked") { return 0; }
  let count = ts.GetItemQuantity(player, id);
  if count < 1 { return 0; }
  // Preserve the existing tattoo relocation when the permanent first slot is free.
  let slots = this.m_equipment.equipAreas[area].equipSlots;
  let moveTattoo = Equals(areaType, gamedataEquipmentArea.HandsCW) && slot == 1 &&
    ProfilePolicy.ApprovedHandTattoo(id) && !ItemID.IsValid(slots[0].itemID) &&
    IsDefined(slots[0].unlockPrereq as AlwaysTruePrereq) && this.IsEquippable(item);
  let parts: array<InnerItemData>;
  item.GetItemParts(parts);
  let previous = this.ptfrr1PreserveParts;
  this.ptfrr1PreserveParts = id;
  this.UnequipItem(area, slot, false);
  if moveTattoo && !ItemID.IsValid(this.GetItemInEquipSlot(area, slot)) && !ItemID.IsValid(this.GetItemInEquipSlot(area, 0)) {
    this.EquipItem(id, 0, false, false);
  }
  this.ptfrr1PreserveParts = previous;
  if !this.PTFRR3InventoryIntact(id, count, parts) || ArraySize(this.m_equipment.equipAreas[area].equipSlots) != ArraySize(slots) { return -1; }
  let i = 0;
  while i < ArraySize(slots) {
    let now = this.GetItemInEquipSlot(area, i);
    if i != slot && now != slots[i].itemID && !(moveTattoo && i == 0 && now == id) { return -1; }
    i += 1;
  }
  let remaining = this.GetItemInEquipSlot(area, slot);
  if remaining == id { return this.GetSlotIndex(id) == slot ? 0 : -1; }
  let fitted = this.GetSlotIndex(id);
  return !ItemID.IsValid(remaining) && (fitted < 0 || (moveTattoo && fitted == 0)) ? 1 : -1;
}

@wrapMethod(ShootEvents)
protected final func OnEnter(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  // Before native attack selection and the Shoot animation/event dispatch.
  ProfilePhysical.EnforceWeapon(this.GetWeaponObject(scriptInterface), scriptInterface.executionOwner);
  wrappedMethod(stateContext, scriptInterface);
}

@wrapMethod(DriverCombatFirearmsEvents)
private final func EnableSmartGunHandler(enable: Bool) -> Void {
  if CyberwarePolicy.Active(this.m_executionOwner) { wrappedMethod(false); return; }
  wrappedMethod(enable);
}

@wrapMethod(WeaponObject)
protected cb func OnGameAttached() -> Bool {
  wrappedMethod();
  ProfilePhysical.EnforceWeapon(this, this.GetOwner());
}

@addField(WeaponObject)
private let ptfrr3Straight: Bool;

@addMethod(WeaponObject)
public final func PTFRR3Straight(enabled: Bool) -> Void {
  if enabled { this.ptfrr3Straight = true; this.ShootStraight(true); }
  else { if this.ptfrr3Straight { this.ShootStraight(false); this.ptfrr3Straight = false; } }
}

@wrapMethod(WeaponObject)
protected cb func OnDetach() -> Bool {
  this.PTFRR3Straight(false);
  wrappedMethod();
}

// ORIGINAL: r6/scripts/PTFR_PreAlpha/PTFR_Restrictions_R3/ProfilePhysical.reds
// All modifiers are unsaved and removed only by retained reference. Never
// ForceModifier/UnforceStat, broad modifier removal, or global TweakDB edits.
public class ProfilePhysical extends IScriptable {
  private let player: wref<PlayerPuppet>;
  private let smart: ref<gameStatModifierData>;
  private let health: ref<RecoveryVital>;
  private let stamina: ref<RecoveryVital>;
  private let weapon: wref<WeaponObject>;
  private let weaponMods: array<ref<gameStatModifierData>>;
  private let configurationFault: Bool;
  private let detail: String;

  public static func EnforceWeapon(weapon: ref<WeaponObject>, owner: ref<GameObject>) -> Void {
    if !IsDefined(weapon) || !IsDefined(owner) || !CyberwarePolicy.Active(owner) || weapon.GetOwner() != owner { return; }
    let record = weapon.GetWeaponRecord();
    if !IsDefined(record) || !IsDefined(record.Evolution()) || NotEquals(record.Evolution().Type(), gamedataWeaponEvolution.Smart) { return; }
    weapon.PTFRR3Straight(true);
    let event = new EnableSmartGunHandlerEvent(); event.owner = owner; event.enable = false;
    weapon.QueueEvent(event);
  }
  private func ClearWeapon() -> Void {
    if IsDefined(this.weapon) {
      let stats = GameInstance.GetStatsSystem(this.weapon.GetGame());
      let id = Cast<StatsObjectID>(this.weapon.GetEntityID()); let i = 0;
      while i < ArraySize(this.weaponMods) { stats.RemoveModifier(id, this.weaponMods[i]); i += 1; }
      // Undo only the flag this module asserted, never alter another weapon.
      this.weapon.PTFRR3Straight(false);
    }
    ArrayClear(this.weaponMods); this.weapon = null;
  }
  private func DropVitals() -> Void {
    if IsDefined(this.health) { this.health.Disable(this.player); }
    if IsDefined(this.stamina) { this.stamina.Disable(this.player); }
  }
  public func Release() -> Void {
    this.ClearWeapon();
    if IsDefined(this.health) { this.health.Release(this.player); }
    if IsDefined(this.stamina) { this.stamina.Release(this.player); }
    if IsDefined(this.player) && IsDefined(this.smart) {
      GameInstance.GetStatsSystem(this.player.GetGame()).RemoveModifier(Cast<StatsObjectID>(this.player.GetEntityID()), this.smart);
    }
    this.health = null; this.stamina = null; this.smart = null; this.player = null;
    this.configurationFault = false;
  }
  public func Update(player: ref<PlayerPuppet>, useVitals: Bool, days: Int32) -> Void {
    if this.player != player { this.Release(); this.player = player; }
    if !CyberwarePolicy.Active(player) {
      this.ClearWeapon(); this.DropVitals();
      if IsDefined(this.smart) { GameInstance.GetStatsSystem(player.GetGame()).RemoveModifier(Cast<StatsObjectID>(player.GetEntityID()), this.smart); this.smart = null; }
      this.detail = "Inactive; owned modifiers removed"; return;
    }
    let stats = GameInstance.GetStatsSystem(player.GetGame()); let id = Cast<StatsObjectID>(player.GetEntityID());
    if !IsDefined(this.smart) {
      this.smart = RPGManager.CreateStatModifier(gamedataStatType.HasSmartLink, gameStatModifierType.Multiplier, 0.00);
      if !stats.AddModifier(id, this.smart) { this.smart = null; this.detail = "Smart Link modifier admission failed"; }
    }
    let currentWeapon = GameInstance.GetTransactionSystem(player.GetGame()).GetItemInSlot(player, t"AttachmentSlots.WeaponRight") as WeaponObject;
    if currentWeapon != this.weapon { this.ClearWeapon(); }
    if IsDefined(currentWeapon) && Equals(RPGManager.GetWeaponEvolution(currentWeapon.GetItemID()), gamedataWeaponEvolution.Smart) {
      if !IsDefined(this.weapon) {
        this.weapon = currentWeapon;
        this.AddWeaponZero(gamedataStatType.SmartGunAdsMaxLockedTargets);
        this.AddWeaponZero(gamedataStatType.SmartGunHipMaxLockedTargets);
        this.AddWeaponZero(gamedataStatType.SmartGunTrackMultipleEntitiesInADS);
      }
      ProfilePhysical.EnforceWeapon(this.weapon, player);
    }
    if !useVitals {
      this.DropVitals();
      this.detail = "Recovery vitals off";
      return;
    }
    if !RecoverySettings.VitalsValid() {
      this.configurationFault = true;
      this.detail = "Invalid recovery vitals settings";
      return;
    }
    if days < 0 { this.detail = "Waiting for the retained Tower handoff clock"; return; }
    if !IsDefined(this.health) {
      this.health = RecoveryVital.Create(gamedataStatType.Health, gamedataStatPoolType.Health);
      this.stamina = RecoveryVital.Create(gamedataStatType.Stamina, gamedataStatPoolType.Stamina);
    }
    if !this.health.PoolReady(player) || !this.stamina.PoolReady(player) {
      this.detail = "Waiting for Health and Stamina pools";
      return;
    }
    this.health.Update(player, RecoverySettings.Health(days));
    this.stamina.Update(player, RecoverySettings.Stamina(days));
    this.detail = "Day " + ToString(days) + " | " + this.health.Status() + " | " + this.stamina.Status();
  }
  private func AddWeaponZero(type: gamedataStatType) -> Void {
    let modifier = RPGManager.CreateStatModifier(type, gameStatModifierType.Multiplier, 0.00);
    if GameInstance.GetStatsSystem(this.weapon.GetGame()).AddModifier(Cast<StatsObjectID>(this.weapon.GetEntityID()), modifier) { ArrayPush(this.weaponMods, modifier); }
  }
  public func VitalsReady() -> Bool {
    return !this.configurationFault && IsDefined(this.health) && this.health.Ready() &&
      IsDefined(this.stamina) && this.stamina.Ready();
  }
  public func Faulted() -> Bool {
    return this.configurationFault || (IsDefined(this.health) && this.health.Faulted()) ||
      (IsDefined(this.stamina) && this.stamina.Faulted());
  }
  public func Status() -> String { return this.detail; }
}

// ORIGINAL: r6/scripts/PTFR_PreAlpha/PTFR_Restrictions_R3/ProfilePolicy.reds
// New journal. Never rewrites R2's schema, counters or completed snapshot.
public class ProfilePolicy extends ScriptableSystem {
  private persistent let enabled: Bool;
  private persistent let profileID: CName;
  private persistent let revision: Int32;
  private persistent let fingerprint: CName;
  private persistent let blocked: array<gamedataNewPerkType>;
  private persistent let healthTarget: Float; // Legacy profile identity check
  private persistent let vitalsRequested: Bool;
  private persistent let stage: Int32; // 0 unused, 1 wait R2, 2 refund, 3 settle, 4 complete, 5 fault
  private persistent let expected: BodySnapshot;
  private persistent let inflight: Bool;
  private persistent let refunded: Int32;
  private persistent let starting: Int32;
  private persistent let handAttempted: Bool;
  private persistent let recoveryClockStarted: Bool;
  private persistent let recoveryStartSeconds: Int32;
  private persistent let recoveryDays: Int32;
  private persistent let recoveryDailyClockInitialized: Bool;
  private persistent let recoveryLastCheckpointDay: Int32;
  // When equipment holds a refund, expected.perkRanks records the outstanding ranks.
  private persistent let equipmentRefundsPending: Bool;
  private let recoveryWarmup: Int32;
  private let running: Bool;
  private let epoch: Int32;
  private let actor: wref<PlayerPuppet>;
  private let queued: Bool;
  private let mutation: Bool;
  private let selected: gamedataNewPerkType;
  private let settled: Int32;
  private let warmup: Int32;
  private let cadence: Int32;
  private let detail: String;
  private let audit: String;
  private let physical: ref<ProfilePhysical>;
  private let initializationStatus: String;
  private let initializationHeld: Bool;

  public static func Get(game: GameInstance) -> ref<ProfilePolicy> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"PTFR.RestrictionsR3.ProfilePolicy") as ProfilePolicy;
  }
  public static func Active(owner: ref<GameObject>) -> Bool {
    if !IsDefined(owner) || !CyberwarePolicy.Active(owner) { return false; }
    let policy = ProfilePolicy.Get(owner.GetGame());
    return IsDefined(policy) && policy.enabled;
  }
  public static func Busy(owner: ref<GameObject>) -> Bool {
    if !ProfilePolicy.Active(owner) { return false; }
    let policy = ProfilePolicy.Get(owner.GetGame());
    return policy.stage == 2 || policy.stage == 3 || (policy.stage == 4 && policy.equipmentRefundsPending && policy.inflight);
  }
  public static func PerkDenied(owner: ref<GameObject>, perk: gamedataNewPerkType) -> Bool {
    if !ProfilePolicy.Active(owner) { return false; }
    if EnumInt(perk) < 0 || EnumInt(perk) >= EnumInt(gamedataNewPerkType.Count) || Equals(perk, gamedataNewPerkType.Cool_Right_Perk_3_3) { return true; }
    return ArrayContains(ProfilePolicy.Get(owner.GetGame()).blocked, perk);
  }
  public static func OwnPerk(owner: ref<GameObject>, perk: gamedataNewPerkType) -> Bool {
    if !ProfilePolicy.Busy(owner) { return false; }
    let policy = ProfilePolicy.Get(owner.GetGame());
    return (policy.stage == 2 || (policy.stage == 4 && policy.equipmentRefundsPending)) &&
      policy.inflight && policy.mutation && policy.actor == owner && Equals(policy.selected, perk);
  }
  public static func PendingPerk(owner: ref<GameObject>, perk: gamedataNewPerkType) -> Bool {
    if !ProfilePolicy.Active(owner) { return false; }
    let policy = ProfilePolicy.Get(owner.GetGame());
    let index = EnumInt(perk);
    return policy.stage == 4 && policy.equipmentRefundsPending && ArrayContains(policy.blocked, perk) &&
      index >= 0 && index < ArraySize(policy.expected.perkRanks) && policy.expected.perkRanks[index] > 0;
  }
  public static func ApprovedHandTattoo(id: ItemID) -> Bool {
    if !ItemID.IsValid(id) { return false; }
    return CyberwareTreatmentSettings.Tattoo(ItemID.GetTDBID(id));
  }
  public static func OwnHand(owner: ref<GameObject>) -> Bool {
    return ProfilePolicy.OwnSlotRemoval(owner, gamedataNewPerkType.Tech_Central_Perk_3_2);
  }
  public static func ManagesHandRefund(owner: ref<GameObject>) -> Bool {
    if !IsDefined(owner) || !CyberwarePolicy.Active(owner) { return false; }
    let policy = ProfilePolicy.Get(owner.GetGame());
    if !IsDefined(policy) { return false; }
    if policy.enabled {
      return ArrayContains(policy.blocked, gamedataNewPerkType.Tech_Central_Perk_3_2);
    }
    // The covered arrival schedules FullNerf after R1 can already see equipped items.
    let q = GameInstance.GetQuestsSystem(owner.GetGame());
    return IsDefined(q) && q.GetFact(n"PTFRPA2_Started") == 1 && q.GetFact(n"PTFRPA2_Prepared") == 0 &&
      q.GetFact(n"PTFRPA2_Fault") == 0;
  }
  public static func OwnSlotRemoval(owner: ref<GameObject>, perk: gamedataNewPerkType) -> Bool {
    if !ProfilePolicy.Busy(owner) { return false; }
    let policy = ProfilePolicy.Get(owner.GetGame());
    return policy.actor == owner && policy.inflight && !policy.mutation && Equals(policy.selected, perk) &&
      (policy.stage == 2 || (policy.stage == 4 && policy.equipmentRefundsPending));
  }
  public static func PerkSlotArea(perk: gamedataNewPerkType) -> gamedataEquipmentArea {
    if Equals(perk, gamedataNewPerkType.Tech_Central_Milestone_3) { return gamedataEquipmentArea.MusculoskeletalSystemCW; }
    if Equals(perk, gamedataNewPerkType.Tech_Central_Perk_3_2) { return gamedataEquipmentArea.HandsCW; }
    return gamedataEquipmentArea.Invalid;
  }
  private func OnAttach() -> Void {
    this.running = true;
    this.ResetRuntime();
  }
  private func OnDetach() -> Void {
    this.running = false; this.epoch += 1; this.queued = false; this.mutation = false;
    if IsDefined(this.physical) { this.physical.Release(); }
    this.physical = null; this.actor = null;
  }
  public func Restored() -> Void { this.QueueRequest(new ProfileRestored()); }
  private func OnProfileRestored(request: ref<ProfileRestored>) -> Void {
    if this.running { this.ResetRuntime(); }
  }
  private func ResetRuntime() -> Void {
    this.epoch += 1; this.queued = false; this.mutation = false;
    this.recoveryWarmup = 4;
    if IsDefined(this.physical) { this.physical.Release(); }
    this.physical = new ProfilePhysical();
    this.actor = null; this.warmup = 4; this.settled = 0;
    this.initializationStatus = ""; this.initializationHeld = false;
    this.UpgradeImplantProfile();
    if this.enabled && !this.MatchesDefinition() { this.Fail("Profile revision/hash changed. Saved gates retained; no automatic migration."); }
    if this.inflight { this.Fail("Interrupted R3 journal. No replay/compensation; use the pre-test save."); }
    if this.running { this.Schedule(); }
  }
  private func Schedule() -> Void {
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(ProfileTick.Create(this, this.epoch), 0.25, false);
  }
  private func UpgradeImplantProfile() -> Void {
    // Reviewed one-way relaxation from either exact strict revision.
    // Keep snapshots, stages, historical refund counters and vitals opt-in.
    // In-flight/faulted/unknown saves must never be repaired by a profile switch.
    if !this.enabled || this.inflight || this.stage < 1 || this.stage > 4 { return; }
    if NotEquals(this.profileID, n"tower_strict") { return; }
    let versionOne = this.revision == 1 && this.healthTarget == 100.00 &&
      Equals(this.fingerprint, n"995DFBEA743A4FD89745DA7A5F880B033057D6AF470C57546C305E8DD17E31A1");
    let versionTwo = this.revision == 2 && this.healthTarget == 150.00 &&
      Equals(this.fingerprint, n"117BF6C7A6E0FE29A4E64C7A0583DB9E3A9914D5FE8C42F82637D5D6DB8DE1E1");
    if !versionOne && !versionTwo { return; }
    if NotEquals(ProfileDefinition.ID(), "tower_implant_focused") || ProfileDefinition.Revision() != 1 || ProfileDefinition.Health() != 150.00 ||
      NotEquals(ProfileDefinition.Fingerprint(), "EA4423FBE8A6DF1A3977417061BB8E582522C4EA9DFACCA5BC92F3906EDFD7D0") { return; }
    let previous = ProfileDefinition.PreviousStrictBlocked(); let i = 0;
    if ArraySize(previous) != ArraySize(this.blocked) { return; }
    while i < ArraySize(previous) { if NotEquals(previous[i], this.blocked[i]) { return; } i += 1; }
    let selection = ProfileDefinition.OtherBlocked(); i = 0;
    if ArraySize(selection) >= ArraySize(previous) { return; }
    while i < ArraySize(selection) { if !ArrayContains(previous, selection[i]) { return; } i += 1; }
    this.profileID = StringToName(ProfileDefinition.ID());
    this.blocked = selection;
    this.healthTarget = ProfileDefinition.Health();
    this.revision = ProfileDefinition.Revision();
    this.fingerprint = StringToName(ProfileDefinition.Fingerprint());
    this.Note("Implant-focused profile selected. Relaxed skills can be purchased normally; no ranks restored or points granted. Historical refund counters, journal and vitals activation unchanged.");
  }
  private func MatchesDefinition() -> Bool {
    let expected = ProfileDefinition.OtherBlocked(); let i = 0;
    if ArraySize(expected) != ArraySize(this.blocked) { return false; }
    while i < ArraySize(expected) { if NotEquals(expected[i], this.blocked[i]) { return false; } i += 1; }
    return Equals(this.profileID, StringToName(ProfileDefinition.ID())) && this.revision == ProfileDefinition.Revision() &&
      Equals(this.fingerprint, StringToName(ProfileDefinition.Fingerprint())) && this.healthTarget == ProfileDefinition.Health();
  }
  public func Poll(epoch: Int32) -> Void {
    let request = new ProfilePulse();
    request.epoch = epoch;
    this.QueueRequest(request);
  }
  private func OnProfilePulse(request: ref<ProfilePulse>) -> Void {
    if !this.running || request.epoch != this.epoch { return; }
    this.Schedule();
    let player = GameInstance.GetPlayerSystem(this.GetGameInstance()).GetLocalPlayerMainGameObject() as PlayerPuppet;
    if this.actor != player {
      if IsDefined(this.physical) { this.physical.Release(); }
      this.physical = new ProfilePhysical(); this.actor = player; this.warmup = 4; this.recoveryWarmup = 4;
    }
    if !IsDefined(player) { return; }
    let recoveryEligible = this.AdvanceRecovery(player);
    // Smart targeting is a Cyberware Only rule, independent of the vitals opt-in.
    this.physical.Update(player, this.enabled && this.vitalsRequested && this.stage >= 3 && this.stage <= 4 &&
      this.MatchesDefinition() && ProfilePolicy.Active(player), recoveryEligible ? this.recoveryDays : -1);
    if !this.enabled || this.stage == 5 || this.queued || !ProfilePolicy.Active(player) { return; }
    if this.warmup > 0 { this.warmup -= 1; return; }
    this.cadence += 1;
    let interval = this.stage == 4 && this.equipmentRefundsPending ? 16 : 4;
    if this.stage != 2 && this.cadence < interval { return; } this.cadence = 0;
    if !BodyPolicy.Safe(player) { this.settled = 0; this.detail = "Waiting: safe gameplay, menus closed, holstered, no Overshield."; return; }
    let step = new ProfileStep(); step.epoch = this.epoch; step.player = player;
    this.queued = true; this.QueueRequest(step);
  }
  private func AdvanceRecovery(player: ref<PlayerPuppet>) -> Bool {
    if !RecoveryVital.ActorReady(player) || !CyberwarePolicy.Completed(player.GetGame()) { return false; }
    let game = player.GetGame();
    let quests = GameInstance.GetQuestsSystem(game);
    if quests.GetFact(n"PTFRPA2_ControlReady") != 1 || quests.GetFact(n"PTFRPA2_Fault") != 0 { return false; }
    if this.recoveryWarmup > 0 {
      this.recoveryWarmup -= 1;
      return this.recoveryClockStarted;
    }
    let time = GameInstance.GetTimeSystem(game);
    if !IsDefined(time) { return this.recoveryClockStarted; }
    let seconds = GameTime.GetSeconds(time.GetGameTime());
    if seconds < 0 { return this.recoveryClockStarted; }
    let days = this.SyncRecoveryDay(quests, seconds);
    // The private native phase owns the appearance change and its acknowledgement.
    if RecoverySettings.BruiseDays() >= 0 && days >= RecoverySettings.BruiseDays() &&
      quests.GetFact(n"PTFRRecovery_BruiseApplied") == 0 && quests.GetFact(n"PTFRRecovery_BruiseReady") == 0 &&
      CyberwarePolicy.Safe(player) {
      quests.SetFact(n"PTFRRecovery_BruiseReady", 1);
    }
    return true;
  }
  private func SyncRecoveryDay(quests: ref<QuestsSystem>, seconds: Int32) -> Int32 {
    let fact = n"PTFRRecovery_Day";
    let factValue = quests.GetFact(fact);
    let maximum = RecoverySettings.DurationDays();
    let days = Clamp(Max(this.recoveryDays, factValue), 0, maximum);
    let checkpoint = RecoverySettings.CheckpointDay(seconds);
    let initializing = !this.recoveryDailyClockInitialized;
    if initializing {
      // Import elapsed recovery once for saves from before the daily counter.
      if this.recoveryClockStarted {
        days = Clamp(RecoverySettings.ElapsedDays(this.recoveryStartSeconds, seconds, days), 0, maximum);
      } else {
        this.recoveryStartSeconds = seconds;
        this.recoveryClockStarted = true;
      }
      this.recoveryLastCheckpointDay = checkpoint;
      this.recoveryDailyClockInitialized = true;
    } else if checkpoint > this.recoveryLastCheckpointDay {
      days += Min(maximum - days, checkpoint - this.recoveryLastCheckpointDay);
      this.recoveryLastCheckpointDay = checkpoint;
    }

    let previousDays = this.recoveryDays;
    // Keep the credited day and checkpoint together so a fact write can be retried.
    this.recoveryDays = days;
    if initializing || factValue != days { quests.SetFact(fact, days); }
    if initializing || previousDays != days {
      ModLog(n"PTFR_Restrictions_R3", "PTFRRecovery_Day=" + ToString(days) + " checkpoint day=" + ToString(this.recoveryLastCheckpointDay));
    }
    return days;
  }
  public func RecoveryStatus() -> String {
    if !this.recoveryClockStarted { return "Recovery clock waiting for Tower handoff"; }
    let q = GameInstance.GetQuestsSystem(this.GetGameInstance());
    return "Recovery day " + ToString(this.recoveryDays) + " / " + ToString(RecoverySettings.DurationDays()) +
      " | bruise ready/applied=" + ToString(q.GetFact(n"PTFRRecovery_BruiseReady")) + "/" + ToString(q.GetFact(n"PTFRRecovery_BruiseApplied"));
  }
  private func OnProfileStep(step: ref<ProfileStep>) -> Void {
    if step.epoch != this.epoch { return; } this.queued = false;
    let player = step.player;
    if !this.running || this.stage == 5 || this.actor != player || !ProfilePolicy.Active(player) || !BodyPolicy.Safe(player) { return; }
    if !this.MatchesDefinition() { this.Fail("Profile changed; journal not replayed."); return; }
    let legacy = BodyPolicy.Get(player.GetGame());
    if legacy.PTFRR3Faulted() { this.Fail("Existing Body/Relic journal faulted. It was not reset."); return; }
    if !legacy.PTFRR3Complete() { this.detail = "Waiting for existing Body/Relic migration: " + legacy.GetStatus(); return; }
    let chrome = CyberwarePolicy.Get(player.GetGame());
    if !chrome.PTFRR2Healthy() { this.Fail("Cyberware reconciliation fault."); return; }
    if !chrome.PTFRR2Ready(player) { this.detail = "Waiting for cyberware reconciliation."; return; }
    let data = PlayerDevelopmentSystem.GetData(player);
    if !IsDefined(data) { this.Fail("No development data."); return; }
    let current = data.PTFRR2Snapshot();
    if !current.valid || current.body != 3 || BodyPolicy.Total(current) != 0 || RelicCatalogue.Total(current) != 0 {
      this.Fail("Body/Relic completion invariant changed. No repeat refunds."); return;
    }
    if this.stage == 4 {
      if !this.EquipmentLedgerValid(current) { this.Fail("Unexpected restricted ranks after setup. Automatic refund refused."); return; }
      if this.equipmentRefundsPending {
        // Rebase unrestricted XP, points and purchases. Only outstanding restricted ranks may decrease.
        this.expected = current;
        if this.Total(current) == 0 {
          this.equipmentRefundsPending = false; this.Note("All equipment-dependent refunds settled."); return;
        }
        this.RefundOne(player, data);
      }
      return;
    }
    if !ProfileCatalogue.Valid() { this.Fail("Stock perk catalogue changed; refund refused before mutation."); return; }
    if this.stage == 1 {
      if this.Total(current) > 2147483647 - current.primaryUnspent { this.Fail("Perk refund would overflow."); return; }
      this.expected = current; this.starting = this.Total(current); this.stage = 2;
      this.Note("Other-tree journal started with " + ToString(this.starting) + " purchased ranks. Completed Body/Relic refunds not replayed."); return;
    }
    if !BodyPolicy.Same(this.expected, current, -1, false) { this.Fail("Unexpected progression drift. No compensation/replay."); return; }
    if this.stage == 3 {
      if this.vitalsRequested && this.physical.Faulted() { this.detail = "Recovery vitals stopped. " + this.physical.Status(); return; }
      if this.vitalsRequested && !this.physical.VitalsReady() { this.detail = "Waiting for vitals readback: " + this.physical.Status(); return; }
      this.settled += 1; if this.settled < 4 { return; }
      this.stage = 4; this.Note("Setup settled. Other-tree ranks refunded=" + ToString(this.refunded) +
        " equipment-dependent ranks pending=" + ToString(this.Total(this.expected)) + ". " + this.Measure()); return;
    }
    if this.stage != 2 || this.inflight { this.Fail("Unexpected R3 transaction state."); return; }
    if this.Total(current) == 0 { this.stage = 3; this.settled = 0; return; }
    this.RefundOne(player, data);
  }
  private func RefundOne(player: ref<PlayerPuppet>, data: ref<PlayerDevelopmentData>) -> Void {
    let held: array<gamedataNewPerkType>;
    let equipment = EquipmentSystem.GetData(player);
    if !IsDefined(equipment) || equipment.IsEquipPending() { this.detail = "Waiting: native equipment operation"; return; }
    let closing = gamedataNewPerkType.Count;
    let reason = "";
    let i = 0;
    while i < ArraySize(this.blocked) {
      let perk = this.blocked[i]; let index = EnumInt(perk);
      if this.expected.perkRanks[index] > 0 && data.CheckIfAllnewPerkParentSold(perk) {
        let admission = PlayerDevelopmentSystem.CanSellNewPerk(player, perk);
        let preservesGear = ProfilePolicy.NativeSalePreservesCyberware(player, perk);
        if !admission.success || !preservesGear {
          let capacityPerk = Equals(perk, gamedataNewPerkType.Tech_Master_Perk_3) ||
            Equals(perk, gamedataNewPerkType.Tech_Central_Perk_2_2) || Equals(perk, gamedataNewPerkType.Tech_Central_Milestone_2);
          let capacity = !admission.success && capacityPerk && Equals(admission.message, "UI-Notifications-RespecCyberwareCapacityBlocked");
          let isSlotPerk = NotEquals(ProfilePolicy.PerkSlotArea(perk), gamedataEquipmentArea.Invalid);
          let isAdapterPerk = Equals(perk, gamedataNewPerkType.Tech_Central_Perk_3_3);
          let slotRefusal = isSlotPerk && Equals(admission.message, "UI-Notifications-RespecCyberwareSlotBlocked");
          let adapterRefusal = isAdapterPerk && Equals(admission.message, "UI-Notifications-RespecCyberwareMasterBlocked");
          if (!admission.success && !capacity && !slotRefusal && !adapterRefusal) || (!preservesGear && !isSlotPerk && !isAdapterPerk) {
            this.Fail("Unrecognized native refund refusal for " + ToString(perk) + " " + admission.message); return;
          }
          ArrayPush(held, perk);
          if StrLen(reason) == 0 { reason = ToString(perk) + (capacity ? " (capacity)" : " (fitted equipment)"); }
          // Native slot refusals name a fixed index. Clearing a different slot cannot release it.
          let stockSlot = Equals(perk, gamedataNewPerkType.Tech_Central_Perk_3_2) ? 1 : 2;
          if Equals(closing, gamedataNewPerkType.Count) && isSlotPerk &&
            (admission.success || (slotRefusal && equipment.PTFRR3SlotDependsOn(perk, this.expected.perkRanks[index], stockSlot))) &&
            equipment.PTFRR3ClosingSlot(perk, this.expected.perkRanks[index], true) >= 0 &&
            ProfilePolicy.EquipmentAllowsSale(player, perk, true) {
            closing = perk;
          }
        } else {
          if this.stage == 4 && !ProfileCatalogue.Valid() { this.Fail("Catalogue changed before deferred perk sale."); return; }
          if this.expected.primaryUnspent == 2147483647 { this.Fail("Perk refund would overflow."); return; }
          this.selected = perk; this.inflight = true; this.mutation = true;
          let sold = PlayerDevelopmentSystem.GetInstance(player).PTFRR3SellPerk(player, perk);
          this.mutation = false;
          let after = data.PTFRR2Snapshot();
          if !sold || !BodyPolicy.Same(this.expected, after, index, false) { this.Fail("Rank/point acknowledgement failed; no retry."); return; }
          this.expected = after; this.refunded += 1; this.inflight = false;
          if this.stage == 4 && this.Total(after) == 0 { this.equipmentRefundsPending = false; }
          let notice = new SellNewPerk(); notice.Set(player, perk);
          UIInventoryScriptableSystem.GetInstance(player.GetGame()).QueueRequest(notice);
          data.PTFRR2PublishUI();
          this.Note("Refunded one " + EnumValueToString("gamedataNewPerkType", Cast<Int64>(index)) + " rank (" + ToString(this.refunded) + "/" + ToString(this.starting) + ")."); return;
        }
      }
      i += 1;
    }
    if NotEquals(closing, gamedataNewPerkType.Count) {
      // A normal sale was attempted for every eligible leaf first. Move one item, then
      // reread equipment, progression and native admission on a separate step.
      if this.stage == 4 && !ProfileCatalogue.Valid() { this.Fail("Catalogue changed before deferred slot clearance."); return; }
      this.selected = closing; this.inflight = true;
      let moveDetail: String;
      let moved = equipment.PTFRR3StoreClosingSlot(closing, moveDetail);
      if moved < 0 { this.Fail("Perk slot inventory readback failed. " + moveDetail); return; }
      this.inflight = false;
      if moved == 1 {
        this.Note("Cleared closing slot for " + ToString(closing) + " with item and parts verified. " + moveDetail); return;
      }
      reason = ToString(closing) + " (closing slot still occupied) " + moveDetail;
    }
    if ArraySize(held) > 0 && (this.stage == 4 || this.OnlyEquipmentDependencies(held)) {
      if this.stage == 2 {
        this.equipmentRefundsPending = true; this.stage = 3; this.settled = 0;
        this.Note("Refund deferred for fitted equipment. " + reason + " | outstanding ranks=" + ToString(this.Total(this.expected)));
      } else {
        this.detail = "Refund deferred for fitted equipment. " + reason;
      }
      return;
    }
    this.Fail("No dependency-safe leaf. Force-selling refused.");
  }
  public static func NativeSalePreservesCyberware(player: ref<PlayerPuppet>, perk: gamedataNewPerkType) -> Bool {
    return ProfilePolicy.EquipmentAllowsSale(player, perk, false);
  }
  private static func EquipmentAllowsSale(player: ref<PlayerPuppet>, perk: gamedataNewPerkType, afterClearance: Bool) -> Bool {
    let e = EquipmentSystem.GetData(player);
    if !IsDefined(e) || e.IsEquipPending() { return false; }
    let rank = PlayerDevelopmentSystem.GetData(player).IsNewPerkBought(perk);
    // The native Skeleton callback runs after the rank decrement. Its proof must
    // still refer to the rank sold, including when another slot requires the next rank.
    if ProfilePolicy.OwnPerk(player, perk) { rank = ProfilePolicy.Get(player.GetGame()).expected.perkRanks[EnumInt(perk)]; }
    if !afterClearance && e.PTFRR3ClosingSlot(perk, rank) >= 0 { return false; }
    if Equals(perk, gamedataNewPerkType.Tech_Central_Perk_3_2) {
      if e.GetNumberOfSlots(gamedataEquipmentArea.HandsCW, true) <= 1 ||
        !ItemID.IsValid(e.GetItemInEquipSlot(gamedataEquipmentArea.HandsCW, 1)) { return true; }
      // The native sale explicitly requests an unequip of index 1 even in a modded layout.
      return afterClearance && e.PTFRR3SlotDependsOn(perk, rank, 1);
    }
    if Equals(perk, gamedataNewPerkType.Tech_Central_Milestone_3) {
      // The perk owns the third slot. The first two can retain inert items
      // because the exact R3 sale skips the native variant replacement below.
      let i = 0;
      while i < e.GetNumberOfSlots(gamedataEquipmentArea.MusculoskeletalSystemCW, true) {
        let id = e.GetItemInEquipSlot(gamedataEquipmentArea.MusculoskeletalSystemCW, i);
        if ItemID.IsValid(id) && !CyberwarePolicy.Suppresses(player, id) { return false; }
        i += 1;
      }
    }
    if Equals(perk, gamedataNewPerkType.Tech_Central_Perk_3_3) {
      let i = 0;
      while i < e.GetNumberOfSlots(gamedataEquipmentArea.IntegumentarySystemCW, true) {
        let id = e.GetItemInEquipSlot(gamedataEquipmentArea.IntegumentarySystemCW, i);
        if ItemID.IsValid(id) && RPGManager.IsItemAdaptiveStemCells(ItemID.GetTDBID(id)) { return false; }
        i += 1;
      }
    }
    return true;
  }
  private func OnlyEquipmentDependencies(held: array<gamedataNewPerkType>) -> Bool {
    // Start at purchased leaves with a specific equipment refusal. Include only
    // their purchased, restricted prerequisites from the verified native catalogue.
    let i = 0;
    while i < ArraySize(held) {
      let record = RPGManager.GetNewPerkRecord(held[i]);
      if !IsDefined(record) { return false; }
      let j = 0;
      while j < record.GetRequiresPerksCount() {
        let parent = record.GetRequiresPerksItem(j).Type();
        if ArrayContains(this.blocked, parent) && this.expected.perkRanks[EnumInt(parent)] > 0 && !ArrayContains(held, parent) {
          ArrayPush(held, parent);
        }
        j += 1;
      }
      i += 1;
    }
    i = 0;
    while i < ArraySize(this.blocked) {
      let perk = this.blocked[i];
      if this.expected.perkRanks[EnumInt(perk)] > 0 && !ArrayContains(held, perk) { return false; }
      i += 1;
    }
    return true;
  }
  private func EquipmentLedgerValid(current: BodySnapshot) -> Bool {
    if !this.equipmentRefundsPending { return this.Total(current) == 0; }
    if !this.expected.valid || ArraySize(this.expected.perkRanks) != EnumInt(gamedataNewPerkType.Count) { return false; }
    let i = 0;
    while i < ArraySize(this.blocked) {
      let index = EnumInt(this.blocked[i]);
      if current.perkRanks[index] > this.expected.perkRanks[index] { return false; }
      i += 1;
    }
    return true;
  }
  private func Total(snapshot: BodySnapshot) -> Int32 {
    let n = 0; let i = 0;
    while i < ArraySize(this.blocked) { n += snapshot.perkRanks[EnumInt(this.blocked[i])]; i += 1; } return n;
  }
  public func FullNerf() -> String { return this.Apply(true); }
  public func FullNerfWithoutVitals() -> String { return this.Apply(false); }
  public func BeginCoveredSetup() -> String {
    if !this.initializationHeld { this.initializationStatus = this.FullNerf(); }
    return this.initializationStatus;
  }
  private func HoldInitialization(reason: String) -> String {
    this.initializationStatus = reason; this.initializationHeld = true;
    return reason;
  }
  public func Apply(vitals: Bool) -> String {
    this.initializationStatus = ""; this.initializationHeld = false;
    let game = this.GetGameInstance(); let player = GameInstance.GetPlayerSystem(game).GetLocalPlayerMainGameObject() as PlayerPuppet;
    if !CyberwarePolicy.Completed(game) || !BodyPolicy.Safe(player) { return "Refused: completed Tower and safe normal gameplay required."; }
    if this.stage == 5 || this.inflight { return "Refused: fault/in-flight journal; no replay. " + this.GetStatus(); }
    if this.enabled {
      if !this.MatchesDefinition() { return this.HoldInitialization("Refused: saved profile differs; no automatic migration."); }
      if vitals && !this.vitalsRequested && this.stage == 4 {
        this.vitalsRequested = true; this.Note("Recovery vitals enabled on the completed migration.");
      } else { if vitals && !this.vitalsRequested { return "Wait until the no-vitals migration completes before enabling recovery vitals."; } }
      return "Not replayed. " + this.GetStatus();
    }
    if !ProfileCatalogue.Valid() { return this.HoldInitialization("Refused: unsupported perk catalogue."); }
    let data = PlayerDevelopmentSystem.GetData(player);
    if !IsDefined(data) { return "Refused: progression data unavailable."; }
    let snapshot = data.PTFRR2Snapshot();
    if !snapshot.valid { return "Refused: invalid progression snapshot."; }
    if snapshot.perkRanks[EnumInt(gamedataNewPerkType.Cool_Right_Perk_3_3)] != 0 {
      return this.HoldInitialization("Refused: obsolete perk ownership.");
    }
    let legacy = BodyPolicy.Get(game);
    if !IsDefined(legacy) || legacy.PTFRR3Faulted() { return "Refused: existing Body/Relic journal faulted."; }
    let status = legacy.PTFRR3StartBodyRelic();
    if !BodyPolicy.BlockBody(player) || !BodyPolicy.BlockRelic(player) || legacy.PTFRR3Faulted() { return "Refused: " + status; }
    this.profileID = StringToName(ProfileDefinition.ID()); this.revision = ProfileDefinition.Revision(); this.fingerprint = StringToName(ProfileDefinition.Fingerprint());
    this.blocked = ProfileDefinition.OtherBlocked(); this.healthTarget = ProfileDefinition.Health();
    this.vitalsRequested = vitals; this.enabled = true; this.stage = 1; this.actor = player; this.warmup = 4;
    this.Note("Profile queued; Body/Relic preserved. Recovery vitals requested=" + ToString(vitals)); return this.GetStatus();
  }
  // Read-only setup diagnostics. A health fault is separate from the saved refund journal.
  public func LC1HealthFailure() -> String {
    if this.enabled && this.vitalsRequested && this.stage >= 3 && this.stage <= 4 &&
      IsDefined(this.physical) && this.physical.Faulted() { return this.physical.Status(); }
    return "";
  }
  public func LC1InitializationStatus() -> String { return this.initializationStatus; }
  public func LC1InitializationHeld() -> Bool { return this.initializationHeld; }
  public func LC1LedgerValid(player:ref<PlayerPuppet>) -> Bool {
    if !this.PTFRPAComplete() || !this.MatchesDefinition() || !IsDefined(player) { return false; }
    let data=PlayerDevelopmentSystem.GetData(player);if !IsDefined(data) { return false; }
    let current=data.PTFRR2Snapshot();return current.valid && current.body==3 && BodyPolicy.Total(current)==0 && RelicCatalogue.Total(current)==0 && this.EquipmentLedgerValid(current);
  }
  public func LC1PhysicalReady() -> Bool {
    return this.PTFRPAComplete() && (!this.vitalsRequested || (IsDefined(this.physical) && this.physical.VitalsReady()));
  }
  public func LC1Progress() -> String {
    let progress = "Other ranks: " + ToString(this.refunded) + " / " + ToString(this.starting);
    if this.equipmentRefundsPending { progress += " | equipment-dependent ranks pending: " + ToString(this.Total(this.expected)); }
    let game = this.GetGameInstance();
    let player = GameInstance.GetPlayerSystem(game).GetLocalPlayerMainGameObject() as PlayerPuppet;
    let chrome = CyberwarePolicy.Get(game);
    if IsDefined(player) && IsDefined(chrome) && !chrome.PTFRR2Ready(player) {
      return progress + "\n" + chrome.GetStatus();
    }
    if StrBeginsWith(this.detail, "Refund deferred") || StrBeginsWith(this.detail, "Cleared closing slot") || StrBeginsWith(this.detail, "Waiting for vitals") ||
      StrBeginsWith(this.detail, "Waiting:") {
      return progress + "\n" + this.detail;
    }
    return progress;
  }
  public func PTFRPAConfigured() -> Bool {
    return this.enabled && this.MatchesDefinition() && this.stage >= 1 && this.stage <= 4;
  }
  public func PTFRPAComplete() -> Bool {
    return this.PTFRPAConfigured() && this.stage == 4 && !this.inflight;
  }
  public func PTFRPAFaulted() -> Bool {
    return this.stage == 5;
  }
  private func Fail(message: String) -> Void { this.mutation = false; this.stage = 5; this.Note("STOPPED: " + message); }
  private func Note(message: String) -> Void { this.detail = message; this.audit += message + "\n"; ModLog(n"PTFR_Restrictions_R3", message); }
  public func GetAudit() -> String { return this.audit; }
  public func GetStatus() -> String {
    return "Profile R3 " + ToString(this.profileID) + " revision=" + ToString(this.revision) + " stage=" + ToString(this.stage) +
      " inflight=" + ToString(this.inflight) + " other ranks refunded=" + ToString(this.refunded) + "/" + ToString(this.starting) +
      " equipment refunds pending=" + ToString(this.equipmentRefundsPending) +
      " recovery vitals requested=" + ToString(this.vitalsRequested) + " | " + this.RecoveryStatus() + " | " + this.detail +
      " | " + (IsDefined(this.physical) ? this.physical.Status() : "Physical module not attached");
  }
  public func Measure() -> String {
    return BodyPolicy.Get(this.GetGameInstance()).PTFRR3MeasureNative() + " | Recovery vitals requested=" + ToString(this.vitalsRequested) +
      " | " + this.RecoveryStatus() + " | " + (IsDefined(this.physical) ? this.physical.Status() : "Physical module not attached");
  }
}

public class ProfileStep extends ScriptableSystemRequest { public let epoch: Int32; public let player: wref<PlayerPuppet>; }
public class ProfileTick extends DelayCallback {
  private let policy: wref<ProfilePolicy>; private let epoch: Int32;
  public static func Create(policy: ref<ProfilePolicy>, epoch: Int32) -> ref<ProfileTick> {
    let tick = new ProfileTick(); tick.policy = policy; tick.epoch = epoch; return tick;
  }
  public func Call() -> Void { if IsDefined(this.policy) { this.policy.Poll(this.epoch); } }
}


public class ProfilePulse extends ScriptableSystemRequest { public let epoch: Int32; }
public class ProfileRestored extends ScriptableSystemRequest {}

@wrapMethod(PlayerDevelopmentData)
public final func OnRestored(gameInstance: GameInstance) -> Void {
  wrappedMethod(gameInstance);
  let profile = ProfilePolicy.Get(gameInstance);
  if IsDefined(profile) { profile.Restored(); }
}

// Appended inside the existing PTFR.RestrictionsR3 module.
public abstract class RecoverySettings {
  public static func DurationDays() -> Int32 { return 30; }
  public static func BruiseDays() -> Int32 { return 14; }
  public static func StartingHealth() -> Float { return 25.00; }
  public static func RecoveredHealth() -> Float { return 125.00; }
  public static func StartingStamina() -> Float { return 25.00; }
  public static func RecoveredStamina() -> Float { return 75.00; }

  // Index of the latest 23:55 checkpoint, including the previous day before 23:55.
  public static func CheckpointDay(seconds: Int32) -> Int32 {
    let secondsPerDay = 86400;
    let checkpointTime = 23 * 3600 + 55 * 60;
    let day = seconds / secondsPerDay;
    return seconds % secondsPerDay < checkpointTime ? day - 1 : day;
  }

  public static func ElapsedDays(startSeconds: Int32, nowSeconds: Int32, savedDays: Int32) -> Int32 {
    if startSeconds < 0 || nowSeconds < startSeconds { return savedDays; }
    let days = (nowSeconds - startSeconds) / 86400;
    return days > savedDays ? days : savedDays;
  }

  public static func Curve(progress: Float) -> Float { return progress; }

  private static func Progress(days: Int32) -> Float {
    if days <= 0 { return 0.00; }
    let duration = RecoverySettings.DurationDays();
    if days >= duration { return 1.00; }
    return ClampF(RecoverySettings.Curve(Cast<Float>(days) / Cast<Float>(duration)), 0.00, 1.00);
  }

  public static func Health(days: Int32) -> Float {
    let start = RecoverySettings.StartingHealth();
    return start + (RecoverySettings.RecoveredHealth() - start) * RecoverySettings.Progress(days);
  }

  public static func Stamina(days: Int32) -> Float {
    let start = RecoverySettings.StartingStamina();
    return start + (RecoverySettings.RecoveredStamina() - start) * RecoverySettings.Progress(days);
  }

  public static func VitalsValid() -> Bool {
    return RecoverySettings.DurationDays() > 0 &&
      RecoverySettings.StartingHealth() >= 1.00 && RecoverySettings.RecoveredHealth() >= RecoverySettings.StartingHealth() &&
      RecoverySettings.RecoveredHealth() <= 100000.00 &&
      RecoverySettings.StartingStamina() >= 1.00 && RecoverySettings.RecoveredStamina() >= RecoverySettings.StartingStamina() &&
      RecoverySettings.RecoveredStamina() <= 100000.00;
  }
}

// Owns one unsaved modifier, and for Health only, the bounded no-refill
// correction used by the previous profile. Never sweeps another stat owner.
public class RecoveryVital extends IScriptable {
  private let stat: gamedataStatType;
  private let pool: gamedataStatPoolType;
  private let modifier: ref<gameStatModifierData>;
  private let factor: Float;
  private let ready: Bool;
  private let fault: Bool;
  private let detail: String;
  private let ceiling: Float;
  private let pending: Int32;

  public static func Create(stat: gamedataStatType, pool: gamedataStatPoolType) -> ref<RecoveryVital> {
    let vital = new RecoveryVital();
    vital.stat = stat;
    vital.pool = pool;
    vital.factor = 1.00;
    return vital;
  }

  public static func ActorReady(player: ref<PlayerPuppet>) -> Bool {
    return IsDefined(player) && player.IsAttached() && !player.IsDead() && !player.IsReplacer() &&
      GameInstance.GetPlayerSystem(player.GetGame()).GetLocalPlayerMainGameObject() == player;
  }

  public func PoolReady(player: ref<PlayerPuppet>) -> Bool {
    if !RecoveryVital.ActorReady(player) { return false; }
    let stats = GameInstance.GetStatsSystem(player.GetGame());
    let pools = GameInstance.GetStatPoolsSystem(player.GetGame());
    if !IsDefined(stats) || !IsDefined(pools) { return false; }
    let id = Cast<StatsObjectID>(player.GetEntityID());
    let maximum = stats.GetStatValue(id, this.stat);
    let poolMax = pools.GetStatPoolMaxPointValue(id, this.pool);
    return maximum > 0.00 && maximum < 1000000.00 && poolMax > 0.00 && poolMax < 1000000.00;
  }

  private func Stop(message: String) -> Void {
    this.fault = true;
    this.ready = false;
    this.detail = "STOPPED: " + message;
    ModLog(n"PTFR_Restrictions_R3", this.Status());
  }

  private func BeginChange(player: ref<PlayerPuppet>) -> Void {
    this.ready = false;
    if this.pending == 0 && Equals(this.pool, gamedataStatPoolType.Health) {
      this.ceiling = GameInstance.GetStatPoolsSystem(player.GetGame()).GetStatPoolValue(
        Cast<StatsObjectID>(player.GetEntityID()), this.pool, false);
    }
    this.pending = 12;
  }

  private func ReadBack(player: ref<PlayerPuppet>, maximum: Float, poolMaximum: Float) -> Void {
    if this.pending <= 0 { return; }
    if AbsF(poolMaximum - maximum) >= 0.05 {
      this.pending -= 1;
      if this.pending == 0 {
        ModLog(n"PTFR_Restrictions_R3", "Recovery pool still settling. Stat=" + ToString(maximum) +
          " pool maximum=" + ToString(poolMaximum));
      }
      return;
    }

    // Once the maximum settles, correct a possible refill once. Native healing
    // and damage can change the current value again before the next sample.
    this.pending = 0;
    if Equals(this.pool, gamedataStatPoolType.Health) {
      let pools = GameInstance.GetStatPoolsSystem(player.GetGame());
      let id = Cast<StatsObjectID>(player.GetEntityID());
      let excess = pools.GetStatPoolValue(id, this.pool, false) - this.ceiling;
      if excess > 0.01 {
        pools.RequestChangingStatPoolValue(id, this.pool, -excess, player, false, false);
      }
    }
  }

  private func RemoveOwned(player: ref<PlayerPuppet>) -> Bool {
    if IsDefined(this.modifier) {
      let stats = GameInstance.GetStatsSystem(player.GetGame());
      if !stats.RemoveModifier(Cast<StatsObjectID>(player.GetEntityID()), this.modifier) { return false; }
    }
    this.modifier = null;
    this.factor = 1.00;
    this.ready = false;
    return true;
  }

  public func Release(player: ref<PlayerPuppet>) -> Void {
    if IsDefined(player) && !this.RemoveOwned(player) { this.Stop("Owned modifier could not be released"); }
    this.pending = 0;
  }

  public func Disable(player: ref<PlayerPuppet>) -> Void {
    this.ready = false;
    if !this.PoolReady(player) { return; }
    if IsDefined(this.modifier) {
      this.BeginChange(player);
      if !this.RemoveOwned(player) { this.Stop("Owned modifier could not be removed"); }
      return;
    }
    let id = Cast<StatsObjectID>(player.GetEntityID());
    let stats = GameInstance.GetStatsSystem(player.GetGame());
    let pools = GameInstance.GetStatPoolsSystem(player.GetGame());
    this.ReadBack(player, stats.GetStatValue(id, this.stat), pools.GetStatPoolMaxPointValue(id, this.pool));
  }

  public func Update(player: ref<PlayerPuppet>, target: Float) -> Void {
    if this.fault { return; }
    if !this.PoolReady(player) {
      this.ready = false;
      this.detail = "Waiting for native stat pool";
      return;
    }
    if !(target >= 1.00 && target <= 100000.00) { this.Stop("Invalid maximum target"); return; }
    let id = Cast<StatsObjectID>(player.GetEntityID());
    let stats = GameInstance.GetStatsSystem(player.GetGame());
    let pools = GameInstance.GetStatPoolsSystem(player.GetGame());
    let maximum = stats.GetStatValue(id, this.stat);
    let poolMaximum = pools.GetStatPoolMaxPointValue(id, this.pool);
    // Apply the newest cap even when the previous pool update is still settling.
    if AbsF(maximum - target) > 0.02 {
      let nextFactor = this.factor * target / maximum;
      if !(nextFactor > 0.000001 && nextFactor < 100000.00) { this.Stop("Invalid maximum scaling factor"); return; }
      this.BeginChange(player);
      if !this.RemoveOwned(player) { this.Stop("Owned modifier could not be replaced"); return; }
      let next = RPGManager.CreateStatModifier(this.stat, gameStatModifierType.Multiplier, nextFactor);
      if !stats.AddModifier(id, next) { this.Stop("Owned modifier admission failed"); return; }
      this.modifier = next;
      this.factor = nextFactor;
      if AbsF(stats.GetStatValue(id, this.stat) - target) > 0.05 { this.Stop("Maximum stat did not match target"); return; }
      this.detail = "Target " + ToString(target) + "; awaiting pool readback";
      return;
    }
    this.ReadBack(player, maximum, poolMaximum);
    let wasReady = this.ready;
    this.ready = AbsF(poolMaximum - target) < 0.05;
    this.detail = "target=" + ToString(target) + " stat=" + ToString(maximum) + " pool=" + ToString(poolMaximum);
    if this.ready && !wasReady { ModLog(n"PTFR_Restrictions_R3", this.Status()); }
  }

  public func Ready() -> Bool { return this.ready && !this.fault; }
  public func Faulted() -> Bool { return this.fault; }
  public func Status() -> String {
    return EnumValueToString("gamedataStatType", Cast<Int64>(EnumInt(this.stat))) + " " + this.detail;
  }
}
