# Post-Tower apartment showers

The private shower scenes for Northside, Japantown, The Glen, Corpo Plaza and Kerry’s villa could still send cured V into the old coughing-blood sequence. The fix sends that outcome to the ordinary shower prompt in each home.

### What changed

In the installed scenes, choosing Shower starts the water, moves V into the shower and starts the ordinary hands-on-the-wall idle. After the `q101_done` check, one of the two weighted outcomes could enter scene section 175, which plays the cough, the bloody-hand idle and the wash-blood animation. Each private scene now sends the second output of selector 183 to the same ordinary prompt, node 193, as its first output. The destination ID is the only changed byte in each compiled scene.

Normal shower entries and either random outcome reach the ordinary prompt. Leaving plays the exit animation, breaks both water effects, stops the workspot and rearms the local Shower prompt. The original Refreshed bonus remains on the same choice. An interaction already executing section 175 can finish its existing cleanup. The fix takes effect on a new shower use. The four rental mirrors, the villa’s separate mirror, and the villa access and approach checks retain their installed behavior.

### Verification

The five actual apartment controllers call the modified scenes. The verification followed the scene entries through the shower animation and return prompt, tested both random outputs, and checked the cleanup and repeat-use paths. Both installed providers of the normal idle contain the same ordinary animation, and neither selects the bloody-hand idle. The same check identified the blood idle in its separate workspot. Packed readback confirmed that the other 1,775 archive members match the previous installation. Reversing each one-byte edit reproduced the original private scene byte for byte. [Shower verification](verification.json)

The workspace installation, interrupted installation and file rollback tests passed. A rollback refused an independently changed file. An in-game shower on this build has yet to be observed. [Recovery fixtures](rollback_fixtures.json)

### Installation

The closed-game installation replaced the combined archive. An independent readback verified all five installed shower scenes, the 53 managed files and the predecessor archive backup. All 707 external mod files and 553 save files matched their pre-install snapshots. [Installed manifest](installed_manifest.json)
