"""Build the local beta from the verified Raymond installation and one marker fix."""
import json
import re
import stat
import sys
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE.parent / "v0.2.1-beta"))
import package_local as prior

sys.path.insert(0, str(ROOT / "prealpha/misty_rooftop_seat_20261117_01"))
import build

VERSION = "v0.3.0-beta"
OUTPUT = ROOT / "dist" / VERSION
ZIP_NAME = f"Post-Tower-Continuation-and-Free-Roam-{VERSION}.zip"
INSTALLED = ROOT / "prealpha/raymond_bar_return_20261119_02/installed_manifest.json"
BASE_SHA = "04D80F4C98415AFF35DF503ADDCCBE249AAB511E912D833B509065BE4C331706"
CORE_SHA = "2D1D961803C231A046302463F198C8469827DAFC12C45AA83DDCBCE243BCC1D7"
S23 = "r6/scripts/PTFR_Consolidated/PTFR_SideJobsS23.reds"
DOC_NAMES = ("AI_CLEANUP_INSTRUCTIONS.md", "MANUAL_CLEANUP_INSTRUCTIONS.md")


def inputs():
    base = prior.read_json(INSTALLED, BASE_SHA)
    core_path = Path(base["core_manifest"])
    core = prior.read_json(core_path, CORE_SHA)
    rows = base["core_files"]
    game = Path(base["game_root"])
    reference = prior.read_json(ROOT / "release/manifest-v0.2.0-beta.json",
        "DF44EEC3FEBD74CF8EA2F6DAEAC4338E2E3B7E9C85195B71DAF7637E222964E4")
    prior.require(game == build.GAME and base["status"] == "INSTALLED_VERIFIED" and
                  base["core_epoch"] == "RAYMOND_BAR_RETURN" and core["core_files"] == rows,
                  "Wrong installed baseline")
    prior.require(len(rows) == 51 and {r["path"] for r in rows} == {r["path"] for r in reference["files"]},
                  "Current installation paths differ from the reviewed beta")
    installed_proof = prior.read_json(Path(base["verification"]), base["verification_sha256"])
    assets = prior.read_json(Path(base["asset_assessment"]), base["asset_assessment_sha256"])
    prior.require(installed_proof["core_sha256"] == CORE_SHA and assets["members"] == 1772 and
                  assets["archive_sha256"] == base["archive_sha256"] ==
                  next(r["sha256"] for r in rows if r["path"] == build.ARCHIVE),
                  "Wrong archive and verification evidence")
    prior.check_files(game, rows + base["required_files"] + base["archivexl_files"] + base["ifp_files"])
    donor = core_path.parent / "package"
    prior.check_files(donor, rows)
    return base, game, donor, reference, assets


def marker_overlay(donor):
    script = prior.safe(donor, S23).read_bytes()
    eol = b"\r\n" if b"\r\n" in script else b"\n"
    definition = b"  public func LC1SetupReady()"
    call = b"    this.SkippyAmbient();"
    prior.require(script.count(definition) == script.count(call) == 1 and
                  b"points_of_interest/minor_quests/mq026_prophet" not in script and
                  b'if Equals(SideJobDataS23.ID(i), "mq026_conspiracy") { return false; }' in script,
                  "Unrecognized S23 insertions or exclusion")
    fragment = ((HERE / "prophet_marker.reds.inc").read_text(encoding="utf-8").rstrip() + "\n\n").encode()
    return script.replace(definition, fragment.replace(b"\n", eol) + definition).replace(
        call, call + eol + b"    this.HideDeferredProphetMarker();")


