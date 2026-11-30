# Kerry’s front-gate crash, 20 November 2026

The player reproduced the crash on foot immediately inside the front gate after loading AutoSave‑1. The next attempt on the temporary diagnostic passed the previous crash point, according to the player. The diagnostic holds the mod’s private villa interaction scene at its existing entry condition. The animation or object responsible for the crash is still unknown. [Installation receipt](installed_test.json)

## Two runs on the original build

| Toronto time | Last streaming observer (rounded game coordinates) | Horizontal distance inside the apartment trigger | Horizontal distance to the mirror trigger |
| --- | --- | --- | --- |
| 09:45:46 | 210, 1073, 202 | 1.42 m | 73.04 m |
| 09:55:11 | 211, 1072, 202 | 0.37 m | 74.21 m |

Both reports contain the same AutoSave‑1 bytes. Its saved player position is 10.62 m outside the apartment trigger. The distances use the cooked polygon, scale, rotation and height from the installed world sectors. Rounding can affect the side assigned to a position that close to an edge. The separate Kerry spawn-reactivation area already contains the autosave position. The player’s report places the failure before any indoor interaction. [Crash and geometry readback](crash_readback.json)

Both dumps show the same access violation at game offset `0x6A4D20`, on the thread identified in each engine attachment as running `EntityAnimations/PreUpdateKick`. Both contain the private villa scene’s resource key and several of its animation or workspot keys together in game memory. The keys establish a resource association. The dumps leave the executing scene, faulty object and origin of the invalid memory unresolved. [First report](../../docs/kerry_house_entry_crash_20261120.md) · [Paired readback](crash_readback.json)

AutoSave‑1 records the completed Tower ending, Kerry’s earned friendship and the issued visitor scope. Its event manager contains the private apartment wait at path `1/64078/3`, node 3, and a separate mirror wait at `1/37504/2`, node 3. The apartment service-active fact is absent. Neither private scene key appears in the saved scene-instance header. The apartment wait tests whether V is inside the villa trigger, then sets the private service-active fact and starts `kerry_services.scene`. [Save readback](save_readback.json)

All 53 managed files matched the startup-recap baseline before installation. The installed private scene matches the earlier dense-actor repair. Scanning 137 archives found only official providers for the 13 directly referenced body animation sets and six workspots. Six duplicate workspot providers held identical bytes. Two English lip-sync depots referenced by both the private and original scenes had no exact archive-key hit. Four notable-point entries in the private scene refer to pruned graph nodes. Neither finding has been tied to the fault. [Provider and dependency evidence](crash_readback.json)

## Installed diagnostic

The test changes a single fact **read** at the existing apartment wait. Its AND condition now checks both `PTFRH1_Ready == 1` and `PTFRH1_Ready == 0`. This temporarily holds new visits before the service-active write and before the scene starts. The door, friendship, prefab registration, mirror and scene exit path retain their original definitions. The protected autosave is already at this wait. The serialized change occupies five bytes. A second WolvenKit version decoded the complete packed quest phase and verified that this was its only changed field. The other 1,775 archive members matched byte for byte. [Diagnostic readback](test_readback.json)

Three workspace fixtures passed for installation and restoration, interruption after file replacement, and refusal to overwrite unexpected archive bytes. Installation completed at 10:21 Toronto time after the player closed REDlauncher. Verification covered the other 52 managed files, 95 protected files, 136 files in external mod locations and 553 save files. The original archive is in `work/installation/baseline.archive`. Its verified SHA-256 is `A557791C2E1A42691A6158F97DEBC7AC6FC65A60ACF07F7A4EA8DDEABF9D3BD2`. The distributed beta still uses the original archive. [Rollback fixtures](rollback_fixtures.json) · [Installed archive and recovery record](installed_test.json)

After the installation, the player reported “no crash this time” on the requested driveway comparison. The last REDengine crash report at readback was still the 09:55:11 report. Two baseline failures and one successful attempt with only the entry wait held implicate the private apartment interaction path on this save. The player did not specify a final position or report using a furnishing. File restoration uses the matching archive backup and preserves the saves present at restoration time. [Guarded installation and restoration](manage_test.py)
