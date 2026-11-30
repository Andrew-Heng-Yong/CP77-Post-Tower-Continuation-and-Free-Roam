"""Preserve the crash report and the relevant logs from this session locally."""
import hashlib
import json
from pathlib import Path
import shutil

HERE = Path(__file__).resolve().parent
GAME = Path(r"C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077")
REPORT = Path(r"C:\Users\Ayong\AppData\Local\REDEngine\ReportQueue\Cyberpunk2077-20261124-140451-11648-28496")
OUT = HERE / "work" / "capture"


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest().upper()


def main():
    OUT.mkdir(parents=True, exist_ok=False)
    files = {f"report/{name}": REPORT / name for name in (
        "report.txt", "stacktrace.txt", "Cyberpunk2077.dmp", "attch/metadata.9.json", "attch/sav.dat",
        "attch/Cyberpunk2077.exe-20261124-140123-11648-27400.txt")}
    files.update({"logs/" + name: GAME / path / name for path, name in (
        ("bin/x64/plugins/cyber_engine_tweaks", "gamelog.log"),
        ("red4ext/logs", "red4ext-2026-11-24-14-01-18.log"),
        ("red4ext/plugins/ArchiveXL", "ArchiveXL-2026-11-24-14-01-19.log"))})
    inventory = {}
    for name, source in files.items():
        target = OUT / name
        target.parent.mkdir(parents=True, exist_ok=True)
        digest = sha(source)
        shutil.copyfile(source, target)
        assert sha(target) == digest
        inventory[name] = digest
    (OUT / "inventory.json").write_text(json.dumps(inventory, indent=2) + "\n", encoding="utf-8")
    print("Captured the report, its save and the session logs.")


if __name__ == "__main__":
    main()
