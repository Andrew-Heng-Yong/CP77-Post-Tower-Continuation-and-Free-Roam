// The record is selected only for an actual main-menu load request.
@addMethod(gameuiSaveHandlingController)
public static native func PTFRClassifyRecapSlot(slot: String) -> Int32;

public class StartupRecap extends ScriptableService {
  private let loadedSave: Bool;
  private let overridePending: Bool;
  private let original: Uint64;

  public static func Get() -> ref<StartupRecap> {
    return GameInstance.GetScriptableServiceContainer().GetService(n"PTFR.LoadingCoverLC1.StartupRecap") as StartupRecap;
  }

  private cb func OnLoad() {
    this.loadedSave = false;
    this.overridePending = false;
    GameInstance.GetCallbackSystem().RegisterCallback(n"Session/Start", this, n"OnStarted", true);
  }

  private cb func OnStarted(event: ref<GameSessionEvent>) {
    if !event.IsPreGame() && event.IsRestored() {
      this.loadedSave = true;
      this.overridePending = false;
    }
  }

  // Return the queued screen to the engine before another selection or New Game.
  public func Restore(menu: ref<gameuiSaveHandlingController>) {
    if this.overridePending {
      menu.SetNextInitialLoadingScreen(this.original);
      menu.PreSpawnInitialLoadingScreen(this.original);
      this.overridePending = false;
    }
  }

  public func Select(menu: ref<gameuiSaveHandlingController>, folder: String, metadataName: String, original: Uint64) -> Uint64 {
    let verdict: Int32;
    let other: Int32;
    this.Restore(menu);
    if this.loadedSave || !menu.GetSystemRequestsHandler().IsPreGame() { return original; }
    verdict = gameuiSaveHandlingController.PTFRClassifyRecapSlot(folder);
    if NotEquals(metadataName, "") && NotEquals(metadataName, folder) {
      other = gameuiSaveHandlingController.PTFRClassifyRecapSlot(metadataName);
      if verdict < 0 { verdict = other; }
      else { if other >= 0 && other != verdict { return original; } }
    }
    if verdict != 1 || !IsDefined(TweakDBInterface.GetInitLoadingScreenRecord(t"InitLoadingScreen.PTFRArasakaRecap")) { return original; }
    this.original = original;
    this.overridePending = true;
    let id = TDBID.ToNumber(t"InitLoadingScreen.PTFRArasakaRecap");
    menu.SetNextInitialLoadingScreen(id);
    return id;
  }
}

@addField(SingleplayerMenuGameController)
private let ptfrRecapFirstFolder: String;

@addField(SingleplayerMenuGameController)
private let ptfrRecapMetadata: ref<SaveMetadataInfo>;

@wrapMethod(SingleplayerMenuGameController)
protected cb func OnSavesForLoadReady(saves: array<String>) -> Bool {
  this.ptfrRecapFirstFolder = ArraySize(saves) > 0 ? saves[0] : "";
  this.ptfrRecapMetadata = null;
  return wrappedMethod(saves);
}

@wrapMethod(SingleplayerMenuGameController)
protected cb func OnSaveMetadataReady(info: ref<SaveMetadataInfo>) -> Bool {
  if info.saveIndex == 0 { this.ptfrRecapMetadata = info; }
  return wrappedMethod(info);
}

@wrapMethod(SingleplayerMenuGameController)
protected func HandleMenuItemActivate(data: ref<PauseMenuListItemData>) -> Bool {
  let state = StartupRecap.Get();
  if IsDefined(state) {
    state.Restore(this);
    if Equals(data.action, PauseMenuAction.QuickLoad) && this.m_savesReady && this.m_savesCount > 0 && this.m_requestHandler.IsPreGame() {
      let info = this.ptfrRecapMetadata;
      let latest = this.m_requestHandler.GetLatestSaveMetadata();
      if IsDefined(info) || IsDefined(latest) {
        let original = IsDefined(info) ? info.initialLoadingScreenID : latest.initialLoadingScreenID;
        let selected = state.Select(this, this.ptfrRecapFirstFolder, IsDefined(info) ? info.internalName : "", original);
        if selected != original { this.PreSpawnInitialLoadingScreen(selected); }
      }
    }
  }
  return wrappedMethod(data);
}

@addMethod(LoadListItem)
public final func PTFRRecapName() -> String {
  return IsDefined(this.m_metadata) ? this.m_metadata.internalName : "";
}

@addMethod(LoadListItem)
public final func PTFRRecapSetID(id: Uint64) {
  this.m_initialLoadingID = id;
}

@wrapMethod(LoadGameMenuGameController)
private final func LoadGame(controller: ref<LoadListItem>) {
  let state = StartupRecap.Get();
  let original = controller.GetInitialLoadingID();
  let selected = original;
  if IsDefined(state) && this.GetSystemRequestsHandler().IsPreGame() && controller.ValidSlot() {
    let index = controller.SaveIndex();
    let folder = index >= 0 && index < ArraySize(this.m_saves) ? this.m_saves[index] : "";
    selected = state.Select(this, folder, controller.PTFRRecapName(), original);
    if selected != original {
      controller.PTFRRecapSetID(selected);
      // The mod-verification branch delegates straight to LoadModdedSave.
      if controller.IsModded() { this.PreSpawnInitialLoadingScreen(selected); }
    }
  }
  wrappedMethod(controller);
  if selected != original { controller.PTFRRecapSetID(original); }
}
