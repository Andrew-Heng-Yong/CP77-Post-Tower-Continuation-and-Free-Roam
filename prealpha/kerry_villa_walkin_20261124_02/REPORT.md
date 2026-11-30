# Kerry’s villa entry crash on AutoSave-10

At 2:28 p.m. Toronto time on 24 November, the game crashed while initializing V in the post-Tower villa interaction scene. The crash report contains the same AutoSave-10 as the 2:04 p.m. incident. The last observer position was about four metres from the previous one. All 53 installed files matched the build that disabled the four unused prop requests. The earlier dump stopped during a UI animation update. Whether the two crashes share a cause is unknown. [Crash findings](findings.json) · [Previous walk-in investigation](../kerry_villa_entry_20261124_01/REPORT.md)

## What failed

The new dump identifies both the private villa scene and V’s player definition in the failing lookup. V requested lip-sync slot 1, the second entry in a table with only one slot. In the original game scene, slot 0 belonged to Kerry and slot 1 belonged to V. The post-Tower scene kept those two resource declarations after removing Kerry from its cast. V was the only remaining character who used either declaration. [Captured scene, player and table bounds](findings.json)

## What changed

The correction removes Kerry’s unused lip-sync reference from the private scene and assigns V’s original animation reference to slot 0. Both the player ID and the referenced V animation are preserved. The villa’s earned-access controller, both seats, wardrobe, shower and exit follow their existing paths. The four rental apartments and Kerry’s separate mirror already use a single V lip-sync slot at index 0. [Packed scene and comparison checks](verification.json)

The offline regression check verified that V’s reference fits the table size captured in the crash. It rejects both the former player index and a slot pointing to Kerry’s animation. Restoring the old index and both resource entries reproduced the previous scene byte for byte. All 44 scene nodes and the other 1,779 archive members matched the installed predecessor. The installation and interrupted-rollback tests passed, including protection for independently changed files. [Scene verification](verification.json) · [Recovery tests](rollback_fixtures.json)

## Installation

The closed-game update replaced the combined archive. Independent readback verified all 53 managed files, the installed villa scene and the backup of its predecessor. All 707 external mod files and all 553 save files matched their pre-install hashes. The pending gameplay check is to load AutoSave-10 and walk from the front gate into the house. [Installed manifest](installed_manifest.json)
