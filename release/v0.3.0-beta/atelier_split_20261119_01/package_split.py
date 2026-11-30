"""Build and verify the base beta and its separate Virtual Atelier download."""

import json
import os
from pathlib import Path
import shutil
import sys
import tempfile
import zipfile

import verify_addon as addon

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "refresh_20261119_01"))
import package_beta as beta
from package_beta import pkg

ADDON_ZIP = "Post-Tower-Virtual-Atelier-Compatibility-v0.3.0-beta.zip"
OLD_ZIP = "788F582DB83715E33A51C0FB0131C9F3C6D829EFE4C7040C297A9545F989950D"
OLD_RECEIPT = "12A092BF832759EB65BB7880EA127637E95452EC8BA0CDF4682BA32F205A5F86"
PRIOR = {beta.ZIP: OLD_ZIP, beta.ZIP + ".sha256": pkg.digest(beta.sidecar(OLD_ZIP)),
         "package-verification.json": OLD_RECEIPT}
ADDON_MEMBERS = {addon.ADDON_REDS: "VirtualAtelier.reds", addon.ADDON_LUA: "init.lua", "readme/ATELIER.md": "ATELIER.md"}


def previous_release(work):
    previous = work / "previous"
    for name, sha in PRIOR.items():
        data = pkg.safe(beta.DIST, name).read_bytes()
        pkg.require(pkg.digest(data) == sha, f"Previous release changed: {name}")
        pkg.create_file(pkg.safe(previous, name), data)
    with zipfile.ZipFile(previous / beta.ZIP) as old:
        refs = {name: old.read(name) for name in beta.REFERENCES}
    manifest = json.loads(refs["readme/FILES.json"])
    rows = manifest["files"]
    beta.check_zip(previous / beta.ZIP, rows, refs, work / "old_zip")
    return refs, manifest


def check_addon(path, contents, dest=None):
    with zipfile.ZipFile(path) as archive:
        pkg.require(len(archive.infolist()) == len(contents) and set(archive.namelist()) == set(contents)
                    and archive.testzip() is None, "Add-on ZIP layout or CRC mismatch")
        for name, expected in contents.items():
            data = archive.read(name)
            pkg.require(data == expected, f"Add-on file mismatch: {name}")
            if dest is not None:
                pkg.create_file(pkg.safe(dest, name), data)


def inventory(folder):
    return {p.relative_to(folder).as_posix(): pkg.file_sha(p) for p in folder.rglob("*") if p.is_file()}


def test_install(work, rows, addon_rows, original):
    for fixture, upstream in (("clean", addon.ORIGINAL), ("upgrade", addon.CORRECTED)):
        game = work / fixture
        if fixture == "upgrade":
            for row in rows:
                old = pkg.safe(work / "old_zip", row.get("zip_path", row["path"]))
                pkg.create_file(pkg.safe(game, row["path"]), old.read_bytes())
        beta.test_merge(work / "base_zip", game, rows)
        # The base also installs on a machine with no Virtual Atelier.
        pkg.require(not pkg.safe(game, addon.ATELIER).exists(), "Base supplied Atelier")
        pkg.create_file(pkg.safe(game, addon.ATELIER), upstream.read_bytes())
        before = inventory(game)
        expected = original["supported_original_sha256" if fixture == "clean" else "patched_sha256"]
        pkg.require(before[addon.ATELIER] == expected, "Unrecognised Atelier test input")
        for folder in ("bin", "r6"):
            shutil.copytree(work / "addon_zip" / folder, game / folder, dirs_exist_ok=True)
        added = {r["path"]: r["sha256"] for r in addon_rows}
        pkg.require(not before.keys() & added.keys() and inventory(game) == before | added,
                    f"Unexpected add-on install changes: {fixture}")
        for path in added:
            pkg.safe(game, path).unlink()
        pkg.require(inventory(game) == before, f"Add-on removal changed the baseline: {fixture}")


def promote(work, staged):
    # Add the new download first, then replace the verified local distribution.
    names = (ADDON_ZIP, ADDON_ZIP + ".sha256", *PRIOR)
    written = []
    try:
        for name in names:
            dest = pkg.safe(beta.DIST, name)
            if name in PRIOR:
                pkg.require(pkg.file_sha(dest) == PRIOR[name], f"Concurrent change: {dest}")
            else:
                pkg.require(not dest.exists(), f"Unexpected previous add-on: {dest}")
            payload = pkg.safe(staged, name).read_bytes()
            tmp = pkg.safe(work / "promote", name)
            pkg.create_file(tmp, payload)
            if name in PRIOR:
                os.replace(tmp, dest)
            else:
                tmp.rename(dest)  # Windows refuses to overwrite an existing optional file.
            written.append((name, pkg.digest(payload)))
        for name, sha in written:
            pkg.require(pkg.file_sha(pkg.safe(beta.DIST, name)) == sha, f"Readback failed: {name}")
    except BaseException:
        for name, sha in reversed(written):
            dest = pkg.safe(beta.DIST, name)
            pkg.require(pkg.file_sha(dest) == sha, f"Concurrent change during recovery: {dest}")
            tmp = pkg.safe(work / "promote", name)
            if name in PRIOR:
                prior = pkg.safe(work / "previous", name).read_bytes()
                pkg.require(pkg.digest(prior) == PRIOR[name], f"Previous copy changed: {name}")
                pkg.create_file(tmp, prior)
                os.replace(tmp, dest)
            else:
                dest.rename(tmp)
        raise


