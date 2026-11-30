"""Preserve the second November 24 walk-in incident and bind it to the installed mod."""

from pathlib import Path
import shutil
import sys

HERE = Path(__file__).resolve().parent
PREVIOUS = HERE.parent / "kerry_villa_entry_20261124_01"
WORK = HERE / "work"
CAPTURE = WORK / "capture"
MANIFEST = PREVIOUS / "installed_manifest.json"
BASELINE = "74521DCD370D7A90C33D5F4768308C6D051D0B6A51A583B3E38118718A987BA5"
REPORT = Path(r"C:\Users\Ayong\AppData\Local\REDEngine\ReportQueue\Cyberpunk2077-20261124-142819-25480-31012")
sys.path.insert(0, str(HERE.parent / "misty_rooftop_seat_20261117_01"))
from build import read, sha, verify_rows, write


def capture():
    assert sha(MANIFEST) == BASELINE
    installed = read(MANIFEST)
    game = Path(installed["game_root"])
    verify_rows(game, installed["core_files"] + installed["recap_companion"])
    CAPTURE.mkdir(parents=True, exist_ok=False)
    paths = {"report/" + rel: REPORT / rel for rel in [
        "report.txt", "stacktrace.txt", "integrity.json", "Cyberpunk2077.dmp", "attch/metadata.9.json", "attch/sav.dat",
        "attch/Cyberpunk2077.exe-20261124-142527-25480-10776.txt", "attch/screenshot.png"]}
    for folder, name in [
        ("bin/x64/plugins/cyber_engine_tweaks", "gamelog.log"),
        ("red4ext/logs", "red4ext-2026-11-24-14-25-23.log"),
        ("red4ext/plugins/ArchiveXL", "ArchiveXL-2026-11-24-14-25-24.log")]:
        paths["logs/" + name] = game / folder / name
    evidence = {}
    for rel, source in paths.items():
        target = CAPTURE / rel
        target.parent.mkdir(parents=True, exist_ok=True)
        evidence[rel] = sha(source)
        shutil.copyfile(source, target)
        assert sha(target) == evidence[rel]
    assert sha(Path(installed["save_root"]) / "AutoSave-10/sav.dat") == evidence["report/attch/sav.dat"]
    write(CAPTURE / "inventory.json", {"managed": 53, "baseline_manifest": BASELINE, "files": evidence})
    print("Preserved the 14:28 report, matching AutoSave-10 and session logs. All 53 installed files matched.")


if __name__ == "__main__":
    capture()
