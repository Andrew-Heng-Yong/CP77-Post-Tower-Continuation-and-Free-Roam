"""Build a private native recap with the cab scene's authored VO timings."""
import copy
import hashlib
import json
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
WS = HERE.parents[1]
WORK = HERE / "work"
DEPOT = r"towercontinued\ui\startup_recap"
STEM = "arasaka"
IDS = tuple(range(13057, 15106, 256))
PINS = {
    ".inkwidget": "33C17C94ABC4C3393D125094A9017B1B8F9E95A6338A06C6C866CC60B73903FD",
    ".inkanim": "91CF76A6F19389F87623C1333113739AD99DF2B0C361C0827ACB6DEA884856CC",
    ".inkatlas": "CCA9147CEB1249FB63B899E8BAEEE8C8E2AD36295162886B6871FEE4F582B4D9",
}

def walk(x):
    if isinstance(x, dict):
        yield x
        for child in x.values():
            yield from walk(child)
    elif isinstance(x, list):
        for child in x:
            yield from walk(child)

def documents():
    result = {}
    for ext, digest in PINS.items():
        path, = (WORK / "native").rglob("*" + ext)
        assert hashlib.sha256(path.read_bytes()).hexdigest().upper() == digest
        result[ext] = json.loads(path.with_suffix(ext + ".json").read_text(encoding="utf-8-sig"))
    return result

def prepare():
    source = WORK / "source"
    source.mkdir(exist_ok=True)
    scene = WS / "research/q307_extracted/json/ep1/quest/main_quests/q307/scenes/q307_04_cabride.scene.json"
    raw_scene = WS / "research/q307_extracted/raw/ep1/quest/main_quests/q307/scenes/q307_04_cabride.scene"
    assert hashlib.sha256(raw_scene.read_bytes()).hexdigest().upper() == "A8A0E38D8BA90B4F35BFB879DAFDAEE51DBD6598194E4E561ED80004A9E98B37"
    scene = json.loads(scene.read_text(encoding="utf-8-sig"))["Data"]["RootChunk"]
    speakers = {x["actorId"]["id"]: x["actorName"] for x in scene["actors"]}
    lines = {x["itemId"]["id"]: x for x in scene["screenplayStore"]["lines"]}
    cues = sorted((e for e in walk(scene["sceneGraph"]) if e.get("$type") == "scnDialogLineEvent" and e["screenplayLineId"]["id"] in IDS), key=lambda e: e["startTime"])
    assert tuple(e["screenplayLineId"]["id"] for e in cues) == IDS
    docs = documents()
    atlas, anim, widget = (docs[e]["Data"]["RootChunk"] for e in (".inkatlas", ".inkanim", ".inkwidget"))
    name = lambda ext: DEPOT + "\\" + STEM + ext
    for slot in atlas["slots"]["Elements"]:
        slot["texture"]["DepotPath"]["$value"] = name(".xbm")
    item, = widget["libraryItems"]
    item["name"]["$value"] = "ptfr_arasaka"
    instance, = item["packageData"]["Data"]["Chunks"]
    for version in (item["package"]["Data"]["File"]["RootChunk"], instance):
        children = version["rootWidget"]["Data"]["children"]["Data"]["children"]
        picture, = [c for c in children if c["Data"]["name"]["$value"] == "shot1"]
        picture["Data"]["textureAtlas"]["DepotPath"]["$value"] = name(".inkatlas")
        children[:] = [picture]
    widget["animationLibraryResRef"]["DepotPath"]["$value"] = name(".inkanim")
    widget["externalDependenciesForInternalItems"] = [copy.deepcopy(picture["Data"]["textureAtlas"])]
    sequences = {s["Data"]["name"]["$value"]: s["Data"] for s in anim["sequences"]}
    for key in ("shot_01_animation", "shot_01_animation_02"):
        seq = sequences[key]
        original = [i["Data"] for d in seq["definitions"] for i in d["Data"]["interpolators"]]
        length = max(i["startDelay"] + i["duration"] for i in original)
        seq["definitions"] = seq["definitions"][:1]
        seq["targets"] = seq["targets"][:1]
        definition = seq["definitions"][0]["Data"]
        prop = definition["interpolators"][0]["Data"]
        assert prop["$type"] == "inkanimTransparencyInterpolator" and seq["targets"][0]["Data"]["path"] == [0]
        prop.update(startDelay=0, duration=length, startValue=1, endValue=1)
        definition["interpolators"] = definition["interpolators"][:1]
        definition["events"] = []
    events = sequences["vo_track"]["definitions"][0]["Data"]["events"]
    template = copy.deepcopy(events[0])
    events.clear()
    proof = []
    for i, cue in enumerate(cues):
        line = lines[cue["screenplayLineId"]["id"]]
        speaker = speakers[line["speaker"]["id"]]
        loc = int(line["locstringId"]["ruid"])
        event = copy.deepcopy(template)
        event["HandleId"] = str(100+i)
        event["Data"].update(VOLine=f"{loc:016X}", startTime=cue["startTime"]/1000,
                             speakerName={"radio_host1":"LocKey#34574","radio_host2":"LocKey#91556"}[speaker])
        events.append(event)
        proof.append(dict(speaker=speaker, voice=event["Data"]["VOLine"], start_ms=cue["startTime"], duration_ms=cue["duration"]))
    for ext, doc in docs.items():
        (source / (STEM + ext + ".json")).write_text(json.dumps(doc), encoding="utf-8")
    (WORK / "cues.json").write_text(json.dumps(proof, indent=2), encoding="utf-8")
    with Image.open(WS / "yorinobu2.webp") as image:
        assert image.size == (1000,563)
        image.convert("RGB").resize((1024,576), Image.Resampling.LANCZOS).save(source / "arasaka.png")

if __name__ == "__main__":
    prepare()
