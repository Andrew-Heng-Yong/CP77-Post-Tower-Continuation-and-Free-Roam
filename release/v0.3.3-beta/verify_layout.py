"""Verify that extracting the base ZIP into a game root needs no manual move."""

import hashlib
import json
from pathlib import Path
import tempfile
import zipfile


ROOT = Path(__file__).resolve().parents[2]
FOLDER = ROOT / "dist/0.3.2 and 0.3.3"
OLD = FOLDER / "Post-Tower-Continuation-and-Free-Roam-v0.3.2-beta.zip"
NEW = FOLDER / "Post-Tower-Continuation-and-Free-Roam-v0.3.3-beta.zip"


def sha(data):
    return hashlib.sha256(data).hexdigest().upper()


def main():
    with zipfile.ZipFile(OLD) as old, zipfile.ZipFile(NEW) as new:
        original = json.loads(old.read("readme/FILES.json"))
        current = json.loads(new.read("readme/FILES.json"))
        assert original["file_count"] == current["file_count"] == 53
        assert original["release"] == "v0.3.2-beta"
        assert current["release"] == "v0.3.3-beta"
        assert new.testzip() is None
        assert len(new.namelist()) == 57
        assert {name.split("/")[0] for name in new.namelist()} == {
            "archive", "bin", "r6", "red4ext", "readme"
        }
        assert {name for name in new.namelist() if name.startswith("readme/")} == {
            "readme/MANUAL_CLEANUP_INSTRUCTIONS.md",
            "readme/AI_CLEANUP_INSTRUCTIONS.md",
            "readme/FILES.json",
            "readme/OBSOLETE_FILES.json",
        }
        assert not any(name.startswith("readme/red4ext/") for name in new.namelist())
        assert all("zip_path" not in row for row in current["files"])
        old_rows = {row["path"]: row for row in original["files"]}

        with tempfile.TemporaryDirectory(prefix="ptfr_extract_", dir=ROOT / "dist") as folder:
            target = Path(folder).resolve()
            assert target.is_relative_to(ROOT.resolve())
            new.extractall(target)
            for row in current["files"]:
                path = row["path"]
                installed = (target / path).resolve()
                assert installed.is_relative_to(target)
                data = installed.read_bytes()
                assert len(data) == row["bytes"] and sha(data) == row["sha256"]
                old_path = old_rows[path].get("zip_path", path)
                assert data == old.read(old_path)
            assert (target / "red4ext/plugins/PTFR_StartupRecap/PTFR_StartupRecap.dll").is_file()
            assert not (target / "readme/red4ext").exists()

    print("PASS: direct extraction installs all 53 unchanged runtime files at game-root paths")


if __name__ == "__main__":
    main()
