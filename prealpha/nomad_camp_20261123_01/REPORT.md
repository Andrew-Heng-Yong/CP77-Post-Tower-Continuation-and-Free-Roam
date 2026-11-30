# Relocated Aldecaldos camp repair

The player found the gunsmith and ripperdoc missing and residents idling at the relocated camp. Both shops were enabled. ManualSave-32 and AutoSave-13 had lost the original approach and shop-disable listeners for both vendors and the area listener for the residents’ workspots. ManualSave-31 from the same playthrough retained those listeners before The Tower. The original game ends their parent quest graph after the Tower journal succeeds. [Console observations, native owners and saved listeners](../../diagnostics/nomad_camp_20261123_01/REPORT.md)

## What the repair restores

The new quest phase waits for genuine post-Tower free roam and the completed relocation to an occupied camp. Each shop also requires its original enabled flag and the original camp combat check. It restores the shop’s world variants, waits the original second for the world to update, and activates that vendor’s `2nd_camp` entry when V comes within 80 metres of the shop marker. The original scene starts within 12 metres of the vendor. Going beyond 80 metres or losing eligibility releases the actor. The next eligible approach can start the shop again. Both original scenes still point to their own vendor records. [Packed graph and conditions](verification.json)

The camp area loads the original community prefab on entry and releases it on exit. Its occupied variant contains eight marked adult activity spots. Two exterior sectors also supply 70 ordinary adult spots and 12 child spots. The repair leaves residents on their existing schedules and gives the game control of individual spot selection. Bob keeps his separate *Fortunate Son* entry. The repair writes one private startup receipt and makes no changes to camp history, quest progress, vendor inventories or rewards. [Camp population and placement evidence](../../diagnostics/nomad_camp_20261123_01/findings.json)

## Offline verification

The packed archive preserved all 1,779 existing resources, including the Kerry villa changes, and added one private quest phase. All 142 installed archives were checked for its resource path. Across 61 ArchiveXL configuration files, its generated node ID 4842 was unique among 835 registrations in the expansion quest root and the five original nodes there. On both camp saves, the Tower journal was succeeded and all admission facts passed. ManualSave-31’s Tower journal was active and the repair stayed dormant. Condition fixtures covered departure, re-entry, shop closure, loss of camp eligibility and duplicate startup. The two-file installer passed complete recovery, interruption after each replacement and refusal to overwrite an unrelated edit. [Verification](verification.json) · [Recovery fixtures](rollback_fixtures.json)

ManualSave-32 places V 28.5 metres from the gunsmith marker and 28.1 metres from the ripperdoc marker, using the saved player position and the expansion world’s marker transforms. Both counters are within the native approach radius on load.

The first installation attempt restored the predecessor after its verifier treated a change in enumeration order as a change in resource providers. A comparison keyed by resource and archive matched all 193 original records and found exactly the intended addition. Additional fixtures rejected missing, duplicate and changed records. [Provider comparison](provider_comparison.json)

## Installation

On 23 November 2026, the installer replaced the combined archive and its ArchiveXL registration with the game and launcher closed. The installed archive and registration matched the tested package. The checks covered all 53 managed paths, 95 protected files, 707 external mod files and links, all 553 save files and both rollback copies. The first recovery record and the successful installation record are preserved separately. [Installed manifest](installed_manifest.json)

Vendor presence, opening each service menu and residents using the restored spots await an in-game visit. ManualSave-32 is already at the camp. A departure beyond both vendors’ 80-metre range and a return exercise their original release and re-entry paths.
