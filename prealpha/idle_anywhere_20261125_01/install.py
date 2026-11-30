"""Install the original Idle Anywhere ZIP; retain the identical shared elevator script."""
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
WORK = HERE / "work"
PAYLOAD = WORK / "payload"
PREALPHA = HERE.parent
sys.path.insert(0, str(PREALPHA))
from computer_anywhere_activation_20261125_01.install import identity, publish, require
from manage import PWSH, SAVES, external
from build import GAME, plain, read, safe, sha, verify_rows, write
from deploy import closed, snapshot

ZIP = Path.home() / "Downloads/Idle Anywhere 8038 2.4.1 2026-07-31T02-48Z 2w0lw13mH.zip"
ZIP_SHA = "3E26E2BB1FE3BC4252765732849D10A36A309B0303723616017B10A42CB367F8"
ARCHIVE = "archive/pc/mod/IdleAnywhere.archive"
TWEAK = "r6/tweaks/IdleAnywhere.yaml"
NEW = (ARCHIVE, ARCHIVE + ".xl", TWEAK)
SHARED = "r6/scripts/liftcheck.reds"
SLOT = r"base\quest\deceptious_quests\deceptious_quest_05.questphase"
PROP = r"base\quest\deceptious_quests\invisible_entity.ent"
COMPUTER = "archive/pc/mod/ComputerAnywhere.archive"
CORE = "archive/pc/mod/zDeceptiousQuestCore.archive"
TOWER = PREALPHA / "computer_net_20261125_01/installed_manifest.json"
MODS = PREALPHA / "computer_anywhere_20261125_01/installed.json"
TABLET = PREALPHA / "computer_anywhere_activation_20261125_01/installed.json"
MANIFESTS = {
    TOWER: "3E5E4CFFF98126BBAD2C4AAA09D7FA201C156E183C9DFD850EBF9F184CF93156",
    MODS: "679D7B1892DC918DF1C484DEA4DFF44B5062A277BE0CBF13A0DD8ADE952E7EAA",
    TABLET: "413ED073E6DA397F8ED6B27BB93F000EB43795D4F97428A1F0C4399F5B2122AC",
}
QA = HERE / "verification.json"
RECEIPT = HERE / "installed.json"
RECOVERY = WORK / "installation"


def baseline():
    for path, expected in MANIFESTS.items():
        require(sha(path) == expected and Path(read(path)["game_root"]) == GAME, "Different installation manifest")
    tower, mods = read(TOWER), read(MODS)
    managed = tower["core_files"] + tower["recap_companion"]
    deps = [r for r in mods["dependencies"] if r["path"].startswith(("archive/pc/mod/", "red4ext/"))]
    verify_rows(GAME, managed + deps + mods["files"] + read(TABLET)["files"])
    return managed


def package():
    plain(ZIP)
    require(sha(ZIP) == ZIP_SHA, "Different download")
    with ZipFile(ZIP) as z:
        members = [m.filename for m in z.infolist() if not m.is_dir()]
        require(sorted(members) == sorted((*NEW, SHARED)), "Unexpected ZIP contents")
        rows = []
        for name in (*NEW, SHARED):
            data = z.read(name)
            rows.append(dict(path=name, bytes=len(data), sha256=hashlib.sha256(data).hexdigest().upper()))
    verify_rows(PAYLOAD, rows)
    verify_rows(GAME, rows[-1:])
    return rows


def scan(installed):
    args = [PWSH, "-NoProfile", "-File", HERE / "inspect.ps1"]
    result = subprocess.run(args + (["-Installed"] if installed else []), capture_output=True,
                            encoding="utf-8", errors="replace", timeout=180, creationflags=subprocess.CREATE_NO_WINDOW)
    require(result.returncode == 0, result.stderr or result.stdout)
    return json.loads(result.stdout)


def assets(data, installed):
    members = {p["name"]: p for p in data["packed"]}
    require(len(members) == len(data["packed"]) and len(set(data["xl"])) == 20 and
            set(data["xl"]) <= members.keys(), "Incomplete archive registration")
    require(all(p.endswith(".json") for p in data["xl"] if p != r"base\idleanywhere\idleanywhere.streamingblock") and
            r"base\idleanywhere\idleanywhere.streamingblock" in data["xl"], "Unexpected ArchiveXL registration")
    providers = {(p["name"], p["archive"]): p["sha256"] for p in data["existing"]}
    overlaps = {(name, owner) for name, owner in providers if name in members and owner != ARCHIVE}
    require(overlaps == {(SLOT, CORE), (PROP, COMPUTER)} and providers[PROP, COMPUTER] == members[PROP]["sha256"]
            and members[SLOT]["sha256"] == "5B4119B9A2A4F43F777BB1477803960F5BB5B868999C9435F3CAC2AF533CFBC5"
            and providers[SLOT, CORE] == "1FBD28057733D76C26B14F922CBDD57F9E128D3DFCF3FFEAFD6CF8DA3434ED67",
            "Unexpected provider for an Idle Anywhere resource")
    require(set(data["entities"]) <= set(members) | {name for name, _ in providers}, "Missing food or shared prop")
    if installed:
        require({n: h for (n, a), h in providers.items() if a == ARCHIVE} ==
                {n: p["sha256"] for n, p in members.items()}, "Installed resource bytes changed")
    else:
        require(not any(a == ARCHIVE for _, a in providers), "Archive already installed")
    return len(members)


