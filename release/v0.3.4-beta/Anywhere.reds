module PTFR.Anywhere

public class TabletWorldSupport extends ScriptableService {
  private cb func OnLoad() {
    GameInstance.GetCallbackSystem()
      .RegisterCallback(n"Resource/Load", this, n"OnTabletLoad")
      .AddTarget(ResourceTarget.Path(r"towercontinued\\compat\\computer_anywhere\\tablet.questphase"));
  }

  private cb func OnTabletLoad(event: ref<ResourceEvent>) {
    let tablet = event.GetResource() as questQuestPhaseResource;
    if IsDefined(tablet) && ArraySize(tablet.phasePrefabs) == 1 {
      // Computer Anywhere 2.2.1 uses its own tablet scenes. Its only world
      // request is for Arasaka Tower, which the post-Tower apartment cannot own.
      if NodeRefToHash(tablet.phasePrefabs[0].prefabNodeRef) == NodeRefToHash(CreateNodeRef("#loc_arasaka_tower")) {
        ArrayErase(tablet.phasePrefabs, 0);
      }
    }
  }
}
