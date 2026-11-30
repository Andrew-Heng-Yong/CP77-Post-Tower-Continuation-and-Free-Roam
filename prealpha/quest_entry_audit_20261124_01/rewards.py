"""Bind the scoped reward journals to the current native writer phases."""
import sqlite3
from inputs import HERE, ROOT, POLICY, read, write

providers = read(HERE / "reward_providers.json")["rows"]
db = ROOT / "prealpha/quest_resume_registry_20261112_01/registry_02/registry.sqlite3"
rows = []
with sqlite3.connect(db.as_uri() + "?mode=ro", uri=True) as conn:
    for item in read(POLICY)["decision_registry"]:
        if item["decision"] != "SEPARATE_SCOPE" or not (item["id"].endswith("_reward") or item["id"] == "archer_bandit"):
            continue
        writers = []
        for provider in providers:
            sites = list(conn.execute("SELECT j.graph,j.node FROM journals j JOIN resources r USING(rid) "
                                      "WHERE r.depot=? AND r.sha256=? AND j.path=? AND j.operation='WRITE'",
                                      (provider["depot"], provider["sha256"], item["journal_path"])))
            if sites:
                writers.append(dict(depot=provider["depot"], provider=provider["provider"], sha256=provider["sha256"], sites=sites))
        assert writers, item["id"]
        rows.append(dict(id=item["id"], title=item["title"], journal=item["journal_path"], writers=writers))
assert len(rows) == 8
write(HERE / "reward_writers.json", dict(scope="Seven district awards and Quartz Bandit. Matching native journal writers only. Requires separate earned-owner and actual delivery review.", rows=rows))
