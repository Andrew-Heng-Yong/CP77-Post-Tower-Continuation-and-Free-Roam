"""Pin the live files and generate the names to look up in the save."""
import hashlib
import json
from pathlib import Path
import re

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
WORK = HERE / "work"
BASE = HERE.parent / "kerry_front_door_20261124_01/installed_manifest.json"
POLICY = ROOT / "research/gig_restoration/lore_whitelists_v6_3_prophet_exclusion.json"


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest().upper()


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def write(path, data):
    with path.open("x", encoding="utf-8", newline="\n") as stream:
        json.dump(data, stream, indent=2, ensure_ascii=False)
        stream.write("\n")


def prepare():
    assert sha(BASE) == "5D1BC5CE517A7810310BF7FC8C7FC064F98BFC0852ECAF73B14D0B3CA6FF451E"
    assert sha(POLICY) == read(POLICY.parent / "lore_whitelist_current.json")["sha256"]
    m = read(BASE)
    game = Path(m["game_root"])
    source = Path(m["archive_source"])
    managed = m["core_files"] + m["recap_companion"]
    assert len(managed) == 53 and all(sha(game / r["path"]) == r["sha256"] for r in managed)
    files = sorted(f for f in source.rglob("*") if f.is_file())
    assert len(files) == 1780
    WORK.mkdir(exist_ok=True)
    names = set()
    for p in files:
        if p.suffix in (".questphase", ".scene", ".quest"):
            names.update(re.findall(rb"(?:^|\x00)([a-zA-Z][0-9a-zA-Z_]{2,120})(?=\x00)", p.read_bytes()))
    for r in managed:
        if r["path"].endswith((".reds", ".lua")):
            names.update(re.findall(rb'["\']([A-Za-z][A-Za-z_0-9]{2,120})["\']', (game / r["path"]).read_bytes()))
    with (WORK / "fact_names.txt").open("x", encoding="ascii") as f:
        f.writelines(n.decode() + "\n" for n in sorted(names))
    write(WORK / "source.json", {str(p.relative_to(source)): sha(p) for p in files})
    print(len(managed), "managed files verified,", len(names), "candidate fact names")


if __name__ == "__main__":
    prepare()
