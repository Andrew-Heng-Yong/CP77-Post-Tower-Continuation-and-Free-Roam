"""Prepare the indexed entry graph and phone support inputs for an installed-archive readback."""
from pathlib import Path
import hashlib
import json
import re
import sqlite3

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
REG = ROOT / "prealpha/quest_resume_registry_20261112_01"
BASE = ROOT / "prealpha/kerry_front_door_20261124_01/installed_manifest.json"
GAME = Path(json.loads(BASE.read_bytes())["game_root"])
SOURCE = Path(json.loads(BASE.read_bytes())["archive_source"])
XL = GAME / "archive/pc/mod/zzzz_PTFR_Combined.archive.xl"
HISTORY = ROOT / "diagnostics/sidejob_entry_phone_audit_20261026_01"
WORK = HERE / "work"


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest().upper()


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def write(path, obj):
    with path.open("x", encoding="utf-8", newline="\n") as stream:
        json.dump(obj, stream, ensure_ascii=False, indent=2)
        stream.write("\n")


def db(path):
    con = sqlite3.connect(path.resolve().as_uri() + "?mode=ro", uri=True)
    con.row_factory = sqlite3.Row
    return con


def preparation():
    WORK.mkdir(exist_ok=True)
    core = read(BASE)["core_files"]
    assert sha(XL) == next(r["sha256"] for r in core if r["path"].endswith(".archive.xl"))
    registry, routes = db(REG / "registry_02/registry.sqlite3"), db(REG / "routes_02/routes.sqlite3")
    bindings = re.findall(r"^    - path: (.+)$", XL.read_text(encoding="utf-8-sig"), re.M)
    jobs = [p for p in bindings if re.search(r"\\(?:sidejobs_s\d+|side_job_pilot_s1|resume_rd1|judy_dennis_jd1|phone_support_ph1|phone_merge_ph2|phone_studios_ph3)\\", p)]
    roots = {r["depot"]:r["ordinal"] for r in routes.execute("SELECT * FROM roots")}
    retired = r"towercontinued\resume_rd1\mq007_delivery_boot.questphase"
    assert set(jobs) - roots.keys() == {retired}
    jobs.remove(retired)
    used = {r[0] for p in jobs for r in routes.execute("SELECT DISTINCT rid FROM contexts WHERE root=?",(roots[p],))}
    probes = {}
    for r in registry.execute("SELECT rid,depot,role,sha256 FROM resources"):
        if r["rid"] in used:
            p = r["depot"]
            raw = SOURCE / p
            entry = probes.setdefault(p, dict(depot=p, prior_hashes=[], candidate_hash=sha(raw) if raw.is_file() else None))
            entry["prior_hashes"].append(r["sha256"])
    probes[retired] = dict(depot=retired, prior_hashes=[], candidate_hash=sha(SOURCE / retired))
    write(WORK / "plan.json", dict(roots=jobs, separately_retired=retired, resources=list(probes.values())))
    print(len(jobs), "registrations,", len(probes), "graph resources")


if __name__ == "__main__":
    preparation()
