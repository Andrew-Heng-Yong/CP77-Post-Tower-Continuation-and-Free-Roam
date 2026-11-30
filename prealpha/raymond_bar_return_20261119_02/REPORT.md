# Raymond Chandler Evening – returning to El Coyote Cojo

The player loaded AutoSave-2 on the 19 November marker build. The undiscovered marker appeared, but walking back into the bar left the confrontation idle. AutoSave-2 contains one saved private bar scene and the quest is already past its initial 12-game-hour wait. The save predates this attempt. [Installed build and live report](../raymond_bar_reentry_20261119_01/REPORT.md)

## What the saves show

| Save | Native bar state | Relevance |
| --- | --- | --- |
| AutoSave-2 and AutoSave-13 | The existing bar scene is present. The quest is waiting for V to enter. | Going back through the door must resume the existing opening. |
| AutoSave-0 | The same quest branch is waiting for V to leave. The saved content system holds the bar’s own `mq040_bar` lock. | An older save loaded inside can recognize V’s presence immediately. |
| AutoSave-1 | The quest is in the journal and the first objective and intervention decision have succeeded. | The older-save adoption ends before this stage. |
| ManualSave-31, ManualSave-32 and AutoSave-12 | Pre-ending, waiting for the earned unlock, and waiting for the first approach, respectively. | These cover the existing entry and marker rules. |

The previous build supplied a scene trigger that caches the last observation from a listener. The private scene resource still carried its original five-metre return condition. The failed session has no post-entry save showing which condition it evaluated. [Installed handler](../raymond_bar_reentry_20261119_01/cook.ps1) · [Saved room sources](work/room_sources.json)

## Doorway handler

The bar already checks when V crosses its boundary in either direction. The successor records each of those transitions in one private fact. Both the private scene resource and its quest caller use that observation. Returning inside makes the existing scene eligible to continue from its saved position. Leaving the bar pauses it while the scene allows interruptions. The bar’s normal cleanup clears the observation. [Cooked changes](cook.ps1)

For an older save already inside, the script can adopt the positive `mq040_bar` signal while the opening is still undiscovered. On an old save outside, crossing the doorway supplies the observation. This uses the existing post-Tower quest owner and its original entrance and exit checks. [Older-save adoption](adopt_inside.reds.inc)

## Verification

The serialized comparison covered every original bar graph node, socket, edge, scene line, journal write, exit, actor binding and interruption toggle. The verifier followed the entrance and exit loop and the cleanup route, and checked seven pinned saves. The staged package contains 51 Core files. All 1,772 archive members were read back. The two changed private resources each had one installed provider. REDscript compiled against 149 registered sources. [Verification](stage.py) · [Staged manifest](candidate_01/core_manifest.json) · [Results](candidate_01/verification.json)

## Installation

Installed on 19 November 2026 over the marker build. The installer replaced the combined archive and S29 script after three recovery tests passed. A second readback verified all 51 Core files, 93 protected files, the full set of 523 save files and both predecessor copies. AutoSave-2 matched its original SHA-256 after installation. [Installed manifest](installed_manifest.json) · [Recovery tests](deployment_01/fixture_results.json)

## In-game retest

On 19 November, the player confirmed that after loading AutoSave-2 and walking back into El Coyote Cojo, the paused confrontation resumed. This verifies re-entry for the saved opening on this build.
