"""Repackage the installed startup-recap build as the local 0.3.0 beta."""

import json
import os
from pathlib import Path
import re
import shutil
import stat
import sys
import tempfile
import zipfile


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / "release/v0.2.1-beta"))
import package_local as pkg

sys.path.insert(0, str(ROOT / "prealpha/setup_perk_equipment_20261119_01"))
from stage import compile_scripts


VERSION = "v0.3.0-beta"
DIST = ROOT / "dist" / VERSION
ZIP = f"Post-Tower-Continuation-and-Free-Roam-{VERSION}.zip"
ARTIFACTS = (ZIP, ZIP + ".sha256", "package-verification.json")
OLD_ZIP = "470FACED8809CCD55A2BF8E7262F4CE537C77D091A12484FF00F42B2284A5A31"
OLD_RECEIPT = "69F8F40B823975998BFAD4F66746B0CA52990C9CC3615D5776016E81E80917FA"
BASE = ROOT / "prealpha/tower_startup_recap_20261119_01"
BASE_SHA = "9E3F58722FF81DCF2850F942A9F6A26F290123B6481F31DC4A6D5D7CCDDCED9C"
GUIDES = ("AI_CLEANUP_INSTRUCTIONS.md", "MANUAL_CLEANUP_INSTRUCTIONS.md")
REFERENCES = {f"readme/{name}" for name in (*GUIDES, "FILES.json", "OBSOLETE_FILES.json")}
PLUGIN = "red4ext/plugins/PTFR_StartupRecap/"


def sidecar(digest):
    return f"{digest}  {ZIP}\n".encode("ascii")


def previous_distribution(work):
    expected = dict(zip(ARTIFACTS, (OLD_ZIP, pkg.digest(sidecar(OLD_ZIP)), OLD_RECEIPT)))
    previous = work / "previous_distribution"
    for name, sha in expected.items():
        data = pkg.safe(DIST, name).read_bytes()
        pkg.require(pkg.digest(data) == sha, f"Previous distribution changed: {name}")
        pkg.create_file(pkg.safe(previous, name), data)
    pkg.require(pkg.read_json(previous / ARTIFACTS[2])["zip_sha256"] == OLD_ZIP,
                "Previous receipt does not identify the reviewed ZIP")
    with zipfile.ZipFile(previous / ZIP) as archive:
        references = {name: archive.read(name) for name in REFERENCES}
    previous_manifest = json.loads(references["readme/FILES.json"])
    pkg.verify_zip(previous / ZIP, previous_manifest["files"], references, unpack_to=work / "upgrade")
    return previous, previous_manifest, references["readme/OBSOLETE_FILES.json"]


def current_build():
    base = pkg.read_json(BASE / "installed_manifest.json", BASE_SHA)
    candidate = BASE / "candidate_01"
    pkg.require(Path(base["core_manifest"]) == candidate / "core_manifest.json"
                and base["release"] == VERSION and base["status"] == "INSTALLED_VERIFIED",
                "Unexpected installed baseline")
    manifest = pkg.read_json(candidate / "core_manifest.json", base["core_manifest_sha256"])
    proof = pkg.read_json(candidate / "verification.json", manifest["verification_sha256"])
    core, companion = manifest["core_files"], manifest["recap_companion"]
    pkg.require(core == base["core_files"] and companion == base["recap_companion"]
                and len(core) == 51 and len(companion) == 2
                and {r["path"] for r in companion} == {PLUGIN + "PTFR_StartupRecap.dll", PLUGIN + "LICENSES.txt"},
                "Unexpected installation inventory")
    rows = core + companion
    donor = candidate / "package"
    game = Path(base["game_root"])
    paths = {r["path"] for r in rows}
    pkg.require(len({name.casefold() for name in paths}) == len(rows)
                and {p.relative_to(donor).as_posix() for p in donor.rglob("*") if p.is_file()} == paths,
                "Candidate package inventory mismatch")
    pkg.check_files(donor, rows)
    pkg.check_files(game, core + base["required_files"] + base["archivexl_files"] + base["ifp_files"] + companion)
    archive = proof["archive"]
    current_archive = next(r for r in core if r["path"] == pkg.ARCHIVE)
    pkg.require(proof["status"] == "PASS" and archive["sha256"] == current_archive["sha256"]
                and (archive["preserved"], archive["added"]) == (1772, 4), "Current archive proof mismatch")
    return base, donor, core, companion, archive


