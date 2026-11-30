# Equipment-dependent perk refunds during Tower setup

Staged on 19 November 2026 for the 0.3.0 beta, over the installed zoom-only optics correction. This candidate builds on the staged technical setup log and autosave suppression. [Optics baseline](../cyberware_optics_20261119_01/installed_manifest.json) · [Autosave suppression](../tower_setup_autosave_20261119_01/REPORT.md) · [Technical setup log](../tower_setup_debug_log_20261119_01/REPORT.md)

| Loadout | What happens during the refund |
| --- | --- |
| **License to Chrome** with an occupied third Skeleton slot | When selling rank 3 would close that slot, setup moves its exact implant to inventory. Implants in the two permanent Skeleton slots stay fitted. |
| **Ambidextrous** with an occupied second Hands slot | The initial cyberware pass suppresses the implant in place. Once the refund can proceed, the slot is cleared. A cosmetic tattoo can move into an empty permanent first Hands slot if the game allows the refit. Otherwise it stays in inventory. |
| **Built Different** with a fitted Cellular Adapter | The adapter stays fitted and disabled. Setup can finish. The perk and any prerequisite ranks that depend on keeping it remain purchased until V removes the adapter and the game permits the sale. |
| **Edgerunner**, **Renaissance Punk**, or **All Things Cyber** with insufficient spare capacity | Setup can finish with the affected ranks pending. The mod leaves the loadout fitted and retries the refund during safe free roam. |

The slot check reads the perk and required rank from V’s actual equipment layout. A locked item waits. A permanent or independently unlocked slot stays fitted during refund processing. The existing Tower policy still handles ordinary Arms and Hands cyberware during the initial handoff. That pass now retries a verified, unchanged native refusal after ten seconds of simulation time. It checks the item instance, quantity and attachment identities before allowing another attempt. [Cyberware handoff](source/PTFR_RestrictionsR1.reds) · [Slot checks and refund handling](source/PTFR_RestrictionsR3.reds)

The save records outstanding ranks. While a refund is pending, the perk stays purchased, its inherent bonuses may still apply, and its point remains spent. A successful sale must remove one rank and credit exactly one point. The mod preserves completed refunds across reloads. A conservation failure or an unrecognised sale refusal stops the transaction for inspection. [Sale hooks](source/PTFR_RestrictionsR2.reds) · [Original equipment audit](../setup_equipment_audit_20261119_01/REPORT.md)

## Verification

The game compiler accepted all 149 registered REDscript sources with the staged replacements. Seventeen offline fixture groups exercised the production refund and handoff logic against simulated game equipment and progression. The cases included both perk slots, changed slot layouts, permanent and locked items, all three capacity refusals, legacy unfinished journals, save and reload, missing point credit, and a failed parts readback. The six previously inspected saves lacked the failing stock combinations. Gameplay verification with an affected loadout remains pending. [Regression fixtures](test_refunds.mjs) · [Prior save findings](../setup_equipment_audit_20261119_01/results.json)

Independent readback verified the membership and SHA-256 of all 51 staged files and the 51 installed Core files. Only the three restriction scripts differ from the staged predecessor. The candidate manifest SHA-256 is `633D5CCDB4C5B1FEAE8B7A50446AD0E5F882AAED7E7E37CC9EE75E1B2D91437B`. All staging writes stayed in the workspace. [Candidate manifest](candidate_01/core_manifest.json) · [Compile input inventory](work/stage_04/compile/assessment.json)

## Installation

Installed on 19 November 2026 with Cyberpunk 2077 and REDlauncher closed. The cumulative update replaced the CET entry point, the loading cover and the three restriction scripts. A separate readback verified all 51 Core files against the candidate, the 149 registered script inputs against the compiler proof, and each of the five predecessor files against its rollback copy. The installed manifest SHA-256 is `E84FE91030EA0592925A82EFB29B8008FED4B04BB8981F6BD970257A36FD2A0D`. [Installed manifest](installed_manifest.json) · [Install receipt](work/install_01/recovery/installed.json)

Hashes matched for all 93 protected files and all 529 save files, including AutoSave-13 and AutoSave-16. The 17 equipment fixture groups passed again. A complete fixture install and rollback plus an interruption after each of the five replacements restored the predecessor. The installed CET script passed a LuaJIT check for both initial autosave settings, normal and forced checkpoints, setup release and shutdown. The next in-game handoff will be the first live test of this build. [Recovery fixtures](work/install_01/fixture_results.json)
