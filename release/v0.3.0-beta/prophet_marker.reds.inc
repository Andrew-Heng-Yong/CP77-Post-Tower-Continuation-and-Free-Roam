  private func HideDeferredProphetMarker() -> Void {
    let game = this.GetGameInstance();
    if this.warmup > 0 || !this.Common() || !StartupCoverLC1.GameplayReleased(game) ||
       this.Own(15, "Issued") != 0 || this.Own(15, "Finished") != 0 || this.Own(15, "Fault") != 0 ||
       this.Fact("PTFRS25_MQ026_FRESH_Issued") != 0 || this.Fact("PTFRS25_MQ026_FRESH_Finished") != 0 ||
       this.Fact("PTFRS25_MQ026_FRESH_Fault") != 0 || this.Fact("mq026_done") != 0 { return; }

    let journal = GameInstance.GetJournalManager(game);
    if !IsDefined(journal) || journal.HasAnyDelayedStateChanges() { return; }
    let path = "points_of_interest/minor_quests/mq026_prophet";
    let kind = "gameJournalPointOfInterestMappin";
    let marker = journal.GetEntryByString(path, kind);
    if !IsDefined(marker) || NotEquals(journal.GetEntryState(marker), gameJournalEntryState.Active) { return; }

    let paths = SideJobDataS23.Paths15();
    let classes = SideJobDataS23.Classes15();
    let i = 0;
    let entry: wref<JournalEntry>;
    while i < ArraySize(paths) {
      entry = journal.GetEntryByString(paths[i], classes[i]);
      if !IsDefined(entry) || NotEquals(journal.GetEntryState(entry), gameJournalEntryState.Inactive) { return; }
      i += 1;
    }
    // MQ026's pre-ending sermon facts can survive the vanilla Tower cleanup.
    journal.ChangeEntryState(path, kind, gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
  }

