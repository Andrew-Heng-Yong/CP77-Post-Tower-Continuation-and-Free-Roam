# Phantom Liberty job starts, Welcome to Paradise and NCART

All eleven selected Phantom Liberty side jobs have an installed, registered entry with a path to a player-facing action. Twenty-two opening message or journal actions matched the stock node parameters on a reachable activation socket. Six of the jobs depend on restored gigs. Those gig graphs have reachable positive writers for all nine prerequisite facts checked. There is one confirmed change to **when** an objective can appear, and a separate missed-claim risk on the same job. [Per-job paths, writer nodes, prerequisites and archive hashes](entries.json)

## Voodoo Treasure

The original stash quest starts two listeners in parallel. One waits for V to load and open the door. The other can post **Find the stash** anywhere once V has earned Slider’s information. The restored entry waits for the door to be **both loaded and closed** before it starts either listener. An otherwise eligible player who already has the information can therefore have to approach the stash before seeing the objective. AutoSave-10 does not establish that case. A quest already active before The Tower falls under the separate unfinished-quest policy. [Stock and installed gate evidence](entries.json)

A second difference concerns the one-time claim. If the door opens or unloads after the wrapper records its claim at node 4 and before the recheck two ticks later at node 90, the graph records a terminal fault at node 91. The path has no retry from there. This is a reproducible control-flow case. An in-game occurrence of that exact sequence is unverified. In a previous playtest the player successfully claimed the closed stash, took the Rook, money and shard, and observed completion. World streaming and remote objective timing are separate checks. [Successful reward route](../../voodoo_treasure_20261106_01/NOV06_RESTORED_PASS.md)

## Entry coverage

| Job | What the installed entry waits for or presents |
| --- | --- |
| Addicted to Chaos | The restored Jason Foreman gig can record the acquired dog tag. The original world-story gate waits for that receipt. Its body activates the garage objective and preserves the code and loot interactions. |
| Corpo of the Month | Treating Symptoms can set `wst_ep1_02_active`. The restored world-story gate waits for the positive fact. The original contact and reward-pickup branch retains the content token and the Corpo dialogue variant. |
| Go Your Own Way | The Hasan outcome, blueprint disposition and Mr. Hands persuasion have writers in Prototype in the Scraper. The apartment route retains its **3 days and 16 game hours** wait, native token and Hands message. |
| Moving Heat | The independent fresh path preserves the q305-complete **or** q306-complete test and the native token. Parent node 115.Out1 calls node 2.In1. Its external message phase starts at 9.In1 and activates Ashley’s first message at node 0. The route index also tried an empty inline graph on the same node. The authored external input resolves. AutoSave-10 records this quest as Failed, which excludes a fresh start. |
| New Person, Same Old Mistakes | Waiting for Dodger can supply the finish and Dodger-dead facts. The invitation path includes **32 game hours**, the Dodger outcome, a content token and Bill’s message. AutoSave-10 has both positive gig facts and the issued and entered Bill wrapper. Its root journal has no serialized row. Those facts do not establish that the delay expired or the message arrived. |
| No Easy Way Out | The fresh route retains the first Dogtown gig tier. Coach Fred’s opening message has native variants based on V’s boxing history. The corresponding read-message and find-Aaron actions are connected. AutoSave-10 records the job as Succeeded. |
| One Way or Another | Roads to Redemption can set `wst_ep1_09_active`. The restored world-story gate requires exactly one, and the Nele message and read-message objective have reachable inputs. The later three-hour delay belongs to the body and supplies no universal deadline for receiving the introduction. |
| Shot by Both Sides | The first Dogtown gig tier and Hands/story branches feed the original hook. It has a reachable Hands briefing and read-message objective. Four downstream scene-prefetch calls concern the apartment, bunker, lab and outcome scenes. AutoSave-10 records the job as Succeeded. |
| The Show Must Go On | The invitation can follow the original Spy in the Jungle cleanup when that gig is played after The Tower, or an independently qualified earlier completion. The Night City branch checks the Ana biomonitor outcome, waits **66 game hours**, then goes through the content token and Steven invitation. The independent wrapper excludes the restored predecessor’s ownership. |
| This Corrosion | The haunted-tech breadcrumb and the earned weapon or deck recipe govern entry. Yoko’s known and unknown contact presentations connect to the original message and read-message actions. AutoSave-10 has a positive breadcrumb and a claimed wrapper. Neither recipe has a positive serialized fact in the inspected evidence. |
| Voodoo Treasure | The original objective and reward routes exist. The extra local-door gate and post-claim recheck change when they can start, as detailed above. |

The 32-, 66- and 88-hour waits start when their native timer nodes execute. Story branches, tokens, location checks and ordinary phone scheduling can delay presentation further. The saved journal enum and the registration of an owner cannot establish a delivery time.

## Additional entries

**Welcome to Paradise!** retains the earned Street Cred 15 threshold, the original 21-game-hour wait, scheduler and Aera call. A newly qualified entry starts the wait again after The Tower. All fourteen private phase and scene files matched the installed tour build and 39 native provider records were rebound. The player previously reported receiving Aera’s call after skipping more than 24 game hours. [Tour evidence](../../welcome_to_paradise_20261118_01/REPORT.md) · [Gameplay observation](../../../docs/knowledge/current-state.md)

**NCART** is a metro service. Its post-Tower listener requires an existing City Pass and idle service, then watches the native station areas. It does not issue the introductory pass again. All four private phase and scene files matched the installed metro build and 25 native provider records were rebound. The player previously reported successful metro use. [Station and pass evidence](../../ncart_post_tower_20261118_01/REPORT.md) · [Gameplay observation](../../../docs/knowledge/current-state.md)

## Verification scope

The audit read 142 current archive indexes and hashed 274 matching resources. One additional legacy lookup for `q307_cleanup.questphase` had no provider. It was an optional Paradise investigation query outside the eleven entry closures. The eleven primary paths and their six prerequisite gig paths match the indexed phase and scene hashes. Actual scene timing, scheduler contention, marker rendering and arbitrary saved owners remain in-game questions. No game or save files were changed.
