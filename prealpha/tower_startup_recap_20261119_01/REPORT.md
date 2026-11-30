# Post-Tower startup recap

The first save loaded after launching Cyberpunk 2077 can now show the full `yorinobu2.webp` Arasaka advertisement and play Stanley’s radio interview with Masao Adams from the Delamain cab ride. **Continue** and **Load Game** both use the selected save. Completing the first save load consumes the opportunity for that launch, including when the first save is pre-Tower. Opening the save menu or canceling a selection leaves the opportunity available.

## Presentation

The widget uses the same still for all three native recap stages. The archive contains four private resources under `towercontinued\ui\startup_recap`. The source image measures 1000 × 563. Its complete frame is resampled to 1024 × 576. Decoding the installed texture payload in the game’s display orientation reproduces every pixel of the resampled image. The original WebP SHA-256 is `227A30761D7ADCBE40756E1C104E5B1C94113441D4F4516925B8E622DC10F645`. [Media builder](media.py) · [Serialized media checks](verify.py)

Nine native voice events use the original line IDs, speaker names and start times from `q307_04_cabride.scene`. The last line ends at 70.275 seconds in the authored scene. The game supplies the localized recordings and its native loading and skip controls. All nine English recordings were checked in the installed voice archive. Playback, skip cleanup and pacing in other voice languages still need in-game verification. [Cue and resource verification](candidate_01/verification.json)

## Save selection

A small RED4ext companion reads the selected local slot’s saved FactsDB. It checks `PostTowerFreeRoamActive` and `q307_done` and declines an active q307. The file opens read-only and only the blocks containing the facts database are decompressed. A missing or unreadable slot uses the game’s normal recap. An application-lifetime service listens for the first restored gameplay session. The private recap ID is only supplied to the pregame menu’s loading request. [Menu hooks](StartupRecap.reds) · [Save reader](SavedFacts.hpp) · [RED4ext registration](Plugin.cpp)

| November 19 fixture | Reader result |
|---|---|
| ManualSave-32 | Arasaka recap |
| AutoSave-16 | Arasaka recap |
| AutoSave-13 | Vanilla recap |

A second reader, WolvenKit, independently confirmed the saved facts on all three slots. A truncated save was rejected. The full set of 149 registered REDscript inputs compiled. Compiled readback verified the manual-load wrapper, Continue route, mod-verification branch and session callback. The first-load choice, audio cutoff on early continue and a second load in the same running game still need a live playthrough. [Verification](candidate_01/verification.json)

## Installation

The closed-game installation replaced the combined archive, the existing loading-cover script and the existing TweakXL file. It also installed the recap reader and its license notices. All 1,772 previous archive members matched the predecessor, and the four new depot paths passed a collision check across 135 providers. Independent readback verified 51 core files, two companion files, 93 protected files and all 541 save files. Five workspace fixture runs exercised installation, interruption and file rollback. The three predecessor files are backed up. [Installed manifest](installed_manifest.json) · [Installation receipt](work/install_01/recovery/installed.json)

The source uses the existing WolvenKit 9.1 and RED4ext 2.5 toolchains and statically links LZ4 1.10.0 at `ebb370ca83af193212df4dcbadcc5d87bc0de2f0`. The source art is the workspace-root `yorinobu2.webp`. The input collector reads the stock UI templates, the expansion loading-screen record and the three local qualification fixtures. [Input collection](collect_inputs.ps1) · [Official RED4ext SDK](https://docs.red4ext.com/mod-developers) · [LZ4 source](https://github.com/lz4/lz4/tree/ebb370ca83af193212df4dcbadcc5d87bc0de2f0)
