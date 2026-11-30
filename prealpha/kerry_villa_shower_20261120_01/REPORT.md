# Kerry’s villa shower crash and mirror flash

On 20 November 2026 the player reached Kerry’s bathroom with the repaired villa interactions enabled. The game crashed after they selected **Shower**, before they saw the animation. They also saw a flash lasting about a tenth of a second after pressing **Mirror**. It passed too quickly to identify the affected part of the screen. The prior repair is installed. This investigation read the report, save and installed assets without changing the game. [Installed repair](../kerry_villa_scene_20261120_01/REPORT.md) · [Evidence checks](verification.json)

## Shower

The 11:09:01 Toronto report contains the same AutoSave‑1 as the two driveway reports. Its last streaming observer was at `[137, 1094, 204]`, inside the villa near the bathroom. The new access violation occurred at game offset `0x257B06`. Both driveway reports stopped at `0x6A4D20` near the gate. Reaching the bathroom confirms a successful visit past the gate on the repaired build. [Driveway comparison](../kerry_driveway_20261120_01/REPORT.md) · [Current fault and resource hashes](verification.json)

The failing thread was looking up a facial animation on the female V paperdoll graph. Its request held one localization ID and the paired female and male lip-sync names. All three identify the first spoken line of Ash’s Growl FM “change” broadcast. The same three values occur together in the installed radio scene, and the names matched one line among 270,103 in the local dialogue index. The fifth entry in the animation-set list pointed into the game executable’s function table. The preceding entry identified an English V lip-sync set from a Heywood gig. The dump shows the invalid entry at lookup time. It does not capture who put it there or which entity was using the graph. [Exception and dialogue verification](verification.json) · [Readback implementation](verify.py)

The installed shower choice starts a body animation at scene time zero, then water effects and audio. The entire private villa scene has zero dialogue events. In a separate phase CDPR’s radio controller can queue Ash’s broadcast. The mod’s restored radio controller contains the same 35 Growl FM announcements, including this one with the same speaker, scene input and queue flags. The physical radio, Radioport, audible playback and active controller at the instant of the crash remain unidentified. The player could not tell which station was playing. [Installed broadcast and shower graphs](verification.json)

AutoSave‑1 has the radio-restoration receipt and the global radio-enable fact. It predates the bathroom visit. Its saved scene header contains no exact key for the Growl FM, villa service or mirror scene. The local `radioport_save_station` setting was off when inspected. The game consults the saved station on player attach only when that option is enabled. The live station cannot be reconstructed from the saved pocket-radio field. The installed English voice archives also lacked an exact entry at either the radio scene’s Ash lip-sync path or its usual localized equivalent. The expected content of the bad slot remains unknown.

For one comparison, load AutoSave‑1 and follow the same route with Radioport off. If a radio is already playing in the villa, turn it off before selecting Shower. Keeping the other interactions and mods the same makes a new dump comparable. A clean run would show that this attempt completed under those conditions. Background announcements can already be queued.

## Mirror

All 52 nodes of the installed private mirror scene were compared with CDPR’s current Kerry villa mirror from the game archives. The sole decoded field difference is an outside-area check at node 4409. The mod gives the existing trigger its full world path. The complete actor setup, prompt, animation, camera, mirror power and reflection visibility sequence match. [Provider and full-scene comparison](verification.json)

| Time from the start of the entrance animation | What the scene does |
| --- | --- |
| Before the animation | Selects the reflection actor for V’s body type, activates it and waits for it to spawn. |
| 0 ms | Starts the body animation tracks for V and the reflection actors. These are the only events scheduled in the first 100 ms. |
| 439 ms | Starts glance animations on the reflection tracks. |
| 500 ms | Switches on Kerry’s smart mirror. |
| 850 ms | Starts changing the player camera’s field of view. |
| About 1,500 ms | Shows the reflection plane after a one-second delay from mirror power-on. |

These times run from the start of the animation after the spawn wait. The player estimated the flash’s duration. Its exact onset is unknown. The scene has no authored flash event at entry. The same-session Immersive First Person log recorded several scene-camera handoffs at one-second timestamp precision, without naming the active mirror or recording rendered frames. The Windows System log had no events from Display, nvlddmkm, DxgKrnl or WHEA-Logger between 11:01:58 and 11:09:10 Toronto time. The crash attachment contains the earlier autosave screenshot. The cause and the part of the screen affected remain open. A short clip starting before the prompt, if the flash recurs, could distinguish a reflection-surface change from a full-screen or body artifact. [Entry timeline check](verify.py)