def references(old, obsolete, core, companion, base):
    pkg.require({r["path"] for r in old["files"]} == {r["path"] for r in core},
                "Core destinations changed")
    rows = core + [dict(row, zip_path="readme/" + row["path"]) for row in companion]
    refs = {f"readme/{name}": pkg.plain(HERE / name).read_bytes() for name in GUIDES}
    compatibility = old["required_compatibility"]
    manual = refs["readme/" + GUIDES[1]]
    before, after = (text.replace(b"\n", b"\r\n") for text in
                     re.findall(rb"```reds\n(.*?)\n```", manual.replace(b"\r\n", b"\n"), re.S))
    original = pkg.plain(ROOT / "prealpha/computer_overlay_co1/candidate_02/original/SetupNewTab.reds").read_bytes()
    pkg.require(pkg.digest(original) == compatibility["supported_original_sha256"] and original.count(before) == 1
                and pkg.digest(original.replace(before, after)) == compatibility["patched_sha256"],
                "Atelier instructions fail to reproduce the reviewed correction")
    catalog = json.loads(obsolete)["files"]
    protected = {r["path"].casefold() for r in rows + base["required_files"]}
    pkg.require(pkg.digest(obsolete) == pkg.OBSOLETE_SHA and len(catalog) == 124
                and protected.isdisjoint(r["path"].casefold() for r in catalog),
                "Unexpected cleanup catalogue")
    refs["readme/OBSOLETE_FILES.json"] = obsolete
    refs["readme/FILES.json"] = pkg.json_bytes({
        "release": VERSION, "file_count": len(rows), "files": rows,
        "tested_stack": old["tested_stack"], "required_compatibility": compatibility,
    })
    return refs, rows


def make_zip(path, donor, rows, refs):
    payloads = dict(refs)
    for row in rows:
        name = row.get("zip_path", row["path"])
        pkg.require(name not in payloads, f"Duplicate ZIP path: {name}")
        payloads[name] = pkg.checked_payload(pkg.safe(donor, row["path"]).read_bytes(), row)
    with zipfile.ZipFile(path, "x") as archive:
        for name, data in sorted(payloads.items()):
            info = zipfile.ZipInfo(name, (2026, 11, 19, 0, 0, 0))
            info.create_system = 3
            info.external_attr = (stat.S_IFREG | 0o644) << 16
            archive.writestr(info, data, compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)


def check_zip(path, rows, refs, unpack=None):
    runtime = {r.get("zip_path", r["path"]): r for r in rows}
    expected = runtime.keys() | refs.keys()
    with zipfile.ZipFile(path) as archive:
        names = archive.namelist()
        pkg.require(len({n.casefold() for n in names}) == len(names) == 57 and set(names) == expected
                    and {n.split("/")[0] for n in names} == {"archive", "bin", "r6", "readme"},
                    "Unexpected ZIP layout")
        for info in archive.infolist():
            name = info.filename
            pkg.require(stat.S_ISREG(info.external_attr >> 16) and not info.flag_bits & 1, f"Invalid entry: {name}")
            data = archive.read(info)
            if name in runtime:
                pkg.checked_payload(data, runtime[name])
            else:
                pkg.require(data == refs[name], f"Unexpected reference: {name}")
            if unpack:
                pkg.create_file(pkg.safe(unpack, name), data)


def test_merge(unpacked, target, rows):
    unrelated = "red4ext/plugins/OtherPlugin/user-settings.json"
    pkg.create_file(pkg.safe(target, unrelated), b"fixture")
    for source in ("archive", "bin", "r6", "readme/red4ext"):
        shutil.copytree(pkg.safe(unpacked, source), pkg.safe(target, Path(source).name), dirs_exist_ok=True)
    pkg.check_files(target, rows)
    actual = {p.relative_to(target).as_posix() for p in target.rglob("*") if p.is_file()}
    pkg.require(actual == {r["path"] for r in rows} | {unrelated}
                and pkg.safe(target, unrelated).read_bytes() == b"fixture",
                f"Install instructions produced an unexpected game tree: {target}")


