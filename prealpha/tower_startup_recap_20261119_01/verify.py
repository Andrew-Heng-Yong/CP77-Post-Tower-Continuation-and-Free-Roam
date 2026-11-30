"""Verify the serialized UI, engine selection hooks, and native save reader."""
import json
import subprocess
from pathlib import Path

from PIL import Image, ImageChops

from media import DEPOT, WORK, walk
from stage_recap import BASE, HERE, TWEAK_TEXT, build

def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))

def verify_media():
    source = WORK / "source"
    loaded = {ext:read(source / ("readback."+ext+".json"))["Data"]["RootChunk"] for ext in ("inkwidget","inkanim","inkatlas")}
    cues = read(WORK/"cues.json")
    widget = loaded["inkwidget"]
    item, = widget["libraryItems"]
    tree = item["package"]["Data"]["File"]["RootChunk"]["rootWidget"]["Data"]
    picture, = tree["children"]["Data"]["children"]
    picture = picture["Data"]
    packed_instance, = item["packageData"]["Data"]["Chunks"]
    packed_picture, = packed_instance["rootWidget"]["Data"]["children"]["Data"]["children"]
    assert packed_picture["Data"]["textureAtlas"]["DepotPath"] == picture["textureAtlas"]["DepotPath"]
    assert packed_picture["Data"]["texturePart"] == picture["texturePart"]
    atlas = loaded["inkatlas"]
    assert picture["$type"] == "inkImageWidget" and picture["parentWidget"].get("HandleRefId") == "0" and picture["opacity"] == 1
    assert picture["textureAtlas"]["DepotPath"]["$value"] == DEPOT+"\\arasaka.inkatlas"
    assert widget["animationLibraryResRef"]["DepotPath"]["$value"] == DEPOT+"\\arasaka.inkanim"
    for slot in atlas["slots"]["Elements"]:
        assert slot["texture"]["DepotPath"]["$value"] == DEPOT+"\\arasaka.xbm"
        part, = slot["parts"]
        assert part["partName"] == picture["texturePart"] and part["clippingRectInUVCoords"] == {
            "$type":"RectF","Bottom":1,"Left":0,"Right":1,"Top":0}
    assert len(atlas["slots"]["Elements"]) == 3
    stock = read(WORK/"stock-record.json")
    sequences = {v["Data"]["name"]["$value"]:v["Data"] for v in loaded["inkanim"]["sequences"]}
    for phase in ("first", "second", "third"):
        assert stock[phase+"AnimLibraryName"] == "ls_05a"
        assert phase+"AnimLibraryName: "+item["name"]["$value"] in TWEAK_TEXT
        assert stock[phase+"AnimName"] in sequences
    assert stock["loopAnimName"] in sequences and stock["voTrackAnimName"] == "vo_track"
    assert picture["visible"] == 1
    for name, seq in sequences.items():
        definition, = seq["definitions"]; definition = definition["Data"]
        target, = seq["targets"]
        assert target["Data"]["path"] == [0]
        if name != stock["voTrackAnimName"]:
            prop, = definition["interpolators"]
            assert prop["Data"]["startValue"] == prop["Data"]["endValue"] == 1 and not definition["events"]
            continue
        events = [entry["Data"] for entry in definition["events"]]
        assert len(events) == len(cues) == 9
        for e,c in zip(events,cues,strict=True):
            key = "LocKey#34574" if c["speaker"] == "radio_host1" else "LocKey#91556"
            assert e["$type"] == "inkanimPlayVOEvent" and e["VOLine"] == c["voice"] and e["speakerName"] == key
            assert abs(e["startTime"]*1000 - c["start_ms"]) < 0.01
    refs = {v["$value"] for res in loaded.values() for v in walk(res) if v.get("$type") == "ResourcePath" and v.get("$storage")=="string"}
    assert refs == {DEPOT+"\\arasaka."+ext for ext in ("inkanim","inkatlas","xbm")}
    with Image.open(source / "arasaka.png") as src, Image.open(source / "readback.png") as raw:
        # RED UI textures have bottom-up storage (also visible in the vanilla Cynosure logo).
        back = raw.convert("RGB").transpose(Image.Transpose.FLIP_TOP_BOTTOM)
        assert src.size == back.size == (1024,576) and not ImageChops.difference(src.convert("RGB"), back).getbbox()
    return dict(picture="yorinobu2.webp", decoded_pixels="exact", shots=3, voice_cues=len(cues),
                last_line_ends_ms=cues[-1]["start_ms"]+cues[-1]["duration_ms"])

def check_routes(attempt):
    code = (WORK/("compile_"+attempt)/"readback.script").read_text(encoding="utf-8")
    start = code.index("class PTFR.LoadingCoverLC1.StartupRecap")
    service = code[start:code.index("\n}", start)]
    for part in ('n"Session/Start"', 'n"OnStarted", true', "event.IsPreGame()", "event.IsRestored()",
                 "this.loadedSave = true", "this.loadedSave = false", "menu.GetSystemRequestsHandler().IsPreGame()",
                 "gameuiSaveHandlingController.PTFRClassifyRecapSlot(folder)", 't"InitLoadingScreen.PTFRArasakaRecap"',
                 "menu.SetNextInitialLoadingScreen", "this.overridePending = false"):
        assert part in service, part
    assert "public static native func PTFRClassifyRecapSlot(slot: String) -> Int32" in code
    for part in ("this.ptfrRecapFirstFolder", "controller.PTFRRecapName()", "controller.PTFRRecapSetID(original",
                 "if controller.IsModded()", "LoadLastCheckpoint(false)", "this.LoadModdedSave(0)",
                 "this.m_saveToLoadID = controller.GetInitialLoadingID()", "this.PreSpawnInitialLoadingScreen(this.m_saveToLoadID)"):
        assert part in code, part

def verify_saves():
    b = build.read(BASE)
    root = Path(b["save_root"])
    expected = {"AutoSave-13":False, "ManualSave-32":True, "AutoSave-16":True}
    independent = {v["slot"]:v for v in read(WORK/"wk-facts.json")["rows"]}
    checker = WORK/"native-build/CheckSave.exe"
    results = {}
    for slot, required in expected.items():
        item = independent[slot]
        path = root/slot/"sav.dat"
        facts = item["facts"]
        active = all(facts[n] and set(facts[n])=={1} for n in ("PostTowerFreeRoamActive","q307_done")) and not any(facts["q307_active"])
        assert active == required and build.sha(path) == item["sha256"]
        actual = subprocess.check_output([checker, path],text=True).strip()
        assert actual == ("post-Tower" if required else "vanilla") and build.sha(path)==item["sha256"]
        results[slot] = dict(selection=actual, sha256=item["sha256"])
    damaged = WORK/"truncated-save.test"
    damaged.write_bytes(b"VASC"+bytes(180))
    assert subprocess.run([checker, damaged], capture_output=True).returncode == 2
    (WORK/"save-check.json").write_text(json.dumps(results,indent=2), encoding="utf-8")

if __name__=="__main__":
    import sys
    verify_saves()
    check_routes(sys.argv[1])
    print(verify_media())
