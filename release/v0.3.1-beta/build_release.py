"""Package the current beta runtime under the v0.3.1-beta release name."""

import hashlib
import json
from pathlib import Path
import stat
import tempfile
import zipfile


ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
VERSION = "v0.3.1-beta"
PREVIOUS = ROOT / "dist/v0.3.0-beta"
OUTPUT = ROOT / "dist" / VERSION
RECOVERY = ROOT / "recovery/beta_031_20261119_01"
INSTALLED = ROOT / "prealpha/tower_startup_recap_20261119_01/installed_manifest.json"
BASE = f"Post-Tower-Continuation-and-Free-Roam-{VERSION}.zip"
ADDON = "Post-Tower-Virtual-Atelier-Compatibility-v1.0.zip"
OLD_BASE = "Post-Tower-Continuation-and-Free-Roam-v0.3.0-beta.zip"
OLD_ADDON = "Post-Tower-Virtual-Atelier-Compatibility-v0.3.0-beta.zip"
OLD_HASHES = {
    OLD_BASE: "9731F372145D3B934D652EB16B19706F799D60F07C8EDCBC161C019C611FBC9F",
    OLD_ADDON: "A6D8684C529EF627B1903F133699F936BDC6F32E3612C7AB5286500C5B2377A4",
    "package-verification.json": "07B3457F58E4C00A08F7B1AAF3D1C7D32F209B67CABFE8CF78544B552BA2ACB2",
}
INSTALLED_SHA = "9E3F58722FF81DCF2850F942A9F6A26F290123B6481F31DC4A6D5D7CCDDCED9C"
MANUAL = "readme/MANUAL_CLEANUP_INSTRUCTIONS.md"
AI = "readme/AI_CLEANUP_INSTRUCTIONS.md"
FILES = "readme/FILES.json"
ADDON_GUIDE = "readme/ATELIER.md"
ADDON_SOURCE = {
    "bin/x64/plugins/cyber_engine_tweaks/mods/PTFR_VirtualAtelier/init.lua": "init.lua",
    "r6/scripts/PTFR_VirtualAtelier/VirtualAtelier.reds": "VirtualAtelier.reds",
}


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def sha(data):
    return hashlib.sha256(data).hexdigest().upper()


def raw_json(data):
    return (json.dumps(data, indent=2, ensure_ascii=False) + "\n").encode("utf-8")


def read_pinned(path, digest):
    data = path.read_bytes()
    require(sha(data) == digest, f"Pinned input changed: {path}")
    return data


def members(path):
    with zipfile.ZipFile(path) as archive:
        infos = archive.infolist()
        names = [info.filename for info in infos]
        require(len(names) == len(set(name.casefold() for name in names)), f"Duplicate ZIP member: {path}")
        require(all(stat.S_ISREG(info.external_attr >> 16) and not info.flag_bits & 1 for info in infos),
                f"Unexpected ZIP member type: {path}")
        require(all(all(segment not in ("", ".", "..") for segment in name.split("/")) for name in names),
                f"Unsafe ZIP member: {path}")
        require(archive.testzip() is None, f"ZIP CRC failed: {path}")
        return {name: archive.read(name) for name in names}


