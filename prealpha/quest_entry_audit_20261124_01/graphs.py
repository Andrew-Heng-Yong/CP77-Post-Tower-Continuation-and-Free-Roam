"""Index compiled entry sockets, local connectivity, child calls and saved waits."""
import binascii
from collections import Counter, defaultdict
from pathlib import Path
import re
import sys

from inputs import BASE, HERE, ROOT, WORK, read, sha, write
sys.path.append(str(ROOT / "prealpha/phone_support_ph1"))
from model import model, walk

FAMILIES = ("sidejob", "side_job", "gig", "native_gigs", "special_gigs", "cyberpsycho", "ncpd_", "courier_", "races_",
            "airdrop_", "dogtown_", "phone_", "paradise", "ncart", "quest_parity", "quest_restoration", "resume_rd", "judy_dennis")
PARENT = r"ep1\quest\ep1.quest"


def registrations():
    m = read(BASE)
    g = Path(m["game_root"])
    native = ROOT / "research/q307_extracted/raw" / PARENT
    native_provider, = [r for r in read(HERE / "providers.json")["rows"] if r["depot"] == PARENT]
    assert sha(native) == native_provider["sha256"]
    native_ids = model(ROOT / "research/q307_extracted/json" / (PARENT + ".json"))["root"]["nodes"]
    paths = []
    for name in ("archive/pc/mod", "mods", "r6/cache/modded"):
        paths.extend(sorted((g / name).rglob("*.xl")))
    files, registers, unsupported = {}, [], []
    for f in paths:
        files[str(f.relative_to(g))] = sha(f)
        text = f.read_text(encoding="utf-8-sig")
        if not re.search(r"^quest:\s*$", text, re.M):
            if PARENT in text:
                unsupported.append(str(f))
            continue
        section = re.split(r"^\w[\w-]*:", text.split("quest:", 1)[1], maxsplit=1, flags=re.M)[0]
        blocks = re.split(r"^    - path:\s*", section, flags=re.M)[1:]
        seen = 0
        for block in blocks:
            if not re.search(r"^      parent: " + re.escape(PARENT) + "$", block, re.M):
                continue
            seen += 1
            assert re.search(r"^        node: \[1\]$", block, re.M) and re.search(r"^        socket: Out$", block, re.M)
            path = block.splitlines()[0].strip()
            registers.append(dict(path=path, id=binascii.crc_hqx((path + ":1").encode(), 65535), source=f.name))
        if seen != section.count(PARENT):
            unsupported.append(str(f))
    counts = Counter(r["id"] for r in registers)
    conflicts = [r for r in registers if counts[r["id"]] > 1 or r["id"] in native_ids]
    log = max((g / "red4ext/plugins/ArchiveXL").glob("ArchiveXL-*.log"), key=lambda f: f.stat().st_mtime_ns)
    content = log.read_text(encoding="utf-8-sig")
    merged = set(re.findall(r'Merged phase "([^"]+)" from "zzzz_PTFR_Combined.archive.xl"', content))
    owned = [r for r in registers if r["source"] == "zzzz_PTFR_Combined.archive.xl"]
    missing = sorted({r["path"] for r in owned} - merged)
    proof = dict(xl_files=files, parent=PARENT, native_parent_sha256=sha(native),
          native_ids=sorted(native_ids), registrations=registers, conflicts=conflicts, unsupported_layouts=unsupported,
          log=log.name, log_sha256=sha(log), merged_from_combined=len(merged), missing_in_log=missing)
    if (HERE / "registrations.json").exists():
        assert read(HERE / "registrations.json") == proof
    else:
        write(HERE / "registrations.json", proof)
    return owned


