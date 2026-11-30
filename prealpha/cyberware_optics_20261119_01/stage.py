"""Stage the cyberware handoff and zoom-only fix over the installed v0.3.0-beta."""
from pathlib import Path
import shutil
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(ROOT / "prealpha/misty_rooftop_seat_20261117_01"))
import build

BASE = ROOT / "release/v0.3.0-beta/installed_manifest.json"
BASE_SHA = "5724550FAAE18C051D959EDA7BE0C9CA48AADC6BB1EFECB19DC6C312EACE34FC"
BASE_CORE_SHA = "E4A2B339959826FB7D506E18642B0CCA2B2A334076398DE36CD022B5C3AF121D"
R1 = "r6/scripts/PTFR_Consolidated/PTFR_RestrictionsR1.reds"


def overlay(source):
    def replace(old, new):
        nonlocal source
        if source.count(old) != 1:
            raise ValueError(f"Unexpected source anchor: {old}")
        source = source.replace(old, new, 1)

    replace("""    let pending = 0;
    if IsDefined(data) && CyberwarePolicy.Active(player) { pending = ArraySize(data.PTFRPendingCyberwareRemoval()); }
    return "Cyberware mode=" + ToString(this.mode) + " pending removal=" + ToString(pending) +""",
            """    let pending: array<ItemID>;
    if IsDefined(data) && CyberwarePolicy.Active(player) { pending = data.PTFRPendingCyberwareRemoval(); }
    return "Cyberware mode=" + ToString(this.mode) + " pending removal=" + ToString(ArraySize(pending)) +""")
    replace('      if data.PTFRCyberwareTreatmentReady() { this.ReportRefundReadiness(); }',
            '      if effectsReady { this.ReportRefundReadiness(); }')
    replace('this.treatmentHandoff >= 1 && ArraySize(ids) == 0 && data.PTFRCyberwareTreatmentReady() &&',
            'this.treatmentHandoff >= 1 && ArraySize(ids) == 0 && data.PTFRCyberwareEffectsReady() &&')
    replace('if Equals(data.category, gamedataEquipmentArea.EyesCW) { note = "Basic Kiroshi Optics remain functional. Other optics are disabled."; }',
            'if Equals(data.category, gamedataEquipmentArea.EyesCW) { note = "Equipped optics retain zoom. Basic Kiroshi Optics can be fitted."; }')
    replace("""    if Equals(area, gamedataEquipmentArea.EyesCW) && CyberwareTreatmentSettings.BasicKiroshi(record) {
      return CyberwareTreatment.Functional;
    }""", """    if Equals(area, gamedataEquipmentArea.EyesCW) && CyberwareTreatmentSettings.BasicKiroshi(record) {
      return CyberwareTreatment.Limited;
    }""")
    replace('  public let retained: ref<gameStatModifierData>;',
            '  public let retained: ref<gameStatModifierData>;\n  public let opticZoom: Float;')
    replace("""@addMethod(EquipmentSystemPlayerData)
private final func PTFRCyberwareRestoreStarted() -> Void {""",
            (HERE / "optics.reds.inc").read_text().rstrip() + """

@addMethod(EquipmentSystemPlayerData)
private final func PTFRCyberwareRestoreStarted() -> Void {
  this.PTFRClearOpticZoom();""")
    replace("""  treatment.id = id;
  if Equals(CyberwareTreatmentSettings.Level(id), CyberwareTreatment.Limited) {""",
            """  treatment.id = id;
  if Equals(EquipmentSystem.GetEquipAreaType(id), gamedataEquipmentArea.EyesCW) {
    treatment.opticZoom = this.PTFRReadOpticZoom(item, Cast<StatsObjectID>(this.m_owner.GetEntityID()));
  } else if Equals(CyberwareTreatmentSettings.Level(id), CyberwareTreatment.Limited) {""")
    replace("""  if !ok { this.ptfrEffectsVerified = false; return false; }
  let residual = this.PTFRResidualCyberwarePackage(ids);""",
            """  let opticsReady = this.PTFRRefreshOpticZoom(ids);
  if !ok || !opticsReady {
    this.ptfrEffectsVerified = false;
    if !opticsReady { this.PTFRNoteTreatmentStatus("Waiting for native optical zoom modifiers"); }
    return false;
  }
  let residual = this.PTFRResidualCyberwarePackage(ids);""")
    replace("""    ArrayErase(this.ptfrTreated, index);
  }
  this.ptfrEffectsVerified = false;
  ArrayRemove(this.ptfrSkippedPackages, id);""",
            """    let wasOptic = this.ptfrTreated[index].opticZoom > 0.00;
    ArrayErase(this.ptfrTreated, index);
    if wasOptic {
      let installed = this.PTFRInstalledCyberware();
      this.PTFRRefreshOpticZoom(installed);
    }
  }
  this.ptfrEffectsVerified = false;
  ArrayRemove(this.ptfrSkippedPackages, id);""")
    return source


def main():
    if build.sha(BASE) != BASE_SHA:
        raise RuntimeError("Installed beta manifest changed")
    base = build.read(BASE)
    core = Path(base["core_manifest"])
    if build.sha(core) != BASE_CORE_SHA or build.read(core)["core_files"] != base["core_files"]:
        raise RuntimeError("Wrong installed beta core")
    protected = base["required_files"] + base["archivexl_files"] + base["ifp_files"]
    build.verify_rows(build.GAME, base["core_files"] + protected)
    if build.sha(build.safe(build.GAME, build.EXE)) != build.EXE_SHA:
        raise RuntimeError("Unexpected native game version")
    original = build.safe(build.GAME, R1)
    raw = original.read_bytes()
    newline = b"\r\n" if b"\r\n" in raw else b"\n"
    updated = overlay(raw.decode().replace("\r\n", "\n")).encode().replace(b"\n", newline)
    work = HERE / "work/stage_01"
    work.mkdir(parents=True, exist_ok=False)
    source = work / Path(R1).name
    source.write_bytes(updated)
    build.REDS = R1
    compile_path = work / "compile/assessment.json"
    result = build.compile_overlay(source, compile_path.parent)
    candidate = HERE / "candidate_01"
    candidate.mkdir(exist_ok=False)
    package = candidate / "package"
    rows = []
    for old in base["core_files"]:
        name = old["path"]
        target = build.safe(package, name)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source if name == R1 else build.safe(build.GAME, name), target)
        new = build.row(package, name)
        if (new != old) != (name == R1):
            raise RuntimeError(f"Unexpected staged change: {name}")
        rows.append(new)
    build.verify_rows(build.GAME, base["core_files"] + protected)
    build.verify_rows(package, rows)
    build.write(candidate / "core_manifest.json", {"status": "STAGED_OFFLINE", "baseline_sha256": BASE_SHA,
        "predecessor_candidate_sha256": BASE_CORE_SHA, "core_files": rows, "changed_paths": [R1],
        "compile_assessment_sha256": build.sha(compile_path), "registered_sources": result["registered_sources"],
        "gameplay": "pending", "game_writes": 0, "save_writes": 0})
    print(f"Staged 51 Core files and compiled {result['registered_sources']} sources.")


if __name__ == "__main__":
    main()
