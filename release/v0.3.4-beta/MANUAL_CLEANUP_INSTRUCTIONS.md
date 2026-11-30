# Install Post Tower Continuation and Free Roam — Beta 0.3.4

## Requirements

1. Cyberpunk 2077 2.5 and Phantom Liberty
2. RED4ext 1.31.0
3. redscript 0.5.32
4. Cyber Engine Tweaks 1.38.0
5. TweakXL 1.12.0
6. Codeware 1.21.1
7. ArchiveXL 1.28.0

Install the frameworks separately. The packaging checks used RED4ext 1.31.1,
Codeware 1.21.4, ArchiveXL 1.28.11 and TweakXL 1.12.2. In-game testing of this
package on the minimum framework versions is pending.

## Installation

1. Close the game and launcher. Download and extract
   `Post-Tower-Continuation-and-Free-Roam-v0.3.4-beta.zip`.
2. If updating from an alpha version, complete the cleanup steps below.
3. Merge `archive`, `bin`, `r6` and `red4ext` into the Cyberpunk 2077 game
   folder. Choose **Replace** when prompted. This places the loading recap at
   `Cyberpunk 2077/red4ext/plugins/PTFR_StartupRecap/PTFR_StartupRecap.dll`.
4. If you use Virtual Atelier 1.6.4, download
   `Post-Tower-Virtual-Atelier-Compatibility-v1.2.zip` and merge its
   `bin` and `r6` folders into the game folder.
5. Test with a separate manual save.

Install before your first run of The Tower so the mod can capture pre-ending history.

## Computer Anywhere and Idle Anywhere

The base includes post-Tower H10 support for both mods. Players can use either,
both or neither. For portable computer access, install Deceptious’s Computer
Anywhere. For smoking, drinks and food, install Idle Anywhere. For either
integration, also install Deceptious Quest Core and Radial Menu Upgrade.
The combinations checked here use Computer Anywhere 2.2.1, Idle Anywhere
2.4.1 and Radial Menu Upgrade 1.3.1. [Computer Anywhere](https://www.nexusmods.com/cyberpunk2077/mods/12520) · [Idle Anywhere](https://www.nexusmods.com/cyberpunk2077/mods/8038) · [Deceptious Quest Core](https://www.nexusmods.com/cyberpunk2077/mods/7831) · [Radial Menu Upgrade](https://www.nexusmods.com/cyberpunk2077/mods/26764)

After The Tower, visit V’s restored H10 apartment and wait a moment. With
empty hands, hold **Alt**, hover over the bottom weapon-wheel slot, cycle with
**Q/E**, and left-click the action you want.

## Updating from an alpha version

1. Close Cyberpunk 2077 and its launcher. Open the actual game folder, the one
   containing `archive`, `bin`, `r6` and `red4ext`.
2. Open `OBSOLETE_FILES.json` from the base ZIP's `readme` folder. Each `path` is relative
   to your game folder. `accepted_sha256` lists the known hashes for that old
   file. The list covers 124 obsolete paths from recorded earlier builds.
   Your installation may contain fewer of them.
3. Open `FILES.json` too. Its 58 current Tower paths must stay available for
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
   both the game folder and the ZIP root.

For AI assistance instead, tell the AI to read
`readme/AI_CLEANUP_INSTRUCTIONS.md` and the two JSON manifests in this folder.
