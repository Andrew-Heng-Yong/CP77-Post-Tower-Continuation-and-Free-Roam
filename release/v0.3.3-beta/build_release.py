"""Package 0.3.3 beside the pinned 0.3.2 beta with direct RED4ext merging."""

import hashlib
import json
from pathlib import Path
import stat
import tempfile
import zipfile


ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
OUTPUT = ROOT / "dist/0.3.2 and 0.3.3"
INSTALLED = ROOT / "prealpha/tower_startup_recap_20261119_01/installed_manifest.json"
SOURCE_BASE = "Post-Tower-Continuation-and-Free-Roam-v0.3.2-beta.zip"
BASE = "Post-Tower-Continuation-and-Free-Roam-v0.3.3-beta.zip"
ADDON = "Post-Tower-Virtual-Atelier-Compatibility-v1.2.zip"
VERIFICATION = "package-verification-v0.3.3-beta.json"
PINNED = {
    SOURCE_BASE: "1EA3153D147B85095EE2E728CF923E15FAAFB22531AC2CCE6BE20CA2B6D70F68",
    ADDON: "631FBACAF5006D41D3B82420D45E737D912B7EC07FCA57410775ACECAFFE7FBB",
    "installed_manifest.json": "9E3F58722FF81DCF2850F942A9F6A26F290123B6481F31DC4A6D5D7CCDDCED9C",
}
FILES = "readme/FILES.json"
MANUAL = "readme/MANUAL_CLEANUP_INSTRUCTIONS.md"
AI = "readme/AI_CLEANUP_INSTRUCTIONS.md"


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def sha(data):
    return hashlib.sha256(data).hexdigest().upper()


def read_pinned(path, digest):
    data = path.read_bytes()
    require(sha(data) == digest, f"Pinned input changed: {path}")
    return data


def zip_members(path):
    with zipfile.ZipFile(path) as archive:
        infos = archive.infolist()
        names = [item.filename for item in infos]
        require(len(names) == len({name.casefold() for name in names}),
                f"Duplicate ZIP member: {path}")
        require(all(stat.S_ISREG(item.external_attr >> 16) and not item.flag_bits & 1
                    for item in infos), f"Unexpected ZIP member type: {path}")
        require(all(all(part not in ("", ".", "..") for part in name.split("/"))
                    for name in names), f"Unsafe ZIP member: {path}")
        require(archive.testzip() is None, f"ZIP CRC failed: {path}")
        return {name: archive.read(name) for name in names}


def write_zip(path, content):
    with zipfile.ZipFile(path, "x") as archive:
        for name, data in sorted(content.items()):
            item = zipfile.ZipInfo(name, (2026, 11, 19, 0, 0, 0))
            item.create_system = 3
            item.external_attr = (stat.S_IFREG | 0o644) << 16
            archive.writestr(item, data, compress_type=zipfile.ZIP_DEFLATED,
                             compresslevel=9)
    require(zip_members(path) == content, f"ZIP readback differs: {path}")


