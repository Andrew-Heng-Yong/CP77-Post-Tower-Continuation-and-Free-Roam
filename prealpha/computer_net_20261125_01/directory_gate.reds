  public func CanShowTowerNetDirectory() -> Bool {
    return this.Tower() && this.Fact("PTFRPA2_Finished") == 1 && this.Fact("PTFRPA2_Fault") == 0 &&
      this.Fact("q307_nc_inquirer_accessed") > 0 && StartupCoverLC1.GameplayReleased(this.GetGameInstance());
  }
