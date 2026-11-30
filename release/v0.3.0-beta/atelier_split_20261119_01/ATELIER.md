# Virtual Atelier compatibility for Post Tower Continuation and Free Roam

This add-on fixes the NC Inquirer news page showing behind the Atelier shop on an in-game computer. It applies to the built-in Atelier tab in **Virtual Atelier 1.6.4**. With Browser Extension installed, Atelier uses its own website and this add-on stays inactive.

## Install

1. Install the **0.3.0 beta base mod** and **Virtual Atelier 1.6.4**. The add-on uses the same Cyber Engine Tweaks and redscript frameworks as the base mod. [Virtual Atelier by Pacings and djkovrik](https://www.nexusmods.com/cyberpunk2077/mods/2987)
2. Close the game. Extract `Post-Tower-Virtual-Atelier-Compatibility-v0.3.0-beta.zip` into your **Cyberpunk 2077** game folder. Merge its `bin` and `r6` folders with the folders already there.
3. Start the game and open the Atelier tab on an in-game computer. The shop should fill the browser page. The Internet and Messages tabs should still open normally.

If you already applied the earlier manual edit to Atelier, you can keep it. The add-on draws the shop once in either case. Individual Atelier shops each use the same fix.

## Remove the add-on

With the game closed, remove these two files from the game folder.

- `bin/x64/plugins/cyber_engine_tweaks/mods/PTFR_VirtualAtelier/init.lua`
- `r6/scripts/PTFR_VirtualAtelier/VirtualAtelier.reds`

Virtual Atelier’s own files are separate. An earlier manual edit continues to apply until you restore your original Virtual Atelier file.
