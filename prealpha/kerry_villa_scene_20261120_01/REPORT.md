# Kerry’s villa interaction scene

After two crashes at the driveway gate, the player reported one successful attempt with the private villa interaction scene held. That comparison implicates scene entry on AutoSave‑1. The engine dumps do not identify the exact object that failed. The temporary diagnostic and this repair are distinct builds. [Driveway test and observation](../kerry_driveway_20261120_01/REPORT.md)

## Scene repair

The original native scene has six start nodes. An earlier private edit retained one entry point and 44 playable nodes, but left all six IDs in the graph’s startup list. Five of those IDs refer to removed nodes. Four named interaction points and some debug records also refer to removed nodes. The repair filters these five tables by membership in the existing playable graph. It restores the normal earned-access controller byte for byte from the pre-test baseline. [Packed resource verification](verification.json)

| Scene table | Entries removed | Reason |
| --- | ---: | --- |
| Graph starts | 5 | The sole surviving entry starts at node 1. |
| Named interaction points | 4 | The named nodes no longer exist in the private scene. |
| Debug node records | 77 | Their corresponding graph nodes were removed. |
| Debug event records | 20 | Their originating nodes and events were removed. |
| Debug workspot records | 4 | Their originating nodes were removed. All nine workspot instances remain. |

## Verification

An independent reader decoded both resources from the packed archive. The complete scene matches its pre-test version after applying only the five table filters. Every node reference and surviving debug event reference resolves. All 44 playable nodes remain reachable from entry, and all four prompts retain their original choice conditions. Both sitting spots, the shower, the wardrobe, the outside watcher, the exit path, the actors, props and animation tables are intact. The saved visitor wait in AutoSave‑1 uses the same phase path and node ID. [Verification implementation](verify.py) · [Verification results](verification.json)

The local comparison covered 137 archives and all 1,776 consolidated members. Relative to the distributed baseline, only the villa scene differs. Relative to the temporary test, the scene and its entry controller differ. Three workspace fixtures verified replacement, restoration to the successful trial, recovery after an interrupted replacement and refusal to overwrite an unexpected archive. [Rollback fixtures](rollback_fixtures.json)

## Installation

The repair replaced the temporary diagnostic in the consolidated game archive at 10:59 a.m. Toronto time on 20 November, with the game and launcher closed. Reading the installed archives found a single provider for both the repaired scene and the original earned-access controller. Installation verified the other 52 managed files, 95 protected files, 136 files in external mod locations and all 553 save files. A verified rollback copy of the preceding diagnostic archive is stored in the workspace. [Installed manifest](installed_manifest.json)

The successful gate crossing was on the diagnostic build. A visit with the repaired interactions enabled remains the outstanding gameplay check.
