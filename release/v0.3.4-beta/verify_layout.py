"""Extract the base on a clean installation and on v0.3.3 with or without the optional mods."""
import hashlib
import json
from pathlib import Path, PurePosixPath
import shutil
import stat
from tempfile import TemporaryDirectory
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
OLD = ROOT / "dist/0.3.2 and 0.3.3/Post-Tower-Continuation-and-Free-Roam-v0.3.3-beta.zip"
NEW = "Post-Tower-Continuation-and-Free-Roam-v0.3.4-beta.zip"
DOCS = {"readme/" + name for name in ("MANUAL_CLEANUP_INSTRUCTIONS.md", "AI_CLEANUP_INSTRUCTIONS.md",
                                     "FILES.json", "OBSOLETE_FILES.json")}


def sha(data):
    return hashlib.sha256(data).hexdigest().upper()


def unpack(file, root):
    with ZipFile(file) as z:
        assert z.testzip() is None
        names = z.namelist()
        assert len(names) == len({n.casefold() for n in names})
        for info in z.infolist():
            assert stat.S_ISREG(info.external_attr >> 16) and not info.flag_bits & 1
            assert "\\" not in info.filename and ":" not in info.filename
            assert all(part and part not in (".", "..") for part in info.filename.split("/"))
            p = root.joinpath(*PurePosixPath(info.filename).parts).resolve()
            assert p.is_relative_to(root)
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_bytes(z.read(info))


def test_release(file):
    assert sha(OLD.read_bytes()) == "B2ABCB9F0C40542B76A1690DD996EDA99EFA799C091A2D6D7ED6C540FA42B6B4"
    this = json.loads((ROOT / "prealpha/computer_net_20261125_01/installed_manifest.json").read_bytes())
    core = this["core_files"] + this["recap_companion"]
    game = Path(this["game_root"])
    computer, idle = [json.loads((ROOT / p).read_bytes()) for p in (
        "prealpha/computer_anywhere_20261125_01/installed.json", "prealpha/idle_anywhere_20261125_01/installed.json")]
    optional = computer["files"] + idle["files"] + [
        r for r in computer["dependencies"] if r["path"].startswith("archive/pc/mod/zDeceptiousQuestCore.")]
    integration = {f"archive/pc/mod/PTFR_{mod}_Compat.archive{ext}" for mod in ("ComputerAnywhere", "IdleAnywhere")
                   for ext in ("", ".xl")} | {"r6/scripts/PTFR_Anywhere/Anywhere.reds"}
    work = (HERE / "work").resolve()
    assert work.is_relative_to(ROOT.resolve())
    with TemporaryDirectory(prefix="layout_", dir=work) as tmp:
        sandbox = Path(tmp).resolve()
        assert sandbox.parent == work
        for scenario in ("clean", "previous_beta", "previous_beta_with_optional_mods"):
            target = sandbox / scenario
            target.mkdir()
            if scenario != "clean":
                unpack(OLD, target)
            if scenario == "previous_beta_with_optional_mods":
                for row in optional:
                    p = target / row["path"]
                    assert p.resolve().is_relative_to(target) and not p.exists()
                    p.parent.mkdir(exist_ok=True, parents=True)
                    shutil.copyfile(game / row["path"], p)
                    assert sha(p.read_bytes()) == row["sha256"]
            assert all(not (target / path).exists() for path in integration)
            preserved = optional if scenario == "previous_beta_with_optional_mods" else []
            unpack(file, target)
            manifest = json.loads((target / "readme/FILES.json").read_bytes())
            obsolete = json.loads((target / "readme/OBSOLETE_FILES.json").read_bytes())
            listed = {r["path"]: r for r in manifest["files"]}
            assert len(listed) == manifest["file_count"] == 58 and manifest["release"] == "v0.3.4-beta"
            assert listed.keys().isdisjoint(row["path"] for row in obsolete["files"]) and len(obsolete["files"]) == 124
            assert {p.relative_to(target).as_posix() for p in target.rglob("*") if p.is_file()} == (
                set(listed) | DOCS | {r["path"] for r in preserved})
            for row in list(listed.values()) + preserved:
                data = (target / row["path"]).read_bytes()
                assert len(data) == row["bytes"] and sha(data) == row["sha256"]
            for row in core:
                assert listed[row["path"]] == row
            assert set(listed) - {r["path"] for r in core} == integration
            assert set(listed).isdisjoint(r["path"] for r in optional)
        return dict(clean_runtime=58, upgrade_from="v0.3.3-beta", upgrade_cases=["base only", "base with optional author mods"],
                    optional_mod_files_preserved=len(optional), documentation_files=len(DOCS))


if __name__ == "__main__":
    print(json.dumps(test_release(ROOT / "dist/v0.3.4-beta" / NEW)))
