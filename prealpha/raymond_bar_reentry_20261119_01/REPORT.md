# Raymond Chandler Evening at El Coyote Cojo

Installed on 19 November 2026 over the NCART and *Welcome to Paradise!* build. The installer replaced the combined archive and the S29 script. The post-install check verified all 51 Core files, 93 protected files, all 523 save files and both predecessor files in the rollback backup. [Installed manifest](installed_manifest.json) · [Staged manifest](candidate_01/core_manifest.json)

## What changes in game

Once Raymond earns its original undiscovered marker, V can approach the confrontation, leave before Pepe opens the first objective, and find the same marker on returning. The checkpoint now passes control directly to the existing bar scene. That scene uses El Coyote Cojo's own boundary to pause on exit and resume on entry. This rule applies throughout the opening bar conversation while interruptions are enabled. V still needs to approach the confrontation to start it for the first time and to make a decision when the dialogue reaches that point. [Bar handler](cook.ps1)

The S29 handler also reconciles the original marker on qualifying saves that already passed the old hide step. Once the journal takes over, the handler quietly hides the marker and stops checking it for that session. Loading a save makes it evaluate that save's state again. The quest continues to own its actors, dialogue, journal objectives, failure timer and rewards. [Marker logic](marker.reds.inc)

## Offline verification

| Save | Original state | Expected result from the staged handler |
| --- | --- | --- |
| ManualSave-31 | Pre-ending, original marker visible | Original marker stays visible |
| ManualSave-32 | Post-Tower, native 12-hour wait registered | Marker stays hidden until the earned unlock |
| AutoSave-12 | Marker already visible, first approach pending | Marker stays visible |
| AutoSave-13 and AutoSave-2 | Outside the bar, original scene present, journal inactive | Marker returns and the encounter waits for V to enter |
| AutoSave-0 | Back inside, original scene present, journal inactive | Marker returns while undiscovered and the bar satisfies the return condition |
| AutoSave-1 | Quest active, first objective and intervention decision succeeded | Marker stays hidden and existing progress carries forward |

The user previously reported that reloading AutoSave-0 let the quest start on the preceding build. The table records the projection made at staging. The subsequent AutoSave-2 retest is recorded below. [Read-only save checks](work/save_fixtures.json)

The comparison covered every original scene node, line timing, exit, resource binding and nested bar graph. Existing saved scene nodes keep their IDs. The compiled caller requests reapplication of the room conditions on load. Its global interruption-enable operation runs only at scene entry. REDscript compiled against 149 registered sources. All 1,772 archive members were read back and the two private resources had one provider each across 135 archives. [Verifier](verify.py) · [Verification result](candidate_01/verification.json)

## Live retest from AutoSave-2

The player loaded AutoSave-2 with this build. The undiscovered marker appeared. After V went back into El Coyote Cojo, the confrontation stayed idle. The return behavior projected in the offline checks failed on this save. The on-disk AutoSave-2 captures the encounter before this attempt.
