# Kerry’s villa walk-in crash, 24 November 2026

V was walking from the front gate toward the house when the game crashed at 2:04:51 p.m. Toronto time. The player had selected no prompt. The crash reporter attached AutoSave-10, written 31 seconds earlier. Its bytes matched the local save. The save contained earned access to Kerry’s house and the apartment controller waiting for entry. [Crash and save findings](findings.json)

At the last recorded position, V was 30.51 metres from the stash, inside the controller’s 32-metre entry range and 16.82 metres outside the mirror trigger. The crash occurred in the game’s job scheduler while it was updating UI animations. Two November 20 driveway crashes reached the same instruction from entity animation updates. The new dump contains the private villa scene’s resource key. It does not establish which widget or object supplied the invalid state. [Crash findings](findings.json) · [Earlier driveway comparison](../kerry_driveway_20261120_01/REPORT.md)

## Villa entry change

Kerry’s post-Tower apartment scene still requested four props at startup. Two declarations pointed to a shower fixture and a coffee mug in Corpo Plaza. A guitar and its pick used a Corpo Plaza spawn marker, and the guitar had no item record. None of the 44 nodes in the private villa scene uses these props. The usable shower starts and stops water on Kerry’s own shower fixture.

The update disables acquisition at startup for those four props and preserves their saved IDs. The entry and exit controller, both seats, wardrobe, shower effects and Refreshed bonus retain their original connections. Both shower outcomes still skip the coughing-blood animation. The villa mirror remains a separate resource. The change removes unnecessary work at the point of entry. Its effect on the reported crash requires a gameplay retest. [Packed scene checks](verification.json)

## Verification

The provider scan located the villa scene, controller, mirror, original scene and both trigger sectors across 142 installed archives. An independent comparison of the packed scene found exactly ten changed prop settings. Restoring those settings reproduced the previous scene byte for byte. The other 1,779 archive resources matched their installed counterparts. The workspace tests covered installation, rollback after interruption, and recovery with an independently changed file. [Scene verification](verification.json) · [Rollback checks](rollback_fixtures.json)

## Installation and retest

With the game and launcher closed, the installer replaced the combined archive. Independent readback verified the installed villa scene, all 53 managed files and the rollback copy of the preceding archive. The 707 external mod files and 553 save files matched their pre-install hashes. [Installed manifest](installed_manifest.json)

The pending gameplay check is to load AutoSave-10 and walk from the front gate into the house along the same route before selecting an interaction.