def replace_artifacts(previous, staged, work):
    # Keep both verified versions available while replacing each named public file.
    pending = work / "replace"
    new = {name: pkg.file_sha(staged / name) for name in ARTIFACTS}
    old = {name: pkg.file_sha(previous / name) for name in ARTIFACTS}
    for name in ARTIFACTS:
        pkg.create_file(pkg.safe(pending, name), (staged / name).read_bytes())
        pkg.require(pkg.file_sha(pending / name) == new[name], f"Staging copy mismatch: {name}")
    replaced = []
    try:
        for name in ARTIFACTS:
            target = pkg.safe(DIST, name)
            pkg.require(pkg.file_sha(target) == old[name], f"Distribution changed: {name}")
            os.replace(pending / name, target)
            replaced.append(name)
        for name in ARTIFACTS:
            pkg.require(pkg.file_sha(pkg.safe(DIST, name)) == new[name], f"Replacement mismatch: {name}")
    except BaseException:
        for name in reversed(replaced):
            target = pkg.safe(DIST, name)
            pkg.require(pkg.file_sha(target) == new[name], f"Concurrent replacement: {name}")
            pkg.create_file(pkg.safe(pending, name), (previous / name).read_bytes())
            pkg.require(pkg.file_sha(pending / name) == old[name], f"Recovery copy mismatch: {name}")
            os.replace(pending / name, target)
        raise


def main():
    recovery = pkg.plain(ROOT / "recovery/beta_030_refresh_20261119_01")
    recovery.mkdir(parents=True, exist_ok=True)
    work = Path(tempfile.mkdtemp(prefix="qualification_", dir=recovery))
    print(f"Qualification directory: {work}", flush=True)
    previous, old, obsolete = previous_distribution(work)
    base, donor, core, companion, archive = current_build()
    refs, rows = references(old, obsolete, core, companion, base)
    staged = work / "release"
    staged.mkdir()
    make_zip(staged / ZIP, donor, rows, refs)
    unpacked = work / "extracted"
    check_zip(staged / ZIP, rows, refs, unpacked)
    for name in ("clean", "upgrade"):
        test_merge(unpacked, work / name, rows)
    print("All 53 files verified in both simulated installations. Compiling extracted scripts.", flush=True)
    full = compile_scripts(work / "clean", core, work / "full_compile")
    candidate_compile = pkg.read_json(Path(base["compile_assessment"]), base["compile_assessment_sha256"])
    pkg.require(full["compiled"] == candidate_compile["compiled"], "Registered script inventory differs from the candidate")
    standalone = pkg.compile_release(Path(base["game_root"]), work / "clean", core, work,
                                     {"staged": full["compiled"], "input_pins": full["auxiliary"]})
    pkg.check_files(Path(base["game_root"]), rows)
    digest = pkg.file_sha(staged / ZIP)
    result = {
        "status": "PASS", "release": VERSION, "zip": ZIP, "zip_sha256": digest,
        "zip_bytes": (staged / ZIP).stat().st_size, "supersedes_zip_sha256": OLD_ZIP,
        "installed_baseline_sha256": BASE_SHA, "candidate_manifest_sha256": base["core_manifest_sha256"],
        "entries": 57, "core_files": len(core), "companion_files": companion, "readme_files": sorted(refs),
        "changed_core_paths": [r["path"] for r in core if r not in old["files"]],
        "archive_payloads": archive["preserved"] + archive["added"], "archive_sha256": archive["sha256"],
        "archive_verification_sha256": base["verification_sha256"], "clean_install_fixture": "PASS",
        "previous_beta_upgrade_fixture": "PASS", "installed_files_verified": len(rows),
        "registered_sources": full["registered_sources"], "registered_compile_sha256": full["compiled_sha256"],
        "release_compile": standalone, "atelier_example_hash_verified": True, "reviewed_obsolete_paths": 124,
        "live_startup_recap": "pending", "game_writes": 0, "save_writes": 0,
    }
    pkg.create_file(staged / ARTIFACTS[1], sidecar(digest))
    pkg.create_file(staged / ARTIFACTS[2], pkg.json_bytes(result))
    replace_artifacts(previous, staged, work)
    check_zip(pkg.safe(DIST, ZIP), rows, refs)
    print(f"Replaced {ZIP} ({result['zip_bytes']} bytes). SHA-256 {digest}")


if __name__ == "__main__":
    main()
