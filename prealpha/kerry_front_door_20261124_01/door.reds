@addMethod(Door)
public final func PTFRInitializeKerryEntrance(player: ref<PlayerPuppet>) -> Bool {
  if !IsDefined(player) || player.IsReplacer() || !this.IsInitialized() || !this.IsLogicReady() { return false; }
  let ps = this.GetDevicePS();
  if !IsDefined(ps) || !ps.IsON() || ps.IsLocked() || ps.IsSealed() || ps.IsBusy() { return false; }
  if !ps.IsOpen() && !this.m_isVisuallyOpened { return true; }
  // A save can resume with V standing in the doorway.
  if Vector4.Distance(player.GetWorldPosition(), this.GetWorldPosition()) <= 3.0 { return false; }
  if ps.IsOpen() { ps.SetIsOpened(false); }
  if this.m_isVisuallyOpened { this.MoveDoor(false, true); }
  return !ps.IsOpen() && !this.m_isVisuallyOpened;
}
