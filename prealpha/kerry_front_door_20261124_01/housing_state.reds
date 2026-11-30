  private persistent let kerryFrontDoorInitialized: Bool;

  private func InitializeKerryFrontDoor() -> Void {
    if this.kerryFrontDoorInitialized || this.Own("kerry", "ScopeIssued") != 1 || this.Fact("sq011_done") < 1 ||
       (this.Fact("sq028_kerry_friend") < 1 && this.Fact("sq028_kerry_relationship") < 1) {
      return;
    }
    let game = this.GetGameInstance();
    if !StartupCoverLC1.GameplayReleased(game) { return; }
    // Static entity for sq011_dvc_kerry_villa_door in the North Oak villa gameplay prefab.
    let door = GameInstance.FindEntityByID(game, EntityID.FromHash(13571971157488049661ul)) as Door;
    if IsDefined(door) && door.PTFRInitializeKerryEntrance(this.Player()) {
      this.kerryFrontDoorInitialized = true;
    }
  }