def pack(path, content):
    with zipfile.ZipFile(path, "x") as archive:
        for name, data in sorted(content.items()):
            info = zipfile.ZipInfo(name, (2026, 11, 19, 0, 0, 0))
            info.create_system = 3
            info.external_attr = (stat.S_IFREG | 0o644) << 16
            archive.writestr(info, data, compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
    require(members(path) == content, f"ZIP readback differs: {path}")


def main():
    require(not OUTPUT.exists(), f"Release already exists: {OUTPUT}")
    for name, digest in OLD_HASHES.items():
        read_pinned(PREVIOUS / name, digest)
    installed = json.loads(read_pinned(INSTALLED, INSTALLED_SHA))
    old_proof = json.loads((PREVIOUS / "package-verification.json").read_bytes())
    require(old_proof["status"] == "PASS"
            and old_proof["zip_sha256"] == OLD_HASHES[OLD_BASE]
            and old_proof["addon"]["zip_sha256"] == OLD_HASHES[OLD_ADDON],
            "Previous package proof does not match the inputs")

    base = members(PREVIOUS / OLD_BASE)
    addon = members(PREVIOUS / OLD_ADDON)
    old_files = json.loads(base[FILES])
    rows = installed["core_files"] + installed["recap_companion"]
    require(old_files["file_count"] == len(rows) == 53 and
            {entry["path"]: (entry["sha256"], entry["bytes"]) for entry in old_files["files"]}
            == {entry["path"]: (entry["sha256"], entry["bytes"]) for entry in rows},
            "Installed runtime inventory does not match the previous release")
    runtime_names = {entry.get("zip_path", entry["path"]) for entry in old_files["files"]}
    for entry in old_files["files"]:
        name = entry.get("zip_path", entry["path"])
        data = base[name]
        require(len(data) == entry["bytes"] and sha(data) == entry["sha256"],
                f"Base runtime file changed: {name}")
    require(len(runtime_names) == 53 and len(base) == 57 and
            {name.split("/")[0] for name in base} == {"archive", "bin", "r6", "readme"},
            "Unexpected base ZIP inventory")
    require(set(addon) == set(ADDON_SOURCE) | {ADDON_GUIDE}, "Unexpected add-on ZIP inventory")
    for name, source in ADDON_SOURCE.items():
        require(addon[name] == (HERE / source).read_bytes(),
                f"Add-on runtime source changed: {name}")

    old_files["release"] = VERSION
    old_files["optional_downloads"] = [{"zip": ADDON, "version": "v1.0",
                                        "for": "Virtual Atelier 1.6.4"}]
    base[FILES] = raw_json(old_files)
    base[MANUAL] = (HERE / "MANUAL_CLEANUP_INSTRUCTIONS.md").read_bytes()
    base[AI] = (HERE / "AI_CLEANUP_INSTRUCTIONS.md").read_bytes()
    addon[ADDON_GUIDE] = (HERE / "ATELIER.md").read_bytes()
    require(all(b"0.3.0" not in data for data in base.values())
            and all(b"0.3.0" not in data for data in addon.values()),
            "Previous version text remains in current release")

    RECOVERY.mkdir(parents=True, exist_ok=True)
    staged = Path(tempfile.mkdtemp(prefix="release_", dir=RECOVERY))
    pack(staged / BASE, base)
    pack(staged / ADDON, addon)
    for name in (BASE, ADDON):
        digest = sha((staged / name).read_bytes())
        (staged / f"{name}.sha256").write_bytes(f"{digest}  {name}\n".encode("ascii"))
    report = {
        "status": "PASS",
        "release": VERSION,
        "base": {"zip": BASE, "bytes": (staged / BASE).stat().st_size,
                 "sha256": sha((staged / BASE).read_bytes()), "entries": len(base),
                 "runtime_files": len(runtime_names)},
        "atelier_addon": {"version": "v1.0", "zip": ADDON,
                          "bytes": (staged / ADDON).stat().st_size,
                          "sha256": sha((staged / ADDON).read_bytes()),
                          "entries": len(addon), "runtime_files": len(ADDON_SOURCE)},
        "source_distribution_sha256": OLD_HASHES,
        "installed_baseline_sha256": INSTALLED_SHA,
        "runtime_bytes_unchanged": True,
        "compile_evidence": "v0.3.0-beta/package-verification.json for identical runtime bytes",
        "gameplay_verification": "pending for the recap and separately packaged Atelier add-on",
        "game_writes": 0,
        "save_writes": 0,
    }
    (staged / "package-verification.json").write_bytes(raw_json(report))
    require(staged.resolve().is_relative_to(ROOT.resolve())
            and OUTPUT.resolve().is_relative_to(ROOT.resolve()),
            "Release staging or destination escapes the workspace")
    staged.rename(OUTPUT)
    require(members(OUTPUT / BASE) == base and members(OUTPUT / ADDON) == addon,
            "Final release readback failed")
    print(f"Packaged {VERSION} with 53 identical base files and 2 identical add-on files")
    print(f"Base ZIP SHA-256 {report['base']['sha256']}")
    print(f"Atelier ZIP SHA-256 {report['atelier_addon']['sha256']}")


if __name__ == "__main__":
    main()