def check_tweaks():
    def records(path):
        # These author files contain only unindented record names and scalar fields.
        values = {}
        for line in path.read_text(encoding="utf-8-sig").splitlines():
            if not line.strip():
                continue
            if line[0].isspace():
                field, value = line.strip().split(": ", 1)
                require(field not in values[name], "Duplicate field")
                values[name][field] = value
            else:
                require(re.fullmatch(r"Props\.\w+:", line) is not None, "Unexpected record")
                name = line[:-1]
                require(name not in values, "Duplicate record")
                values[name] = {}
        return values

    candidate = records(safe(PAYLOAD, TWEAK))
    current_file = safe(GAME, "r6/tweaks/ComputerAnywhere.yaml")
    current = records(current_file)
    require(len(candidate) == 7 and candidate["Props.distance_tester"] == current["Props.distance_tester"],
            "Shared distance prop differs")
    pattern = re.compile(r"^(?:" + "|".join(map(re.escape, candidate)) + r")\s*:", re.M)
    for f in safe(GAME, "r6/tweaks").rglob("*"):
        if f.suffix.lower() not in (".yaml", ".yml") or f == safe(GAME, TWEAK):
            continue
        matches = pattern.findall(f.read_text(encoding="utf-8-sig"))
        require(not matches or (f == current_file and matches == ["Props.distance_tester:"]), "Other tweak provider at " + str(f))


def recover(game, journal, allowed, guard):
    # Validate all published files before removing any. Keep a shared script and
    # any replacement made by another installer, even if it has identical bytes.
    targets = []
    for p in sorted(journal.glob("intent-*.json"), reverse=True):
        record = read(p)
        require(record["path"] in allowed and re.fullmatch(r"archive/pc/mod/\.ptfr-tablet-[0-9a-f]{32}\.tmp",
                                                           record["temporary"]), "Invalid recovery intent")
        for name in (record["path"], record["temporary"]):
            f = safe(game, name)
            if os.path.lexists(f):
                require(identity(f) == record["identity"] and (name == record["temporary"] or sha(f) == record["sha256"]),
                        "Independent change at " + name)
                targets.append((f, record))
    for f, record in targets:
        guard()
        require(identity(f) == record["identity"] and (f.suffix == ".tmp" or sha(f) == record["sha256"]),
                "Independent change during recovery")
        f.unlink()


def fixtures(rows):
    for cut in range(len(rows) + 1):
        root = WORK / "fixtures" / str(cut)
        game, journal = root / "game", root / "journal"
        for name in (*NEW, SHARED):
            safe(game, name).parent.mkdir(parents=True, exist_ok=True)
        safe(game, SHARED).write_bytes(b"shared")
        journal.mkdir(exist_ok=False)
        try:
            publish(game, PAYLOAD, rows, journal, lambda: None, interrupt_after=cut)
        except InterruptedError:
            require(cut > 0, "Unexpected interruption")
        else:
            verify_rows(game, rows)
        recover(game, journal, NEW, lambda: None)
        require(not any(safe(game, p).exists() for p in NEW) and safe(game, SHARED).read_bytes() == b"shared",
                "Recovery changed the wrong files")


def verify():
    rows = package()
    baseline()
    check_tweaks()
    members = assets(read(WORK / "before_scan.json"), False)
    fixtures(rows[:-1])
    write(QA, dict(download=ZIP_SHA, files=rows, archive_resources=members, xl_references=20, tweak_records=7,
                   scan_sha256=sha(WORK / "before_scan.json"), shared_script=SHARED, identical_shared_prop=PROP,
                   quest_core_slot=SLOT, recovery_cases=4))


def install():
    closed()
    managed, rows = baseline(), package()
    qa = read(QA)
    require(qa["download"] == ZIP_SHA and qa["files"] == rows and qa["scan_sha256"] == sha(WORK / "before_scan.json")
            and not RECEIPT.exists(), "Verification or installation state changed")
    before = scan(False)
    assets(before, False)
    require(before == read(WORK / "before_scan.json"), "Provider inventory changed")
    check_tweaks()
    owned = {r["path"] for r in managed} | set(NEW)
    saves, other = snapshot(SAVES), external(owned)
    closed()
    plain(RECOVERY)
    RECOVERY.mkdir(exist_ok=False)
    write(RECOVERY / "before.json", dict(saves=saves, other=other, managed=managed))
    try:
        publish(GAME, PAYLOAD, rows[:-1], RECOVERY, closed)
        verify_rows(GAME, rows)
        post = scan(True)
        assets(post, True)
        require(post["archives"] == before["archives"] + 1 and
                [p for p in post["existing"] if p["archive"] != ARCHIVE] == before["existing"], "Provider delta")
        baseline()
        require(snapshot(SAVES) == saves and external(owned) == other, "Save or external mod changed")
        closed()
        write(RECEIPT, dict(status="INSTALLED_VERIFIED", game_root=str(GAME), version="2.4.1", zip_sha256=ZIP_SHA,
                            files=rows[:-1], reused=rows[-1:], archive_resources=qa["archive_resources"],
                            existing_archives_checked=before["archives"], managed_verified=len(managed),
                            external_preserved=len(other), saves_preserved=len(saves), qa_sha256=sha(QA),
                            gameplay="pending", save_writes=0))
    except Exception:
        recover(GAME, RECOVERY, NEW, closed)
        raise
    print(f"Verified three new files, one existing script, {len(managed)} Tower files, {len(other)} external files and links, and {len(saves)} save files.")


def rollback():
    closed()
    receipt = read(RECEIPT)
    require(tuple(r["path"] for r in receipt["files"]) == NEW and receipt["qa_sha256"] == sha(QA), "Receipt mismatch")
    verify_rows(GAME, receipt["files"] + receipt["reused"])
    recover(GAME, RECOVERY, NEW, closed)


if __name__ == "__main__":
    {"verify": verify, "install": install, "rollback": rollback}[sys.argv[1]]()
