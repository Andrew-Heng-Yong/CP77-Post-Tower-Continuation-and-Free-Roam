@addField(EquipmentSystemPlayerData)
private let ptfrOpticZoom: Float;

@addField(EquipmentSystemPlayerData)
private let ptfrOpticZoomModifiers: array<ref<gameStatModifierData>>;

@addMethod(EquipmentSystemPlayerData)
private final func PTFRReadOpticZoom(item: wref<gameItemData>, ownerID: StatsObjectID) -> Float {
  let packages = this.PTFREquipPackages(item);
  let zoomRecords: array<wref<StatModifier_Record>>;
  let seen: array<TweakDBID>;
  let i = 0;
  while i < ArraySize(packages) {
    if !ArrayContains(seen, packages[i]) {
      ArrayPush(seen, packages[i]);
      let package = TweakDBInterface.GetGameplayLogicPackageRecord(packages[i]);
      if IsDefined(package) {
        let j = 0;
        while j < package.GetStatsCount() {
          let mod = package.GetStatsItem(j);
          if IsDefined(mod) {
            let stat = mod.StatType();
            if IsDefined(stat) && Equals(stat.StatType(), gamedataStatType.KiroshiMaxZoomLevel) {
              ArrayPush(zoomRecords, mod);
            }
          }
          j += 1;
        }
      }
    }
    i += 1;
  }
  let cap = item.GetStatValueByType(gamedataStatType.KiroshiMaxZoomLevel);
  if ArraySize(zoomRecords) > 0 {
    let stats = GameInstance.GetStatsSystem(this.m_owner.GetGame());
    cap = MaxF(cap, stats.CalculateModifierListValue(ownerID, zoomRecords));
  }
  // Use the stock entry-level optical zoom when the item has no native cap.
  return cap > 0.00 ? cap : 2.00;
}

@addMethod(EquipmentSystemPlayerData)
private final func PTFRClearOpticZoom() -> Void {
  let stats = GameInstance.GetStatsSystem(this.m_owner.GetGame());
  let ownerID = Cast<StatsObjectID>(this.m_owner.GetEntityID());
  let i = 0;
  while i < ArraySize(this.ptfrOpticZoomModifiers) {
    stats.RemoveModifier(ownerID, this.ptfrOpticZoomModifiers[i]);
    i += 1;
  }
  ArrayClear(this.ptfrOpticZoomModifiers);
  this.ptfrOpticZoom = 0.00;
}

@addMethod(EquipmentSystemPlayerData)
private final func PTFRRefreshOpticZoom(ids: array<ItemID>) -> Bool {
  let cap = 0.00;
  let i = 0;
  while i < ArraySize(ids) {
    let index = this.PTFRFindTreatment(ids[i]);
    if index >= 0 { cap = MaxF(cap, this.ptfrTreated[index].opticZoom); }
    i += 1;
  }
  if cap == this.ptfrOpticZoom { return true; }
  this.PTFRClearOpticZoom();
  if cap <= 0.00 { return true; }

  let stats = GameInstance.GetStatsSystem(this.m_owner.GetGame());
  let ownerID = Cast<StatsObjectID>(this.m_owner.GetEntityID());
  // Native Focus Mode requires HasCybereye. Bounty access and item perks
  // stay on the suppressed side of the equipment package.
  let mods: array<ref<gameStatModifierData>> = [
    RPGManager.CreateStatModifier(gamedataStatType.HasCybereye, gameStatModifierType.Additive, 1.00),
    RPGManager.CreateStatModifier(gamedataStatType.CanUseZoom, gameStatModifierType.Additive, 1.00),
    RPGManager.CreateStatModifier(gamedataStatType.KiroshiMaxZoomLevel, gameStatModifierType.Additive, cap)
  ];
  i = 0;
  while i < ArraySize(mods) {
    if !stats.AddModifier(ownerID, mods[i]) {
      this.PTFRClearOpticZoom();
      return false;
    }
    ArrayPush(this.ptfrOpticZoomModifiers, mods[i]);
    i += 1;
  }
  this.ptfrOpticZoom = cap;
  return true;
}
