"""Door state transitions with saved inputs and simulated engine callbacks."""
from dataclasses import asdict, dataclass, replace
import json
import re

from stage import require


def statements(code):
    return [re.sub(r"\$local\$\d+", "", line.strip()) for line in code.splitlines()
            if line.strip() != "};" and not line.strip().startswith("let ")]


@dataclass
class DoorState:
    opened: bool = True
    visual: bool = True
    receipt: bool = False
    locked: bool = False
    sealed: bool = False
    busy: bool = False
    powered: bool = True
    distance: float = 10.0
    ready: bool = True
    released: bool = True
    issued: bool = True
    finished_quest: bool = True
    friend: bool = True
    relationship: bool = False
    streamed: bool = True
    player: bool = True
    replacer: bool = False
    initialized: bool = True
    logic_ready: bool = True
    has_ps: bool = True

    def poll(self):
        if not self.ready or self.receipt or not self.issued or not self.finished_quest or not (self.friend or self.relationship):
            return
        if not self.released or not self.streamed or not self.player or self.replacer or not self.initialized or not self.logic_ready:
            return
        if not self.has_ps or not self.powered or self.locked or self.sealed or self.busy:
            return
        if self.opened or self.visual:
            if self.distance <= 3.0:
                return
            self.opened = self.visual = False
        self.receipt = True

    @classmethod
    def from_save(cls, sample):
        facts = sample["facts"]
        ps = sample["controllers"]["entrance"]
        ones = ("PostTowerFreeRoamActive", "PTFRP0_DR13", "q307_done", "q307_finished", "q307_2079",
                "q307_main_game_killed", "q307_ep1_killed", "PTFRH1_Ready", "PTFRH1_RelationshipsApplied")
        ones += tuple("PTFRH1_" + location + "_LossApplied" for location in ("h10", "northside", "japantown", "glen", "corpo"))
        ready = all(facts[k] == 1 for k in ones) and not any(facts[k] for k in ("q307_active", "q307_debug_reset", "PTFRH1_Fault"))
        return cls(opened=bool(ps["isOpened"]), visual=bool(ps["isOpened"]), locked=bool(ps["isLocked"]),
                   sealed=bool(ps["isSealed"]), busy=bool(ps["isBusy"]), powered=ps["deviceState"] == "ON",
                   distance=sample["metres_from_entrance"], ready=ready, issued=facts["PTFRH1_kerry_ScopeIssued"] == 1,
                   finished_quest=(facts["sq011_done"] or 0) >= 1, friend=(facts["sq028_kerry_friend"] or 0) >= 1,
                   relationship=(facts["sq028_kerry_relationship"] or 0) >= 1)


def exercise(owner, door, saves):
    # Bind the model to the complete emitted methods, including the returns and all writes.
    require(statements(owner) == [
        'if this.kerryFrontDoorInitialized || this.Own("kerry", "ScopeIssued") != 1 || this.Fact("sq011_done") < 1 || this.Fact("sq028_kerry_friend") < 1 && this.Fact("sq028_kerry_relationship") < 1 {',
        'return;', 'game = this.GetGameInstance();', 'if !PTFR.LoadingCoverLC1.StartupCoverLC1.GameplayReleased(game) {',
        'return;', 'door = GameInstance.FindEntityByID(game, EntityID.FromHash(13571971157488049661u)) as Door;',
        'if IsDefined(door) && door.PTFRInitializeKerryEntrance(this.Player()) {', 'this.kerryFrontDoorInitialized = true;'
    ], "Changed emitted owner conditions or effects")
    require(statements(door) == [
        'if !IsDefined(player) || player.IsReplacer() || !this.IsInitialized() || !this.IsLogicReady() {',
        'return false;', 'ps = this.GetDevicePS();',
        'if !IsDefined(ps) || !ps.IsON() || ps.IsLocked() || ps.IsSealed() || ps.IsBusy() {', 'return false;',
        'if !ps.IsOpen() && !this.m_isVisuallyOpened {', 'return true;',
        'if Vector4.Distance(player.GetWorldPosition(), this.GetWorldPosition()) <= 3.00 {', 'return false;',
        'if ps.IsOpen() {', 'ps.SetIsOpened(false);',
        'if this.m_isVisuallyOpened {', 'this.MoveDoor(false, true);', 'return !ps.IsOpen() && !this.m_isVisuallyOpened;'
    ], "Changed emitted device conditions or effects")
    results = []
    for name, save in saves.items():
        state = DoorState.from_save(save)
        previous = replace(state)
        state.poll()
        expected = previous if name == "ManualSave-10" else replace(previous, receipt=True, opened=False, visual=False)
        require(previous.opened and not previous.locked and state == expected, f"Incorrect transition for {name}")
        results.append(name)

    for field, value in dict(ready=False, released=False, issued=False, finished_quest=False, friend=False, streamed=False,
                             player=False, replacer=True, initialized=False, logic_ready=False, has_ps=False, locked=True,
                             sealed=True, busy=True, powered=False, distance=3.0).items():
        state = DoorState(**{field: value})
        previous = replace(state)
        state.poll()
        require(state == previous, "Unexpected change at " + field)
        setattr(state, field, getattr(DoorState(), field))
        state.poll()
        require(state == DoorState(receipt=True, opened=False, visual=False), "Retry failed at " + field)
        results.append(field + " defer and retry")
    for opened, visual in ((False, False), (True, False), (False, True)):
        state = DoorState(opened=opened, visual=visual, distance=0.0 if not (opened or visual) else 4.0)
        state.poll()
        require(state.receipt and not state.opened and not state.visual, "Door state mismatch")
        results.append(f"controller open {opened}, visible open {visual}")
    state = DoorState(friend=False, relationship=True)
    state.poll()
    require(state.receipt and not state.opened, "Relationship-only access failed")
    results.append("relationship-only access")
    for manual_open in (True, False):
        state.opened = state.visual = manual_open
        restored = DoorState(**json.loads(json.dumps(asdict(state))))
        restored.poll()
        require(restored == state, "Receipt lost a manual door change")
        results.append("manual " + ("open" if manual_open else "close") + " persisted across modeled reload")
    return results