def index():
    owned = registrations()
    decoded = WORK / "graphs"
    files = sorted(decoded.rglob("*.questphase.json"))
    assert read(decoded / "failures.json") == []
    nodesets, inputs, calls, details = {}, {}, {}, {}
    root_hooks = {r["path"]: r["id"] for r in owned}
    parent_phase = {}
    for file in files:
        depot = str(file.relative_to(decoded))[:-5].lower()
        graphs = model(file)
        for location, graph in graphs.items():
            key = (depot, location)
            nodes = graph["nodes"]
            localinputs = {n["socketName"]["$value"]: i for i, n in nodes.items() if n["$type"] == "questInputNodeDefinition"}
            inputs[key] = localinputs
            nodesets[key] = set(nodes)
            edges = defaultdict(list)
            for src, label, dst, socket in graph["edges"]:
                edges[src].append((label, dst, socket))
            compact = {}
            for i, n in nodes.items():
                val = n.get("phaseResource", {}).get("DepotPath", {}).get("$value")
                child = (val.lower(), "root") if val and val.lower() not in ("0", "none") else (depot, f"{location}/{i}") if f"{location}/{i}" in graphs else None
                if child:
                    parent_phase[(key, i)] = child
                # Exclude the payload of child graphs when recording this node's own effects.
                data = {k: v for k, v in n.items() if k != "phaseGraph"}
                strings = [x for x in walk(data)]
                compact[i] = dict(type=n["$type"], conditions=sorted({x["factName"] for x in strings if "comparisonType" in x and isinstance(x.get("factName"), str)}),
                      journals=sorted({x["realPath"] for x in strings if x.get("realPath")}), child=child)
            details[key] = compact
            for socket, origin in localinputs.items():
                visited, pending, targets = set(), [origin], set()
                while pending:
                    i = pending.pop()
                    if i in visited:
                        continue
                    visited.add(i)
                    for _, dst, input_name in edges[i]:
                        pending.append(dst)
                        if (key, dst) in parent_phase:
                            targets.add((*parent_phase[(key, dst)], input_name))
                calls[(depot, location, socket)] = targets
    stores = read(WORK / "stores.json")
    byid = {r["id"]: r["path"].lower() for r in owned}
    saved = defaultdict(list)
    for h in stores["handlers"]:
        route = list(map(int, h["route"].split("/")))
        if len(route) < 2 or route[0] != 1 or route[1] not in byid:
            continue
        depot = byid[route[1]]
        if (depot, "root") not in inputs:
            continue
        key = (depot, "root")
        for i in route[2:]:
            key = parent_phase.get((key, i))
            if not key:
                break
        n = details.get(key, {}).get(h["node"], {}) if key else {}
        saved[depot].append(dict(route=h["route"], node=h["node"], graph=key, type=n.get("type"), conditions=n.get("conditions"), journals=n.get("journals")))
    results = []
    for r in owned:
        dep = r["path"].lower()
        if not dep.split("\\")[1].startswith(FAMILIES):
            continue
        sockets = sorted(inputs.get((dep, "root"), {}))
        # In1 is the default root input on these additions. Keep exceptions explicit.
        todo = [(dep, "root", "In1")]
        visited, external, unresolved = set(), set(), set()
        while todo:
            target = todo.pop()
            if target in visited:
                continue
            visited.add(target)
            f, loc, sock = target
            if (f, loc) not in inputs:
                external.add(target)
            elif sock not in inputs[(f, loc)]:
                unresolved.add(target)
            else:
                todo.extend(calls[target] - visited)
        results.append(dict(depot=dep, generated_id=r["id"], root_inputs=sockets, reachable_private_inputs=len(visited-external-unresolved),
                       outside_decoded_set=sorted(external), unmatched_inputs=sorted(unresolved), saved_handlers=saved[dep]))
    write(HERE / "graph_index.json", dict(decoded_files=len(files), graphs=len(inputs), indexed_registrations=len(results),
          method="Within-graph structural reachability from named inputs. Branch predicates and child returns are not simulated. Outside-set targets can include native phases. Unmatched CutDestination and other control sockets require manual interpretation.",
          registrations=results))
    print(len(results), "registrations,",len(inputs),"graphs,",sum(len(r["saved_handlers"]) for r in results),"saved handlers")


if __name__ == "__main__":
    index()