def main():
    require(OUTPUT.is_dir(), f"Shared distribution folder is missing: {OUTPUT}")
    require(not any((OUTPUT / name).exists() for name in
                    (BASE, f"{BASE}.sha256", VERIFICATION)),
            "0.3.3 package already exists")
    read_pinned(OUTPUT / SOURCE_BASE, PINNED[SOURCE_BASE])
    addon_bytes = read_pinned(OUTPUT / ADDON, PINNED[ADDON])
    installed = json.loads(read_pinned(INSTALLED, PINNED["installed_manifest.json"]))
    old = zip_members(OUTPUT / SOURCE_BASE)
    addon = zip_members(OUTPUT / ADDON)
    manifest = json.loads(old[FILES])
    rows = installed["core_files"] + installed["recap_companion"]
    require(manifest["file_count"] == len(rows) == 53,
            "Installed runtime count differs from the package")
    require({row["path"]: (row["sha256"], row["bytes"]) for row in manifest["files"]}
            == {row["path"]: (row["sha256"], row["bytes"]) for row in rows},
            "Installed runtime inventory differs from the package")
    require(len(old) == 57 and {name.split("/")[0] for name in old}
            == {"archive", "bin", "r6", "readme"}, "Unexpected source ZIP layout")
    require(len(addon) == 3 and {name.split("/")[0] for name in addon}
            == {"bin", "r6", "readme"}, "Unexpected add-on ZIP layout")

    moved = []
    for row in manifest["files"]:
        installed_path = row["path"]
        zip_path = row.pop("zip_path", installed_path)
        data = old[zip_path]
        require(len(data) == row["bytes"] and sha(data) == row["sha256"],
                f"Runtime bytes differ: {zip_path}")
        if zip_path != installed_path:
            require(zip_path == f"readme/{installed_path}"
                    and installed_path.startswith("red4ext/plugins/PTFR_StartupRecap/"),
                    f"Unexpected relocated runtime file: {zip_path}")
            require(installed_path not in old, f"Destination already exists: {installed_path}")
            old[installed_path] = old.pop(zip_path)
            moved.append(installed_path)
    require(len(moved) == 2 and all(name.startswith("red4ext/") for name in moved),
            "Expected exactly the two recap plugin files")
    manifest["release"] = "v0.3.3-beta"
    old[FILES] = (json.dumps(manifest, indent=2, ensure_ascii=False) + "\n").encode("utf-8")
    old[MANUAL] = (HERE / "MANUAL_CLEANUP_INSTRUCTIONS.md").read_bytes()
    old[AI] = (HERE / "AI_CLEANUP_INSTRUCTIONS.md").read_bytes()
    require(len(old) == 57 and {name.split("/")[0] for name in old}
            == {"archive", "bin", "r6", "red4ext", "readme"},
            "Unexpected successor ZIP layout")
    require(not any(name.startswith("readme/red4ext/") for name in old),
            "The plugin remains under readme")
    require({name for name in old if name.startswith("readme/")} ==
            {FILES, MANUAL, AI, "readme/OBSOLETE_FILES.json"},
            "Unexpected extra guide or readme member")
    require(all(row["path"] in old for row in manifest["files"]),
            "Some runtime files do not extract to their installed paths")

    staging = Path(tempfile.mkdtemp(prefix="ptfr_033_", dir=ROOT / "dist"))
    require(staging.resolve().is_relative_to(ROOT.resolve())
            and OUTPUT.resolve().is_relative_to(ROOT.resolve()),
            "Package output escapes the workspace")
    write_zip(staging / BASE, old)
    digest = sha((staging / BASE).read_bytes())
    (staging / f"{BASE}.sha256").write_bytes(f"{digest}  {BASE}\n".encode("ascii"))
    proof = {
        "status": "PASS",
        "release": "v0.3.3-beta",
        "layout": "archive, bin, r6, red4ext at game root; readme is documentation",
        "base": {"zip": BASE, "bytes": (staging / BASE).stat().st_size,
                 "sha256": sha((staging / BASE).read_bytes()),
                 "entries": len(old), "runtime_files": len(rows)},
        "atelier_addon": {"zip": ADDON, "bytes": len(addon_bytes),
                          "sha256": sha(addon_bytes), "entries": len(addon),
                          "runtime_files": 2},
        "moved_runtime_paths": moved,
        "source_base_sha256": PINNED[SOURCE_BASE],
        "installed_baseline_sha256": PINNED["installed_manifest.json"],
        "runtime_bytes_unchanged": True,
        "gameplay_verification": "unchanged; in-game recap and add-on tests pending",
        "game_writes": 0,
        "save_writes": 0,
    }
    (staging / VERIFICATION).write_bytes(
        (json.dumps(proof, indent=2) + "\n").encode("utf-8"))
    require(zip_members(staging / BASE) == old and zip_members(OUTPUT / ADDON) == addon,
            "Successor readback differs")
    for name in (BASE, f"{BASE}.sha256", VERIFICATION):
        (staging / name).rename(OUTPUT / name)
    staging.rmdir()
    require(zip_members(OUTPUT / BASE) == old,
            "Final shared-folder readback differs")
    print(f"Packaged v0.3.3-beta beside v0.3.2-beta at {OUTPUT}")
    print(f"Base ZIP SHA-256 {proof['base']['sha256']}")
    print(f"Atelier ZIP SHA-256 {proof['atelier_addon']['sha256']}")


if __name__ == "__main__":
    main()
