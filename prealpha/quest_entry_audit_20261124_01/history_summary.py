from pathlib import Path
from inputs import BASE, HERE, POLICY, WORK, read, sha, write


def scalar(v):
    while isinstance(v, dict) and "$value" in v:
        v = v["$value"]
    return v


def summarize():
    root = Path(read(BASE)["game_root"]) / "bin/x64/plugins/cyber_engine_tweaks/mods/PTFR_HistorySnapshotHS1"
    selected = {r["id"]: r for r in read(POLICY)["decision_registry"] if r["decision"] == "INCLUDE"}
    channels = {}
    for channel, name in ((1, "SnapshotStateHS1"), (3, "CaptureArchiveHS3")):
        system = read(WORK / f"history/PTFR.HistorySnapshotHS1.{name}.json")
        filename = f"snapshot_hs{channel}_{scalar(system['fileToken'])}.json"
        path = root / filename
        snap = read(path)
        assert snap["catalogue"] == scalar(system["catalogue"]) and snap["revision"] == scalar(system["revision"])
        assert snap["schema"] == channel
        meta = dict(file=filename, sha256=sha(path), revision=snap["revision"], origin=snap["origin"])
        if channel == 1:
            assert snap["origin"] == scalar(system["origin"])
            meta["roots"] = {r["definition"]["id"]: dict(state=r["states"][0], stable=r["stable"])
                             for r in snap["rows"] if r["definition"]["id"] in selected}
        else:
            ids = {r["journal_path"]: k for k, r in selected.items()}
            meta["roots"] = {ids[r["definition"]["path"]]: dict(state=r["state"], stable=r["stable"])
                             for r in snap["rows"] if r["definition"].get("path") in ids and
                             r["definition"].get("class") == "gameJournalQuest"}
            meta["imported_global"] = bool(scalar(system.get("importedGlobalHS4", False)))
        channels[str(channel)] = meta
    write(HERE / "history_roots.json", dict(slot="AutoSave-10", save_sha256=read(HERE / "save.json")["sha256"], channels=channels,
        limits="Both file tokens came from the audited save. HS3 can be globally imported. These roots are evidence about the recorded snapshots. Live readiness, active history selection and eligibility of individual objectives have additional gates."))


if __name__ == "__main__":
    summarize()
