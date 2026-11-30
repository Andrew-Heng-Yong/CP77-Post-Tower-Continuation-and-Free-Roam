# Install or update Post Tower Continuation and Free Roam — Beta 0.3.0

## Requirements and installation

Use Windows and Cyberpunk 2077 Patch 2.5 with Phantom Liberty. The tested stack uses
RED4ext 1.31.0, redscript 0.5.32, Cyber Engine Tweaks 1.38.0, Codeware 1.21.1,
ArchiveXL 1.28.7 and TweakXL 1.12.0. Install these frameworks separately.

Use both copy steps for a fresh install or an update, including an update from
the earlier 0.3.0 beta. If you have an older installation with obsolete files,
use the cleanup steps below first.

1. Close the game and launcher. Extract the ZIP and open your Cyberpunk 2077 game folder.
2. Copy the extracted `archive`, `bin` and `r6` folders into the game folder.
   Merge folders and choose **Replace the files in the destination**.
3. Open the extracted `readme` folder and copy its **`red4ext`** folder into the
   same game folder. The loading recap needs
   `Cyberpunk 2077/red4ext/plugins/PTFR_StartupRecap/PTFR_StartupRecap.dll`
   with `LICENSES.txt` beside it.
4. If you use Virtual Atelier 1.6.4, also download
   `Post-Tower-Virtual-Atelier-Compatibility-v0.3.0-beta.zip` and merge its
   `bin` and `r6` folders into the same game folder. Players without Atelier
   can skip this step.

Install before your first run of The Tower so the mod can capture pre-ending history.

## Remove the old files

1. Close Cyberpunk 2077 and its launcher. Open the actual game folder, the one
   containing `archive`, `bin` and `r6`.
2. Open `OBSOLETE_FILES.json` from this `readme` folder. Each `path` is relative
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

## Future updates

Use the installation steps shipped with each update. The initial obsolete-file
cleanup normally only needs doing once. Check the add-on's supported version
when updating Virtual Atelier.
