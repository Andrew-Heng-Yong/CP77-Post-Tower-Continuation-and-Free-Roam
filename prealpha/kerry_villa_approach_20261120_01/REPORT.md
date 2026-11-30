# Kerry’s villa crash on approach, 20 November 2026

At 12:30:58 p.m. Toronto time, the game crashed as the player approached the villa gate from AutoSave‑1 with the 12:20 shard-case update installed. The new dump identifies a damaged reference in the game’s world-advertisement UI. Three crashes have now occurred at the edge of the same villa trigger. At 2:09 p.m. a reversible test was installed that moves the mod’s apartment scene startup closer to the four usable prompts. A visit on this build is pending. [Crash and candidate verification](verification.json) · [Installation receipt](installed_manifest.json)

## What failed

The last streaming observer was at `(211, 1074, 202)`, about 0.47 m inside the apartment boundary. The game reports whole-metre coordinates. The two earlier gate reports placed V approximately 1.4 m and 2 m from this position. All three contain the same save bytes. [Earlier gate measurements](../kerry_driveway_20261120_01/crash_readback.json) · [New measurement](verification.json)

The failing thread was updating `inkAdvertisementsLayer`. A world advertisement wrapper held a dispatch pointer one byte beyond the valid table used by its adjacent sibling. The sibling points to a world advertisement instance. The dump omits the underlying world instance for the failing wrapper, so the individual sign and the source of the damaged reference remain unknown. The 11:48 dump identified a shard-case attachment with a damaged reference in a different engine routine. The three sectors in the 12:20 repair contain zero advertisement nodes. A Windows System log query covering 9:30 a.m. through 12:32 p.m. returned zero WHEA, display-driver, graphics-kernel or memory-diagnostic events. [New dump and sector checks](verify.py) · [Earlier shard-case fault](../kerry_villa_stability_20261120_01/REPORT.md)

## Why test the gate

The 12:30 save has the mod’s villa entry wait registered at `1/64078/3`, node 3. That wait can start four apartment interactions as soon as V crosses the driveway boundary. Reading the installed providers confirmed both native routes to Kerry’s apartment scene, including the call through the installed replacement for `mq000.questphase`. The base-game villa route is present in saved quest history. Its gate wait and the separate vanilla bed route have no matching saved event registrations. [Installed quest routes](check_routes.ps1) · [Save inspection](read_owners.ps1)

The private apartment scene’s resource key appears in all three gate dumps, including four occurrences in the latest one. Its execution state at the time of the crash is unknown. On a preceding temporary build the player crossed the gate once with the private scene paused. Visits to the bathroom also succeeded with that scene enabled. These observations identify an entry condition worth isolating and leave the original memory damage unexplained. [Earlier gate comparison](../kerry_driveway_20261120_01/REPORT.md)

## What the test changes

The existing post‑Tower villa wait gains one additional condition. V must be within 32 m of either the villa’s scene stash or its wardrobe before the mod can start the apartment interactions. CDPR uses the same player-to-device distance condition for Kerry’s record-player switch. Both villa devices belong to the prefab already attached to the waiting phase and have a 50 m streaming distance. Either device can satisfy the new condition. [Source and packing](build.ps1)

| Position | Distance to stash | Distance to wardrobe |
| --- | ---: | ---: |
| AutoSave‑1 | 95.83 m | 103.07 m |
| 9:45 gate crash | 84.92 m | 92.78 m |
| 9:55 gate crash | 86.17 m | 94.08 m |
| 12:30 gate crash | 85.60 m | 93.34 m |
| Four usable prompts | 8.83–14.87 m | 0.27–18.95 m |

The positions come from the cooked world placements and the four choices transformed by the native scene marker. Both official providers place that marker at the same position and orientation. After an independent reader decoded the packed quest phase, removing the new condition yielded the entire original graph, including its saved node IDs, access rules, scene entry and exit path. The other 1,778 archive members matched the installed build byte for byte, including the four prompt definitions. [Geometry and graph checks](verification.json)

## Installation and gameplay status

Installation replaced the combined archive with the game and launcher closed. An independent readback of the installed file matched the tested archive’s SHA‑256 `B352CEF19095ABB484FF0BFA11C96DBCCA50F054B2DB62F6382356B04E1B73A2`. The six relevant resource providers passed verification across 137 archives. The other 52 managed files, 95 protected files, 136 files in external mod locations and all 553 save files passed their preservation checks. [Installation receipt](installed_manifest.json)

The verified rollback copy at `work/installation/baseline.archive` matches the 12:20 shard-case repair. Workspace fixtures covered normal rollback, automatic restoration after interrupted verification and refusal to replace unexpected bytes. [Rollback fixtures](rollback_fixtures.json) · [Predecessor installation](../kerry_villa_stability_20261120_01/installed_manifest.json)

The distinguishing observation is whether the crash recurs at the gate while the new condition is false, or only after V approaches the rooms and the apartment scene can start. A successful crossing by itself cannot establish the cause of an intermittent crash.
