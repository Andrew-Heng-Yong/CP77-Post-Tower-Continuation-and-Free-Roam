# Kerry’s villa crash while walking

On 20 November 2026 the player reported that Shower and Mirror both worked. The game subsequently crashed while V was walking or standing elsewhere in the villa. At 12:20 p.m. Toronto time, a verified update moved the distance at which the game can unload each of the villa’s 18 shard cases beyond the mapped apartment area. The installed combined archive has SHA-256 `ED02C104FB1F2164D0358EB70BC1BB1B12C5E0E9792492C7F51D0584743C16DF`. A visit on this build is still pending. [Installed manifest](installed_manifest.json)

## Crash evidence

The 11:48:11 report contains the same AutoSave‑1 as the earlier villa reports. On the failing game thread, a single-item container was being removed from the world. Its persistent world ID `0x79c3d86f973f67f7`, position and item record all identify one placement of Kerry’s *Negative Review* shard. Two villa cases contain that item. The world ID identifies the one at `(164.381, 1061.792, 207.500)`, in sector `exterior_2_16_3_0`. [Dump and placement readback](verification.json)

The engine failed while releasing the second of six attachments on the case’s root component. That attachment’s dispatch pointer was four bytes past the valid table used by its sibling. V’s last recorded position was about 51 metres from the case, close to its 50-metre streaming distance. The dump establishes which object failed during removal. The distance makes ordinary streaming a likely reason for removal. What damaged the attachment, and whether leaving the area can trigger the same failure, remain open. [Readback implementation](verify.py)

The preceding driveway failures and the 11:09 facial-animation failure occurred at different game offsets. The earlier installation corrected the driveway scene’s dangling references. The earlier bathroom report identified an Ash broadcast during the lookup and left the source of the invalid animation entry unresolved. The player’s subsequent successful use of both bathroom interactions is a separate observation. [Driveway and scene repair](../kerry_villa_scene_20261120_01/REPORT.md) · [Shower and mirror investigation](../kerry_villa_shower_20261120_01/REPORT.md)

## Scope of the change

The search covered 2,984 candidate resource paths and 3,454 archive entries from the installed world data and consolidated mod. Each selected case has a persistent ID linked to Kerry’s original villa loot prefab. This identifies 18 placements across three exterior sectors, including the three quest-dependent note alternatives. The eight case appearances used here each contain six authored transform bindings. Every parent name resolves and every chain terminates. The native entity template and appearance each have a single installed provider. [World inventory and selection](prepare.py) · [Verified placement IDs](verification.json)

Each placement receives one four-byte `streamingDistance` edit. The new distances cover the ten corners of the villa area at both floor and ceiling height, plus at least two metres. The changes apply to pre-Tower and post-Tower saves because these are world placements. The original conditions still govern whether a case appears and which item it holds. [Packed sector and geometry checks](verification.json)

| World sector | Villa cases | Original distance | Installed distances |
| --- | ---: | ---: | ---: |
| `exterior_1_17_3_0` | 3 | 50 m | 110–115 m |
| `exterior_2_16_3_0` | 9 | 50 m | 90–130 m, including 110 m for the case in the dump |
| `exterior_2_17_3_0` | 6 | 50 m | 90–120 m |

## Verification and recovery

Independent readback compared the three packed sectors against their expansion originals. All 1,883 placement records and the rest of each decoded sector matched after substituting the 18 distances. The other serialized buffers matched byte for byte. All 1,776 members of the preceding mod archive, including its apartment controller and the shower and mirror scenes, survived byte for byte. The three sector overrides bring the installed archive to 1,779 members. [Packed verification](verification.json)

With the game and launcher closed, installation replaced `archive/pc/mod/zzzz_PTFR_Combined.archive`. A scan of all 137 installed archives found the expected base-game, expansion and mod providers for each edited sector. The other 52 managed files, 95 protected files, 136 files in external mod locations and all 553 save files passed their preservation checks. An independent hash of the live archive matched the tested build. [Installation receipt](installed_manifest.json)

Recovery fixtures exercised installation and restoration, an interrupted verification and refusal to overwrite an unexpected archive. The verified local copy of the previous scene-repair build is `work/installation/baseline.archive`, SHA-256 `4C1F5055345F6B0F5E69AA01AEE45039E89D8B161B8D43C31045CCA7115D10CB`. The remaining gameplay check is walking through the area of the crash and leaving the grounds. [Rollback fixtures](rollback_fixtures.json)
