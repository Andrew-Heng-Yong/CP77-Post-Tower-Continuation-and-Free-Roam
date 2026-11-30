# When restored quests and gigs become visible

The installed build has an entry route for all **80 selected gigs and 80 selected side jobs**. The audit found a timing difference for **Voodoo Treasure** and a saved phone state worth checking for **Killing in the Name**. Registration, entry into a quest, and display of its pin or message are separate events. The 160-row index gives each job’s opening and its recorded state on AutoSave-10. [Quest-by-quest index](ENTRIES.md) · [Machine-readable index](all_entries.json)

## Findings that affect what V sees

| Job | Finding | What would establish the result in game |
| --- | --- | --- |
| **Voodoo Treasure** | Vanilla can post **Find the stash** remotely once V has Slider’s information. The restored wrapper waits for the stash door to load **and be closed** before starting that journal listener. A second issue occurs if the door opens or unloads between the one-time claim at node 4 and the recheck two ticks later. The failed recheck leads to terminal fault 91 with no retry. Both differences are present in the installed graph. | An otherwise eligible save with the information earned and the stash unopened can distinguish the remote objective from the later local interaction. AutoSave-10 has no positive information fact. A previously reported successful stash pickup establishes the reward route for that visit. [Vanilla and installed branches](expansion/REPORT.md) |
| **Killing in the Name** | AutoSave-10 records an inactive Bartmoss Collective contact above an active thread and five active messages. The saved quest owner is waiting for the last message to be read or visited. The phone list filters on active contacts. An installed repair can reactivate this particular contact during gameplay. Its remaining runtime checks cannot all be determined from the save. | After AutoSave-10 settles in free roam, check whether Messages shows **Bartmoss Collective** and whether its last message opens. The saved state alone does not establish a continuing phone failure. [Contact, message and entry evidence](sidejobs/REPORT.md) |

The Voodoo correction to evaluate is to arm the original information listener at its earned point, keep the door and loot checks on the physical stash branch, and let an interrupted claim retry before consuming the one-time reward. These changes would need fixtures for an already collected stash, an existing owner, door unload and reload. The present audit made no runtime change.

## Gigs

All 80 selected gig routes have an active map-marker action for their own point of interest and their expected input on the supplied quest phase. All 1,145 guarded journal and marker lookups resolved in the current journal providers. The audit checked 105 separate fixer map branches and 25 district tier branches. Thirteen gigs use their own parent marker. The two late Dogtown tier adaptations use the shared tier-three controller. The eight gigs handled by the newer controller family each request their own regional tier progression. [Gig results and native comparisons](gigs/REPORT.md) · [Tier conditions](gigs/tiers.json)

AutoSave-10 was taken in North Oak. Three Dogtown gigs have requests on that save, and their inner entry phases wait for the Dogtown content area to load. A pending request in North Oak does not establish a missing offer in Dogtown. District counters, story outcomes, previously claimed owners and legitimate saved progress can also determine which offer comes next.

For example, **Going Up or Down?** needs Heywood tier 3. Its fixer branch requires a district count of 10, and AutoSave-10 has 3. Three other gigs, including *Flying Drugs*, have native progress fields that protect an already-used encounter. Reissuing those gigs solely because their journal root is absent could duplicate an encounter or reward. [Per-gig save evidence](gigs/entries.json)

## Side jobs and delivery timing

All 69 selected base-game side jobs have a connected journal or child-objective path. Twelve of their 52 shared entry owners still contain conditional or downstream paths that could not be fully traced. All 11 selected expansion side jobs have a reachable player-facing action. Across six gig-dependent expansion jobs, nine prerequisite facts have a positive writer on the restored gig routes. Twenty-two expansion message or journal actions matched their vanilla node parameters. Calls and texts still compete for the game’s normal delivery slot. [Base-game entries](sidejobs/REPORT.md) · [Expansion entries](expansion/REPORT.md)