def main():
    recovery = pkg.plain(beta.ROOT / "recovery/atelier_distribution_030_20261119_01")
    recovery.mkdir(parents=True, exist_ok=True)
    work = Path(tempfile.mkdtemp(prefix="release_", dir=recovery))
    print(f"Qualification directory: {work}", flush=True)
    refs, manifest = previous_release(work)
    rows = manifest["files"]
    original = manifest.pop("required_compatibility")
    installed = pkg.read_json(beta.BASE / "installed_manifest.json", beta.BASE_SHA)
    expected = installed["core_files"] + [dict(r, zip_path="readme/" + r["path"]) for r in installed["recap_companion"]]
    pkg.require(rows == expected and len(rows) == 53, "Wrong base runtime")
    game = Path(installed["game_root"])
    donor = beta.BASE / "candidate_01/package"
    pkg.check_files(game, rows)
    pkg.check_files(donor, rows)
    manifest["optional_downloads"] = [{"zip": ADDON_ZIP, "for": "Virtual Atelier 1.6.4"}]
    refs["readme/FILES.json"] = pkg.json_bytes(manifest)
    for guide in beta.GUIDES:
        refs["readme/" + guide] = pkg.plain(HERE / guide).read_bytes()
    pkg.require(pkg.digest(refs["readme/OBSOLETE_FILES.json"]) == pkg.OBSOLETE_SHA, "Cleanup catalogue changed")
    stage = work / "release"
    stage.mkdir()
    beta.make_zip(stage / beta.ZIP, donor, rows, refs)
    beta.check_zip(stage / beta.ZIP, rows, refs, work / "base_zip")
    contents = {dest: pkg.plain(HERE / source).read_bytes() for dest, source in ADDON_MEMBERS.items()}
    beta.make_zip(stage / ADDON_ZIP, HERE, [], contents)
    check_addon(stage / ADDON_ZIP, contents, work / "addon_zip")
    addon_rows = [{"path": n, "bytes": len(data), "sha256": pkg.digest(data)}
                  for n, data in contents.items() if not n.startswith("readme/")]
    test_install(work, rows, addon_rows, original)
    print("Base and add-on ZIPs passed installation and removal fixtures. Compiling extracted files.", flush=True)
    compile_ref = pkg.read_json(Path(installed["compile_assessment"]), installed["compile_assessment_sha256"])
    base_compile = pkg.compile_release(game, work / "base_zip", rows, work,
                                       {"staged": compile_ref["compiled"], "input_pins": compile_ref["auxiliary"]})
    addon_tests = addon.verify(work / "addon_tests", game, work / "base_zip", work / "addon_zip", rows,
                               compile_ref, original)
    pkg.check_files(game, rows)
    shas = {name: pkg.file_sha(stage / name) for name in (beta.ZIP, ADDON_ZIP)}
    for name, digest in shas.items():
        pkg.create_file(stage / (name + ".sha256"), f"{digest}  {name}\n".encode("ascii"))
    report = {
        "status": "PASS", "release": beta.VERSION, "zip": beta.ZIP, "zip_sha256": shas[beta.ZIP],
        "zip_bytes": (stage / beta.ZIP).stat().st_size, "supersedes_zip_sha256": OLD_ZIP,
        "entries": 57, "installed_baseline_sha256": beta.BASE_SHA, "installed_files_verified": len(rows),
        "changed_runtime_paths": [], "archive_sha256": next(r["sha256"] for r in rows if r["path"] == pkg.ARCHIVE),
        "clean_install_fixture": "PASS", "previous_beta_upgrade_fixture": "PASS", "release_compile": base_compile,
        "addon": {"zip": ADDON_ZIP, "zip_sha256": shas[ADDON_ZIP], "zip_bytes": (stage / ADDON_ZIP).stat().st_size,
                  "files": addon_rows, "entries": len(contents), "external_files_replaced": 0,
                  "install_and_remove_stock_and_prepatched": "PASS", "readback": addon_tests,
                  "gameplay": "pending for the separately packaged hook"},
        "game_writes": 0, "save_writes": 0,
    }
    pkg.create_file(stage / "package-verification.json", pkg.json_bytes(report))
    promote(work, stage)
    beta.check_zip(pkg.safe(beta.DIST, beta.ZIP), rows, refs)
    check_addon(pkg.safe(beta.DIST, ADDON_ZIP), contents)
    for name, sha in shas.items():
        print(f"{name}  {sha}")


if __name__ == "__main__":
    main()
