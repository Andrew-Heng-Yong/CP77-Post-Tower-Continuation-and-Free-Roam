# v0.3.3 beta direct-merge package

The base ZIP now places the required startup-recap plugin in `red4ext` at the
ZIP root. Install by merging `archive`, `bin`, `r6` and `red4ext` into the
Cyberpunk 2077 game folder. `readme` contains exactly two Markdown guides,
`MANUAL_CLEANUP_INSTRUCTIONS.md` and `AI_CLEANUP_INSTRUCTIONS.md`, plus the
existing `FILES.json` and `OBSOLETE_FILES.json` cleanup data manifests. The
earlier v0.3.2 package is retained beside v0.3.3 in the same distribution
folder.

| Download | Size | SHA-256 |
| --- | ---: | --- |
| [Base mod v0.3.3](../../dist/0.3.2%20and%200.3.3/Post-Tower-Continuation-and-Free-Roam-v0.3.3-beta.zip) | 15,213,956 bytes | [B2ABCB9F0C40542B76A1690DD996EDA99EFA799C091A2D6D7ED6C540FA42B6B4](../../dist/0.3.2%20and%200.3.3/Post-Tower-Continuation-and-Free-Roam-v0.3.3-beta.zip.sha256) |
| [Earlier base mod v0.3.2](../../dist/0.3.2%20and%200.3.3/Post-Tower-Continuation-and-Free-Roam-v0.3.2-beta.zip) | 15,203,175 bytes | [1EA3153D147B85095EE2E728CF923E15FAAFB22531AC2CCE6BE20CA2B6D70F68](../../dist/0.3.2%20and%200.3.3/Post-Tower-Continuation-and-Free-Roam-v0.3.2-beta.zip.sha256) |
| [Virtual Atelier compatibility v1.2](../../dist/0.3.2%20and%200.3.3/Post-Tower-Virtual-Atelier-Compatibility-v1.2.zip) | 1,897 bytes | [631FBACAF5006D41D3B82420D45E737D912B7EC07FCA57410775ACECAFFE7FBB](../../dist/0.3.2%20and%200.3.3/Post-Tower-Virtual-Atelier-Compatibility-v1.2.zip.sha256) |

The two moved files are `PTFR_StartupRecap.dll` and its `LICENSES.txt`.
All 53 base runtime files and both Atelier add-on scripts remain byte-identical
to the preceding package. `FILES.json` now uses each installed path as its ZIP
path, including the two RED4ext files. The base ZIP has 57 entries; the add-on
has three and is byte-identical to v1.2's previous package.

The pinned-input build and an independent direct-extraction test passed: all
53 runtime files extract to their installed paths with unchanged bytes, every
member passes CRC, and no plugin file remains under `readme`. [Verification
record](../../dist/0.3.2%20and%200.3.3/package-verification-v0.3.3-beta.json) ·
[Extraction test](verify_layout.py) ·
[Installation guide](MANUAL_CLEANUP_INSTRUCTIONS.md) ·
[Builder](build_release.py)

This was packaging only. No game or save files were changed. The in-game recap
and separately packaged Atelier add-on still await gameplay verification.
