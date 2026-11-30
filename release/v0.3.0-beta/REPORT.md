# Post Tower Continuation and Free Roam v0.3.0-beta

The 19 November 2026 beta has two local downloads. All players use the base mod. Virtual Atelier 1.6.4 users can also install the add-on to fix the NC Inquirer news page showing behind the shop. [Changelog](../../CHANGELOG.md)

| Download | Size | SHA-256 |
| --- | ---: | --- |
| [Base mod](../../dist/v0.3.0-beta/Post-Tower-Continuation-and-Free-Roam-v0.3.0-beta.zip) | 15,203,390 bytes | [9731F372145D3B934D652EB16B19706F799D60F07C8EDCBC161C019C611FBC9F](../../dist/v0.3.0-beta/Post-Tower-Continuation-and-Free-Roam-v0.3.0-beta.zip.sha256) |
| [Virtual Atelier compatibility](../../dist/v0.3.0-beta/Post-Tower-Virtual-Atelier-Compatibility-v0.3.0-beta.zip) | 1,906 bytes | [A6D8684C529EF627B1903F133699F936BDC6F32E3612C7AB5286500C5B2377A4](../../dist/v0.3.0-beta/Post-Tower-Virtual-Atelier-Compatibility-v0.3.0-beta.zip.sha256) |

## Installing the replacement

For the base, merge `archive`, `bin` and `r6` into the Cyberpunk 2077 game folder. Then copy the ZIP’s `readme/red4ext` into the same game folder for the first-load Arasaka recap. The base contains 53 runtime files. [Base installation guide](atelier_split_20261119_01/MANUAL_CLEANUP_INSTRUCTIONS.md)

For the Atelier add-on, merge its `bin` and `r6` into the game folder. Its two files live under their own `PTFR_VirtualAtelier` directories. Both a stock Atelier installation and a copy with the earlier manual edit use the same add-on. The locally installed game still uses the earlier correction. [Atelier installation and removal](atelier_split_20261119_01/ATELIER.md)

## Replacement verification

The base’s 57 ZIP entries and the add-on’s three entries passed CRC and byte checks. All 53 base runtime files matched the previous startup-recap build and the installed game. The 46 released REDscript files compiled with the 10 framework API sources independently of Atelier. Clean-install and upgrade fixtures verified that adding or removing the two optional scripts preserves every base and upstream file. [Package verification](../../dist/v0.3.0-beta/package-verification.json)

With stock and previously patched Atelier, the compiler accepted all 150 sources. Compiled readback confirmed the shop uses the full page and spawns once. Additional fixtures verified that the add-on stays inactive when Atelier is absent or when the Browser Extension module is declared. LuaJIT exercised hook registration, the successful draw and the fallback to Atelier. Opening the shop in-game with the separate add-on remains to be tested. [Add-on source and verification](atelier_split_20261119_01/verify_addon.py)

The combined archive has 1,776 resources. Its installed file, ZIP member and startup-recap verification all match SHA-256 `A557791C2E1A42691A6158F97DEBC7AC6FC65A60ACF07F7A4EA8DDEABF9D3BD2`. The installation manifest’s top-level archive summary predates the recap. Its per-file record identifies the installed archive. In-game first-load playback and skipping still need testing. [Installed manifest](../../prealpha/tower_startup_recap_20261119_01/installed_manifest.json) · [Recap verification](../../prealpha/tower_startup_recap_20261119_01/candidate_01/verification.json)

## The Prophet’s Song

AutoSave-16 and AutoSave-8 both held an active `mq026_prophet` discovery marker after The Tower. The saves still carried their pre-ending sermon facts. Neither recorded an active journal objective or a claim by either restoration route. Both restoration controllers in AutoSave-16 were waiting at their entry gates. AutoSave-6, saved during The Tower, held the same marker and falls outside the fix. [Exclusion decision](../../docs/whitelist_prophets_song_20261109.md)

The new check hides that discovery marker after the post-Tower handoff. It requires every quest journal entry to be inactive and both restoration routes to have zero issued, finished and fault receipts. Older saves with claimed restorations or active journal progress retain their marker state. The check writes only the named point of interest. The in-game retest for this script change is pending. [Marker check](prophet_marker.reds.inc)

## Earlier 0.3.0 build

The earlier 0.3.0 ZIP had 55 entries and included the Raymond Chandler Evening and Prophet marker fixes. The player confirmed that the paused confrontation resumed on re-entering El Coyote Cojo from AutoSave-2. Installing the marker fix then replaced one quest script. At that installation, readback verified 51 core files, 93 protected files, 523 save files and the rollback copy. [Raymond test](../../prealpha/raymond_bar_return_20261119_02/REPORT.md) · [Earlier installed manifest](installed_manifest.json) · [Recovery tests](../../dist/v0.3.0-beta/deployment_02/fixture_results.json)
