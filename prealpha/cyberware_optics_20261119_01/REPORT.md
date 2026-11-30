# Post-Tower cyberware setup and optical zoom

The 19 November post-credits run stalled at 5 of 12 checks. CET reported 17 installed cyberware instances and zero pending removals. The setup screen displayed 328 while sizing a temporary array. The updated status method stores the returned list before counting it. The arms and hands handoff had already finished.

The refusal came from the stock Tier 5 Advanced Reflex Recorder, Advanced Detector Rush and Basic Kiroshi Optics in `EndGameSave-126`. Their records share package `0x1E1C8050F0`, which adds a headshot damage modifier. The older full-function rule for Basic Kiroshi prevented the mod from suppressing the shared effect. That held the refund check open. [Installed correction](installed_manifest.json)

The new rule suppresses normal equip and part effects and variant bonuses for all fitted optics, including Basic Kiroshi and optics added through the game's Eyes cyberware slot. Native camera code uses `CanUseZoom` and `KiroshiMaxZoomLevel`. Focus Mode also requires `HasCybereye`, so the patch supplies those three stats. The optics' bounty access, highlights, camera detection bonuses and headshot modifiers are suppressed by the equipment treatment. [Optics implementation](optics.reds.inc)

The patch reads zoom from the optic and its equipped parts. For several equipped optics it uses the highest cap so the values do not stack. Records that supply no native cap use the stock entry-level 2× zoom. The stock 5× Basic Kiroshi, Combined and Piercing records all supply their cap through their equip packages. Removing an optic recalculates zoom, and equipment restore and No Nerf clear the temporary modifiers. Effects supplied outside the equipment system by third-party scripts still need individual gameplay verification.

## Verification

The update replaced the single R1 script on the installed 0.3.0 beta. REDscript compiled against all 149 registered sources. Both recovery fixtures passed. Independent readback verified 51 Core files, 93 protected files, all 529 save files, the rollback copy, and the separately saved AutoSave-13 deployment backup. Live completion of the handoff and an optics zoom check are pending. [Candidate manifest](candidate_01/core_manifest.json) · [Recovery results](work/install_01/fixture_results.json)
