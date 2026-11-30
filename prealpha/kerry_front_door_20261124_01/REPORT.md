# Kerry’s villa front door

The post-Tower housing system now closes Kerry’s front door once when the house is loaded and V has earned access. The door keeps its native Open and Close interaction. A saved housing flag remembers that the default was applied, so V can leave the door open or closed on later visits.

## What left it open

AutoSave-10 puts V 68.65 metres from the house entrance. The saved controller for `sq011_dvc_kerry_villa_door` is on, open, unlocked and unsealed. The door is interactive and has automatic closing turned off. The separate side gate is saved closed. In Kerry’s original mansion quest, node 2415 unlocks and opens the house entrance. That action can produce the observed state. The save records the resulting position of the door without identifying which action last set it. [Door placements, provider hashes, quest actions and saved states](door_evidence.json)

## How the default is applied

The existing once-per-second housing check looks up the single placed door after genuine Tower completion, housing readiness, gameplay release and the villa access receipt. It also checks completion of Kerry’s mansion quest and the existing friendship or relationship. The lookup sees the door only once the engine has streamed it. A busy, locked, sealed, unpowered or initializing door is left for a later check. If V loads within three metres of an open doorway, the change waits until V steps clear.

The housing script uses the door controller’s native open-state setter and the door’s native movement routine to bring the controller and visible door into agreement. Once both are closed, it records the one-time result. The driveway gate has a separate identity. [Housing condition](housing_state.reds) · [Door update](door.reds)

## Verification

All 151 registered script sources compiled together. Readback of the compiled methods confirmed the exact door ID, eligibility checks, state change and persistent flag. Twenty-five offline fixtures covered the observed AutoSave-10 state, a second post-Tower save, an in-ending save, the doorway clearance check, deferred retries and manual Open and Close across a modeled reload. The branch fixtures simulate the engine callbacks. The visual result and interaction prompt still need an in-game visit. [Offline results](verification.json)

Installation, an interruption after file replacement, and recovery with an independently edited file were tested in workspace copies. [Recovery checks](rollback_fixtures.json)

## Installation

The closed-game installation replaced `r6/scripts/PTFR_Consolidated/PTFR_Housing.reds` and verified its rollback copy. All 53 managed paths matched the candidate. The checks preserved 553 save files and 707 external mod files. The preceding build retains the source for the combined archive, including the villa lip-sync correction. [Installed manifest and backup](installed_manifest.json)

To check the result in game, load AutoSave-10 and walk up the driveway. The house entrance should be closed and offer **Open**. After opening it, V can leave it open, save and reload. The one-time default should let that choice stand.