def release_references(base, rows, reference):
    old_zip = ROOT / "dist/v0.2.1-beta/Post-Tower-Continuation-and-Free-Roam-v0.2.1-beta.zip"
    prior.require(prior.file_sha(old_zip) == "398CD3EFFEED85F1BDF790571AF769253851E04FA205DB55BFF8E924E30400F8",
                  "Reviewed distribution guides changed")
    with zipfile.ZipFile(old_zip) as archive:
        refs = {f"readme/{name}": archive.read(f"readme/{name}").replace(b"Beta 0.2.1", b"Beta 0.3.0", 1)
                for name in DOC_NAMES}
        refs["readme/OBSOLETE_FILES.json"] = archive.read("readme/OBSOLETE_FILES.json")
    prior.require(all(b"Beta 0.3.0" in refs[f"readme/{name}"] for name in DOC_NAMES),
                  "Unexpected guide headings")
    manual = "readme/MANUAL_CLEANUP_INSTRUCTIONS.md"
    stack = dict(prior.STACK, ArchiveXL=base["archivexl_version"])
    refs[manual] = refs[manual].replace(b"ArchiveXL 1.28.0", f"ArchiveXL {stack['ArchiveXL']}".encode(), 1)
    compatibility = reference["required_compatibility"]
    before, after = (s.replace(b"\n", b"\r\n") for s in re.findall(rb"```reds\n(.*?)\n```", refs[manual], re.S))
    original = prior.plain(ROOT / "prealpha/computer_overlay_co1/candidate_02/original/SetupNewTab.reds").read_bytes()
    prior.require(prior.digest(original) == compatibility["supported_original_sha256"] and original.count(before) == 1 and
                  prior.digest(original.replace(before, after)) == compatibility["patched_sha256"],
                  "Atelier example does not reproduce the recorded correction")
    obsolete = json.loads(refs["readme/OBSOLETE_FILES.json"])["files"]
    retained = {r["path"].casefold() for r in rows + base["required_files"]}
    prior.require(len(obsolete) == 124 and not retained.intersection(r["path"].casefold() for r in obsolete),
                  "Unexpected obsolete-file catalogue")
    refs["readme/FILES.json"] = prior.json_bytes({"release": VERSION, "file_count": 51, "files": rows,
        "tested_stack": stack, "required_compatibility": compatibility})
    return refs


def main():
    base, game, donor, reference, assets = inputs()
    work = prior.plain(OUTPUT / "qualification")
    work.mkdir(parents=True, exist_ok=False)
    overlay = work / Path(S23).name
    prior.create_file(overlay, marker_overlay(donor))
    build.REDS = S23
    full = build.compile_overlay(overlay, work / "full_compile")
    new_row = {"path": S23, "bytes": overlay.stat().st_size, "sha256": prior.file_sha(overlay)}
    rows = [new_row if row["path"] == S23 else row for row in base["core_files"]]
    core = {row["path"]: row for row in rows}
    prior.require(full["source_after"][S23] == new_row["sha256"], "Wrong compiled script")
    docs = release_references(base, rows, reference)
    staged = work / ZIP_NAME
    with zipfile.ZipFile(staged, "x") as zip_out:
        for name in sorted(core.keys() | docs.keys()):
            if name in core:
                source = overlay if name == S23 else prior.safe(donor, name)
                data = prior.checked_payload(source.read_bytes(), core[name])
            else:
                data = docs[name]
            info = zipfile.ZipInfo(name, (2026, 11, 19, 0, 0, 0))
            info.create_system = 3
            info.external_attr = (stat.S_IFREG | 0o644) << 16
            zip_out.writestr(info, data, compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
    unpacked = work / "core"
    prior.verify_zip(staged, rows, docs, unpack_to=unpacked)
    prior.check_files(unpacked, rows)
    packaged_compile = prior.compile_release(game, unpacked, rows, work,
        {"staged": full["source_after"], "input_pins": full["auxiliary_inputs"]})
    prior.check_files(game, base["core_files"] + base["required_files"] + base["archivexl_files"] + base["ifp_files"])
    final = prior.plain(OUTPUT / ZIP_NAME)
    staged.rename(final)
    digest = prior.file_sha(final)
    prior.verify_zip(final, rows, docs)
    prior.create_file(OUTPUT / f"{ZIP_NAME}.sha256", f"{digest}  {ZIP_NAME}\n".encode("ascii"))
    result = {"status": "PASS", "release": VERSION, "zip": ZIP_NAME, "zip_bytes": final.stat().st_size,
        "zip_sha256": digest, "entries": 55, "core_files": 51, "installed_baseline_sha256": BASE_SHA,
        "changed_core_paths": [S23], "archive_payloads": assets["members"], "archive_sha256": assets["archive_sha256"],
        "full_compile_sha256": prior.file_sha(work / "full_compile/assessment.json"),
        "registered_sources": full["registered_sources"], "release_compile": packaged_compile,
        "atelier_example_hash_verified": True, "gameplay": {"raymond_autosave_2": "user_confirmed_on_baseline",
        "prophet_marker": "pending"}, "game_writes": 0, "save_writes": 0}
    prior.create_file(OUTPUT / "package-verification.json", prior.json_bytes(result))
    print(f"Verified {VERSION} | 55 ZIP entries | SHA-256 {digest}")


if __name__ == "__main__":
    main()
