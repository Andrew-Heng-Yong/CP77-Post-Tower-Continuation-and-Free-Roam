# Setup screen debug log

The setup screen shows the current step, a short explanation, and the progress bar. The Debug log lists recent named operations with their results and keeps the current diagnostic in full. Consecutive identical check results share a single entry.

During profile setup, the log displays the results of `BodyPolicy.LC1Progress()` and `ProfilePolicy.LC1Progress()`. The profile result includes the cyberware module's full diagnostic while cyberware is holding up refunds. For a shared equip-package refusal, this includes the caller's diagnostic message, the item record, hash, seed, query flag and structure value. The reported 328 count came from the earlier build. This candidate inherits the installed correction and displays the count returned by the current check. [Cyberware diagnosis](../cyberware_optics_20261119_01/REPORT.md)

For the handoff operations, the log shows the cover fact readback, the queued arm state machines, the Photo Mode open result, the exit request and its later camera return result, and the stock arm customization result. The credits, setup popup and Photo Mode covers all use the same log. [REDscript source](source/PTFR_LoadingCoverLC1.reds)

## Verification

Offline REDscript compilation passed against all 149 registered sources. The 51-path candidate changes only `PTFR_LoadingCoverLC1.reds`. The staging tool verified the installed Core and 93 protected files before and after the build. Static checks verified that the full cyberware result reaches the debug panel, stage summaries stay in the main UI, and consecutive identical check results do not duplicate the current diagnostic. The first in-game rendering and handoff test is pending. [Staged manifest](candidate_01/core_manifest.json)
