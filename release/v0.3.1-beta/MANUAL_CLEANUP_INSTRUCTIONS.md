# Install Post Tower Continuation and Free Roam — Beta 0.3.1

## Requirements

1. Cyberpunk 2077 2.5 and Phantom Liberty
2. RED4ext 1.31.0
3. redscript 0.5.32
4. Cyber Engine Tweaks 1.38.0
5. TweakXL 1.12.0
6. Codeware 1.21.1
7. ArchiveXL 1.28.0

Install the frameworks separately. This beta was verified with ArchiveXL 1.28.7.
The declared 1.28.0 requirement still needs an independent test with this build.

## Installation

1. Close the game and launcher. Download and extract
   `Post-Tower-Continuation-and-Free-Roam-v0.3.1-beta.zip`.
2. If updating from an alpha version, complete the cleanup steps below.
3. Merge `archive`, `bin` and `r6` into the Cyberpunk 2077 game folder.
   Choose **Replace** when prompted.
4. Copy `readme/red4ext` into the game folder. The loading recap needs
   `Cyberpunk 2077/red4ext/plugins/PTFR_StartupRecap/PTFR_StartupRecap.dll`
   with `LICENSES.txt` beside it.
5. If you use Virtual Atelier 1.6.4, download
   `Post-Tower-Virtual-Atelier-Compatibility-v1.0.zip` and merge its
   `bin` and `r6` folders into the game folder.
6. Test with a separate manual save.

Install before your first run of The Tower so the mod can capture pre-ending history.

## Updating from an alpha version

1. Close Cyberpunk 2077 and its launcher. Open the actual game folder, the one
   containing `archive`, `bin` and `r6`.
2. Open `OBSOLETE_FILES.json` from the base ZIP's `readme` folder. Each `path` is relative
   to your game folder. `accepted_sha256` lists the known hashes for that old
   file. The list covers 124 obsolete paths from recorded earlier builds.
   Your installation may contain fewer of them.
3. Open `FILES.json` too. Its 53 current Tower paths must stay available for
   replacement by the beta. Do not delete these paths as obsolete files.
4. For each obsolete path that exists in your game folder, check its SHA-256.
   You can use PowerShell for one file at a time:

   ```powershell
   Get-FileHash -LiteralPath 'C:\your game folder\path from OBSOLETE_FILES.json' -Algorithm SHA256
   ```

5. If the hash matches an accepted hash for that exact path, delete that file
   in File Explorer. If it is missing, skip it. If its hash differs, leave it
   alone and ask for help identifying it. Do not identify files by name prefix
   alone, and do not delete whole directories.
6. Preserve saved games, frameworks, other mods, settings, caches, quest-history
   JSON and CET user data. Create no backup copies or old-release archives.
7. Follow the installation steps above. In `FILES.json`, `path` is relative to
   the game folder. The two recap files also have a `zip_path` giving their
   location inside the download.

For AI assistance instead, tell the AI to read
`readme/AI_CLEANUP_INSTRUCTIONS.md` and the two JSON manifests in this folder.

