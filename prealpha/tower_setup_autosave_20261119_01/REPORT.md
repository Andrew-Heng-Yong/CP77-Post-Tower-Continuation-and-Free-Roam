# Autosaves during Tower setup

The staged build pauses periodic autosaves when the post-Tower setup cover takes over. It discards pending autosave requests at entry and returns false to scripted normal and forced checkpoint requests during setup. It restores the prior runtime autosave setting when setup finishes or is cancelled, when the session unloads, and on CET shutdown. A completed free-roam save receives the normal background readiness checks without entering the autosave suppression window.

The Debug log records the autosave option readback, pending-request invalidation, and any blocked scripted request. The option is the game's live `SaveConfig/AutoSaveEnabled` value. The installed executable reads it during the periodic autosave timer update. CET 1.38.0 reads and changes the runtime option through `GameOptions`. [CET option implementation](https://github.com/maximegmd/CyberEngineTweaks/blob/v1.38.0/src/scripting/GameOptions.cpp)

## Verification

REDscript compiled against all 149 registered sources. A LuaJIT fixture exercised both scripted checkpoint methods before, during, and after setup. It covered completion, cancellation, session detach, shutdown, polling after session loss, a previously disabled option, an unavailable option, and a failed restore followed by retry.

The candidate contains 51 Core files. The two changed files are the loading-cover REDscript and the existing CET entry point. Source readback was verified and staging writes were confined to the workspace. The live test still needs to confirm that setup creates no autosave, including any direct engine checkpoint path, and that normal autosaving resumes in free roam. [Staged manifest](candidate_01/core_manifest.json)
