# Kerry house approach crash — 20 November 2026

**Follow-up at 10:21 Toronto time.** The player completed the comparison from AutoSave‑1 and located the repeated crash just inside the driveway gate. The two crash dumps and installed villa resources are now matched to the apartment trigger. A temporary diagnostic is installed for the next crossing. The earlier inference below about the direct source of register R8 was too specific. An intermediate traversal precedes the failed read, and the memory writer remains unknown. [Driveway comparison and installed test](../prealpha/kerry_driveway_20261120_01/REPORT.md)

## Bounded observation

The player reported a crash on entering Kerry's house and clarified that V was approaching on foot at the instant of the crash. The matching REDengine report is `Cyberpunk2077-20261120-094546-9856-25528` at 9:45:46 a.m. Toronto time. Its attached screenshot and new `AutoSave-1` were captured at 9:45:37; the screenshot shows V on a motorcycle on a road nine seconds earlier. The autosave position is `(222.255, 1076.992, 200.578)` and records genuine `after_credits` state with `sq028_kerry_friend=1`. The report does not show the exact entrance or interaction threshold crossed at the exception.

The same run's CET game log records `q307_done=1` and `q307_finished=1` at 9:41:44, then the PTFR setup barrier at `Ready` at 9:43:13. `ManualSave-32` was written at 9:43:22. The log records H10 door/purchase checks at 9:44:15–9:44:44 but has no Kerry service transition. Its final line is incomplete at `09:45:0`, so absence of later lines is not negative evidence.

The dump reports `EXCEPTION_ACCESS_VIOLATION` reading `0xFFFFFFFFFFFFFFFF`. The exception thread is 25528, engine fault `Cyberpunk2077.exe+0x6A4D20`; the native crash attachment labels its current update job `EntityAnimations/PreUpdateKick`. [Bounded local disassembly](../diagnostics/kerry_house_crash_20261120_01/inspect_dump.py) shows the failed instruction `mov rdi, qword ptr [r8]`, with `r8=0x88C4FFA20000013D` loaded from an engine object at `+0x298`. This invalid pointer does not identify the writer or affected animation object. The dump's stack candidates are not an unwound or symbolized call stack. Neither the engine report nor RED4ext log identifies a responsible resource or mod. The two November 18 reports have a different engine fault offset (`+0x257B06`).

ArchiveXL logged a successful merge of `towercontinued\housing_h1\native\kerry_visitor_owner.questphase` at 9:38:21. That private phase references `kerry_services.scene` and uses an earned friend-or-relationship condition. Source presence and successful merge do not establish that the scene was executing at 9:45. The installed combined archive SHA-256 `A557791C2E1A42691A6158F97DEBC7AC6FC65A60ACF07F7A4EA8DDEABF9D3BD2` matches the [installed manifest](../prealpha/tower_startup_recap_20261119_01/installed_manifest.json). The successor package's Kerry service scene *source* has SHA-256 `262F502611BB5AD67A0691CD88784D86AFD3CA94D800E6C9B179D41458E91775`, matching the [SC1 repaired scene](startup_crash_sc1.md). The installed archive member was not separately extracted in this readback. This does not exclude another defect in that scene or a different animation resource.

## Evidence and limits

- Crash dump SHA-256: `B6229F907A8791E076F5A2C463C96FC8BAF0BC8BAC037F68938697E9CE876657`.
- Crash report text SHA-256: `D75E34A5D5B0C605E07DA28C99AB3740F8E103DD3F31C7BFED4C38565C2A3679`.
- Attached save metadata SHA-256: `18178A42C2168081605A7E8654110DDB6472912C8D92F3C9E6D166BC2ECE7721`.
- Current `AutoSave-1/sav.dat` SHA-256: `45E53F9DCEF6C3D098D6329527AAB46ED16E9491FCA91A1697F5A5931DE210BE`; `ManualSave-32/sav.dat`: `C90D24348E01EED959CB72B4EC128A5B585FD08F39E4A82EFCB82169F1E0CD84`. Neither save was edited.
- The two save directories and complete crash report were copied to the Git-ignored `recovery/kerry_house_crash_20261120_01/` directory. Its `copy_verification.json` records 15 exact source/copy SHA-256 matches. CET and ArchiveXL logs remain at their original paths.
- No game launch, fact/save edit, installation, compilation, or rollback was performed in this investigation.

The cause is **unresolved**. A controlled repeat from a protected copy of the 9:45 autosave, with the exact trigger recorded, can distinguish approach streaming from door/service interaction and a possible dismount timing effect. Compare against a route that does not approach the house before attributing the crash to the Kerry private scene or changing runtime admission. Preserve the original crash report and both save slots. Avoid a speculative scene/quest disable or fact reset.
