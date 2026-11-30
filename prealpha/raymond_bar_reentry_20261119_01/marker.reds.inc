  private func SyncRaymondMarker() -> Void {
    if this.raymondMarkerSettled || this.warmup > 0 || this.Own(5, "Issued") != 1 || this.Own(5, "Entered") != 1 ||
       this.Own(5, "Fault") != 0 || !this.Common() { return; }
    let jm = GameInstance.GetJournalManager(this.GetGameInstance());
    if !IsDefined(jm) || jm.HasAnyDelayedStateChanges() { return; }
    let path = "quests/minor_quest/mq040_biosculpt";
    let first = path + "/mq040_biosculpt/01_bar_encounter";
    let markerPath = "points_of_interest/minor_quests/mq040_biosculpt";
    let quest = jm.GetEntryByString(path, "gameJournalQuest");
    let opening = jm.GetEntryByString(first, "gameJournalQuestObjective");
    let decision = jm.GetEntryByString(path + "/mq040_biosculpt/01a_intervene_decide", "gameJournalQuestObjective");
    let marker = jm.GetEntryByString(markerPath, "gameJournalPointOfInterestMappin");
    if !IsDefined(quest) || !IsDefined(opening) || !IsDefined(decision) || !IsDefined(marker) { return; }
    let visible = Equals(jm.GetEntryState(marker), gameJournalEntryState.Active);
    let hidden = Equals(jm.GetEntryState(marker), gameJournalEntryState.Inactive);
    let rootState = EnumInt(jm.GetEntryState(quest));
    let firstState = EnumInt(jm.GetEntryState(opening));
    let decisionState = EnumInt(jm.GetEntryState(decision));
    let inactive = EnumInt(gameJournalEntryState.Inactive);
    let failed = EnumInt(gameJournalEntryState.Failed);
    if (!visible && !hidden) || rootState < inactive || rootState > failed ||
       firstState < inactive || firstState > failed || decisionState < inactive || decisionState > failed { return; }
    let started = rootState != inactive || firstState != inactive || decisionState != inactive;
    if started || this.Own(5, "Finished") == 1 || this.Fact("mq040_done") != 0 ||
       this.Fact("mq040_gangers_scene_done") != 0 || this.Fact("mq040_mission_info") != 0 {
      if visible {
        jm.ChangeEntryState(markerPath, "gameJournalPointOfInterestMappin", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
      } else {
        this.raymondMarkerSettled = true;
      }
      return;
    }
    if hidden && this.Own(5, "Finished") == 0 && this.Fact("mq040_active") == 1 {
      jm.ChangeEntryState(markerPath, "gameJournalPointOfInterestMappin", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    }
  }

