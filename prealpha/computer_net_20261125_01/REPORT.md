# Keystone Home after The Tower

At V's H10 apartment, the player reported that clicking the Keystone home icon returned to NC Inquirer. The screenshot shows the newspaper at the shared home address, `NETdir://ncity.pub`. AutoSave-8 records the first article as read and still has that article active as Home. All eight destination pages on the original 2079 directory are active in this save. The directory itself has no serialized state row and its resource starts inactive. [Saved page states and destinations](verification.json)

## What the game normally does

The original epilogue uses two pages at the same address. It first activates the newspaper. Rendering that page sets `q307_nc_inquirer_accessed`. The native quest waits for this value to become positive, deactivates the introductory article and activates the 2079 directory. The screenshot, user observation and save agree on the visible consequence of the missed switch. Its exact timing and cause remain unknown.

The 2079 directory links to NC Inquirer, Militech, Eurodyne, the Bartmoss Collective, Zetatech, Arasaka, Delamain and the mayor's office. Each icon and its text point to the same authored address. NC Inquirer's own news address is distinct from Keystone Home. [Current resource providers and verified links](verification.json)

## The fix

The browser first runs its normal page lookup. When completed Tower free roam is ready and the player has viewed the first article, an exact match for the introductory newspaper at the Keystone home address returns the original 2079 directory. Opening Net and clicking Home both use this lookup. A direct newspaper link opens the newspaper. A computer with a custom home address uses its normal page. This change to page selection reads the existing page definitions and the read flag. [Page lookup](browser.reds) · [Post-Tower and read conditions](directory_gate.reds)

## Verification

The script compiled with the 165 registered sources from the current game installation. Compiled readback confirmed the normal lookup, identity check, read condition, direct-link behavior, missing-page fallback, existing apartment purchase handling and Atelier rendering hook. Forty-three offline cases covered AutoSave-8, an in-ending save, the first read, a modeled reload, the eight links and custom home addresses. Three installation fixtures covered ordinary recovery, interrupted replacement and independent target changes. The player has reproduced the original issue. Rendering and clicking the corrected directory still need an in-game observation. [Offline verification](verification.json) · [Recovery checks](rollback_fixtures.json)

The closed-game installation replaced one consolidated REDscript file and retained the previous file for rollback. All 53 managed files matched the candidate. The preservation checks covered 828 external files and all 553 save files, including the current framework versions and the reviewed Virtual Atelier integration. [Installed manifest and rollback copy](installed_manifest.json)
