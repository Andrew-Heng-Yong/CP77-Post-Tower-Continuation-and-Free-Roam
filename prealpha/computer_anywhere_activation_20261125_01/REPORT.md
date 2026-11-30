# Computer Anywhere activation at H10

On 25 November the player cycled to the computer in the radial menu and saw **Computer Anywhere Required**. Leaving V’s H10 apartment and walking back inside after installing both downloads gave the same result. The session log loaded Computer Anywhere, Radial Menu Upgrade and Deceptious Quest Core. Both new REDscripts compiled. The computer tile uses the value of `deceptious_quest_23` to choose this label. A registered computer uses a distinct icon even while use is temporarily blocked.

## Original entry

The installed Quest Core starts its computer slot from the original H10 apartment quest. The Tower ends that quest’s parent. The slot also waits for `#deceptious_qc_23`, while the Computer Anywhere world sector supplies `#AnywhereComp_tr`. AutoSave-8 predates the Computer Anywhere installation. It records the succeeded Tower journal, paid H10 access and a zero computer registration. The save caches the old slot’s path. The saved event table has two other Quest Core entries and has no registration for the original H10 entry waits, the computer-slot wait or its running child. This is a bounded observation of the saved event table. [Save readback](work/saved.json)

## Optional patch

The add-on waits for genuine post-Tower free roam and a visit inside the owned H10 apartment. It uses the original apartment trigger, Quest Core’s apartment and incoming-call conditions, its one-second delay and the world triggers supplied by the two downloads. It checks eligibility again after the delay. An existing computer registration, pending reset, active use flag or positive original activation trigger gives the author’s controller priority.

The add-on records its own claim and calls a private copy of the installed tablet controller. The packed controller preserves the author’s graph, scene paths, registration, radial and legacy use branches, and cleanup. The only change in that resource is omission of the unrelated `#loc_arasaka_tower` world prefab. The controller and both referenced scenes have no reference to that location in their logic. The two scenes continue to come from Computer Anywhere. A confirmed child exit allows the author’s reset to be followed by another visit to H10. [Graph readback and admission fixtures](verification.json)

The two-file package passed 23 offline activation and lifecycle cases, including the reported save, an in-ending control, temporary loss of eligibility, duplicate entry and reset. Both new resource paths were free. The ArchiveXL registration had a unique ID among 836 expansion-root registrations and five native nodes. Five installation fixtures covered recovery and independent changes to the destination. [Recovery fixtures](rollback_fixtures.json)

The game-closed installation added the compatibility archive and its ArchiveXL registration. Readback verified both installed resources and the registration. All 53 Tower files, 836 external files and links, and 553 save files matched their pre-install hashes or recorded link targets. The restored H10 interior reference falls inside both downloaded trigger areas in their world placements. [Installation receipt](installed.json)

The first in-game check on the patched installation is to enter H10, wait a moment, then select the computer from the bottom of the weapon wheel while standing still with empty hands.
