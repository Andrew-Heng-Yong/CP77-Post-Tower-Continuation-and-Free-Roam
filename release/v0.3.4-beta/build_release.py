"""Assemble the verified current Tower base and both first-party H10 integrations."""
import hashlib
import json
from pathlib import Path
import stat
from tempfile import mkdtemp
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

from verify_layout import DOCS, NEW, OLD, test_release
from verify_scripts import ADAPTER, BASE, CORE, GAME, HERE, ROOT, WORK, read, safe, sha, verify_rows

RELEASE = "v0.3.4-beta"
OLD_SHA = "B2ABCB9F0C40542B76A1690DD996EDA99EFA799C091A2D6D7ED6C540FA42B6B4"
MANIFEST_SHA = "3E5E4CFFF98126BBAD2C4AAA09D7FA201C156E183C9DFD850EBF9F184CF93156"
EXTRA = {f"archive/pc/mod/PTFR_{mod}_Compat.archive{ext}" for mod in ("ComputerAnywhere", "IdleAnywhere")
         for ext in ("", ".xl")} | {ADAPTER}


def encoded(value):
    return (json.dumps(value, indent=2, ensure_ascii=False) + "\n").encode("utf-8")


def digest(data):
    return hashlib.sha256(data).hexdigest().upper()


def main():
    final = safe(ROOT, "dist/" + RELEASE)
    if final.exists():
        raise FileExistsError(final)
    assert sha(OLD) == OLD_SHA and sha(BASE / "installed_manifest.json") == MANIFEST_SHA
    manifest = read(BASE / "installed_manifest.json")
    rows = manifest["core_files"] + manifest["recap_companion"]
    verify_rows(CORE, rows)
    verify_rows(GAME, rows)
    selected = (WORK / "selected.txt").read_text().strip()
    bridge = safe(WORK, selected + "/payload")
    assert {f.relative_to(bridge).as_posix() for f in bridge.rglob("*") if f.is_file()} == EXTRA
    assert len(rows) == len({r["path"] for r in rows}) == 53 and EXTRA.isdisjoint(r["path"] for r in rows)
    with ZipFile(OLD) as previous:
        old = json.loads(previous.read("readme/FILES.json"))
        assert previous.testzip() is None and old["release"] == "v0.3.3-beta"
        obsolete = previous.read("readme/OBSOLETE_FILES.json")
    old_hashes = {r["path"]: r["sha256"] for r in old["files"]}
    assert set(old_hashes) == {r["path"] for r in rows}
    changed = [r["path"] for r in rows if old_hashes[r["path"]] != r["sha256"]]
    assert set(changed) == {"archive/pc/mod/zzzz_PTFR_Combined.archive", "archive/pc/mod/zzzz_PTFR_Combined.archive.xl",
                            "r6/scripts/PTFR_Consolidated/PTFR_Housing.reds"}
    compile_qa, activation = read(WORK / "compile_checks.json"), read(WORK / "qa_01/activation_checks.json")
    assert compile_qa["status"] == activation["status"] == "PASS"
    assert compile_qa["adapter_sha256"] == sha(safe(bridge, ADAPTER)) == sha(HERE / "Anywhere.reds")
    tested_files = activation["bridge_files"]
    assert set(tested_files) == EXTRA and all(sha(safe(bridge, path)) == value for path, value in tested_files.items())
    files = {r["path"]: safe(CORE, r["path"]).read_bytes() for r in rows}
    files.update({path: safe(bridge, path).read_bytes() for path in EXTRA})
    assert all(len(files[r["path"]]) == r["bytes"] and digest(files[r["path"]]) == r["sha256"] for r in rows)
    reqs = dict(old["tested_stack"], ArchiveXL="1.28.0")
    frameworks = {"RED4ext": "1.31.1", "Codeware": "1.21.4", "ArchiveXL": "1.28.11", "TweakXL": "1.12.2"}
    new_manifest = dict(release=RELEASE, file_count=len(files),
                        files=[dict(path=p, bytes=len(b), sha256=digest(b)) for p, b in sorted(files.items())],
                        requirements=reqs, packaging_frameworks=frameworks, optional_downloads=old["optional_downloads"],
                        included_integrations=[
                            dict(mod="Computer Anywhere", checked_version="2.2.1"),
                            dict(mod="Idle Anywhere", checked_version="2.4.1")],
                        anywhere_requirements=["Deceptious Quest Core", "Radial Menu Upgrade"],
                        radial_menu_version_checked="1.3.1")
    files["readme/FILES.json"] = encoded(new_manifest)
    files["readme/OBSOLETE_FILES.json"] = obsolete
    for name in ("MANUAL_CLEANUP_INSTRUCTIONS.md", "AI_CLEANUP_INSTRUCTIONS.md"):
        files["readme/"+name] = (HERE / name).read_bytes()
    assert {p for p in files if p.startswith("readme/")} == DOCS
    assert len(files) == len({p.casefold() for p in files}) == 62
    assert {p.split("/")[0] for p in files} == {"archive", "bin", "r6", "red4ext", "readme"}
    distribution = safe(ROOT, "dist").resolve()
    staging = Path(mkdtemp(prefix="ptfr_034_", dir=distribution)).resolve()
    assert staging.parent == final.resolve().parent == distribution and distribution.is_relative_to(ROOT.resolve())
    archive = staging / NEW
    with ZipFile(archive, "x") as z:
        for name, data in sorted(files.items()):
            entry = ZipInfo(name, (2026, 11, 25, 0, 0, 0))
            entry.create_system = 3
            entry.external_attr = (stat.S_IFREG | 0o644) << 16
            z.writestr(entry, data, compress_type=ZIP_DEFLATED, compresslevel=9)
    with ZipFile(archive) as z:
        assert z.testzip() is None and sorted(z.namelist()) == sorted(files)
        assert all(z.read(n) == b for n, b in files.items())
    layout = test_release(archive)
    checksum = sha(archive)
    (staging / (NEW + ".sha256")).write_bytes(f"{checksum}  {NEW}\n".encode("ascii"))
    proof = dict(status="PASS", release=RELEASE, file=NEW, sha256=checksum, bytes=archive.stat().st_size,
                 core_manifest=MANIFEST_SHA, previous_release=OLD_SHA, changed_since_033=changed, current_core_files=len(rows),
                 included_integration_files=sorted(EXTRA), package_members=len(files), layout=layout,
                 scripts=compile_qa, activation=activation, game_writes=0, save_writes=0,
                 public_upload=False, live_packaged_build="pending")
    (staging / "package-verification.json").write_bytes(encoded(proof))
    if final.exists():
        raise FileExistsError(final)
    staging.rename(final)
    assert sha(final / NEW) == checksum and read(final / "package-verification.json")["sha256"] == checksum
    print(f"{final / NEW}\n{checksum}\n58 runtime files verified.")


if __name__ == "__main__":
    main()
