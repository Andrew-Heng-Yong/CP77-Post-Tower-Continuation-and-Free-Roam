# Post Tower Continuation and Free Roam v0.3.1-beta

The current local beta uses two download versions. The base mod is **v0.3.1-beta**. The optional Virtual Atelier compatibility add-on is **v1.0** for Virtual Atelier 1.6.4.

| Download | Size | SHA-256 |
| --- | ---: | --- |
| [Base mod](../../dist/v0.3.1-beta/Post-Tower-Continuation-and-Free-Roam-v0.3.1-beta.zip) | 15,203,176 bytes | [8F53950B1B1564900814811A863DF0DD363E5496F893A9DF6FB8CC085CB2319F](../../dist/v0.3.1-beta/Post-Tower-Continuation-and-Free-Roam-v0.3.1-beta.zip.sha256) |
| [Virtual Atelier compatibility v1.0](../../dist/v0.3.1-beta/Post-Tower-Virtual-Atelier-Compatibility-v1.0.zip) | 1,897 bytes | [D9FB1F2CCCA72BDF678F5DADE3E86F92F038393D19FCAAD18AEBCDD3C3A7177D](../../dist/v0.3.1-beta/Post-Tower-Virtual-Atelier-Compatibility-v1.0.zip.sha256) |

The base ZIP has 57 entries, including 53 installed files. Its four top-level folders remain `archive`, `bin`, `r6` and `readme`. The add-on has three entries, including two installed scripts. All 55 runtime files match the preceding 0.3.0 distribution byte for byte. Both new ZIPs passed CRC, member and manifest checks. [Release verification](../../dist/v0.3.1-beta/package-verification.json) · [Previous qualification](../v0.3.0-beta/REPORT.md)

The previous qualification compiled the 46 base REDscript files with the 10 required framework sources. It also compiled the optional add-on with stock and previously corrected Atelier. This version update changes packaging text and filenames. In-game checks for the first-load recap and the separate Atelier add-on remain open.

The [base installation guide](MANUAL_CLEANUP_INSTRUCTIONS.md) lists the required frameworks and the alpha upgrade cleanup procedure. ArchiveXL 1.28.0 is the requested requirement. The packaged runtime was verified with ArchiveXL 1.28.7, and 1.28.0 has not been tested independently against this build. The [add-on guide](ATELIER.md) covers installing and removing the separate compatibility files.

The local game was already running the same 53 base runtime files before these ZIPs were renamed. Packaging wrote no game or save files. The old 0.3.0 release artifacts remain in their historical directory. [Installed runtime manifest](../../prealpha/tower_startup_recap_20261119_01/installed_manifest.json)