| Job | When to expect the opening |
| --- | --- |
| **New Person, Same Old Mistakes** | After the qualifying *Waiting for Dodger* outcome. The Dodger-dead branch includes a 32-game-hour timer and Bill’s message. AutoSave-10 has the outcome and an entered follow-up. Time elapsed on that timer is unknown. |
| **Go Your Own Way** | The Hasan, blueprint and persuasion outcomes in *Prototype in the Scraper* lead to a 3-day, 16-game-hour wait on the apartment route, then Hands’ message. |
| **The Show Must Go On** | The qualifying Ana biomonitor outcome in *Spy in the Jungle* leads to a 66-game-hour wait on Steven’s Night City route, then his invitation. |
| **Welcome to Paradise!** | The additional tour job requires Street Cred 15, a 21-game-hour wait and Aera’s call. The player previously heard the call after skipping more than 24 game hours. |

These waits start when the corresponding timer nodes run. Counting from the end of The Tower can give a different answer. Earlier in-game observations also cover the opening of *Space Oddity*, *Ezekiel Saw the Wheel*, *The Highwayman* and the repaired *KOLD MIRAGE* entry. Each observation applies to the reported visit. [Opening observations](../entry_gate_screen_20261115_01/REPORT.md) · [KOLD MIRAGE retest](../kold_mirage_gate_20261116_01/OBSERVATION_20261116.md)

## Save and policy coverage

The current R6.3 registry includes 160 of 227 reviewed titles. It excludes 52 and assigns 15 to separate activity, service or reward tracks. R6 included 158 titles. R6.2 added three side jobs, then R6.3 removed *The Prophet’s Song* from new admission. An older phase can still be registered to preserve a saved owner after fresh admission has closed. [Current selection](../../research/gig_restoration/lore_whitelist_current.json) · [Prophet’s Song exclusion](../../docs/whitelist_prophets_song_20261109.md)

| AutoSave-10 evidence | Gigs | Side jobs | Total |
| --- | ---: | ---: | ---: |
| Succeeded root in the current save | 15 | 32 | 47 |
| Failed root in the current save | 6 | 5 | 11 |
| No serialized root row | 59 | 43 | 102 |

The missing rows provide no current journal enum. They can coexist with an owner waiting on an encounter, timer or message. The pre-ending history file named by this save separately records 110 Inactive, 11 Active and 36 Succeeded roots among 157 titles on today’s list. The other three were added after that history catalogue was created. The later HS3 file includes all 160, agrees on the 157 shared root states, and carries the global-import flag on this save. The live controller also checks file readiness and selected history. [Save projection](save.json) · [History files and states](history_roots.json)

## Other restored content

The audit also indexed the registered controllers for **157 distinct NCPD scanner locations** and **17 cyberpsycho encounters**, alongside Regina’s reporting and reward branches, the courier, repeatable races and airdrops. The six scanner repair registrations address existing scanner locations. Repeatable races require *The Beast in Me* completion. NCART restores station service for an existing City Pass. These systems have different visibility and ownership rules from fresh journal jobs. The evidence covers their installed entry resources and saved registrations. Individual map rendering and encounter activation remain unobserved for most locations. [Activity inventories and matching donor bytes](checks.json) · [NCART and tour checks](expansion/REPORT.md)

The seven district fixer rewards and the Quartz Bandit vehicle reward remain separate earned outcomes. The six base-game fixer reward journals share the native `street_stories_new_fixer_loop` writer. The Dogtown reward has its own Mr. Hands loop. The audit matched all eight reward journals to current native writers. Delivery after the last qualifying gig remains unverified. [Current reward writers](reward_writers.json) · [Separate-track decisions](../../docs/whitelist_final_r6_catalogue.md)

## Installed evidence and limits

All 53 managed files matched the door-change installation manifest. Current archive reads matched all 1,780 combined members across 142 installed archives. There was no competing provider for a private `towercontinued` member. The latest ArchiveXL gameplay log records all 835 combined phases merging. Generated registration IDs were unique in the inspected EP1 parent across 61 installed XL files and the native parent. [Archive providers](providers.json) · [Registrations and log digest](registrations.json)

The shared pass decoded 703 quest-phase files containing 1,478 root and embedded graphs. It followed named inputs from 576 quest, gig and support registrations. All 455 distinct called phase resources outside that decoded set were found, and each named gameplay input checked was present in its current providers. Native cut-control signals were classified separately. The family audits provide the actual scene, action and prerequisite traces. Static reachability alone cannot establish when the engine streamed an actor, granted a content token, placed a phone call or rendered a pin. The audit read the game and save files without changing them. [Graph index](graph_index.json) · [Callee input readback](callee_inputs.json) · [Verification totals](checks.json)
