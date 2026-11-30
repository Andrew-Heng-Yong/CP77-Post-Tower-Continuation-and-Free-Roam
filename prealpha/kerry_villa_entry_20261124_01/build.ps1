param([ValidatePattern('^package_[0-9]+$')][string]$Output='package_01')
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'inputs.ps1')
$out = Join-Path $work $Output
$source = Join-Path $prior 'work/package_02/source'
$staged = Join-Path $out 'source'
$package = Join-Path $out 'package'
$inputs = Join-Path $work 'assets'
$review = Join-Path $out 'review'
foreach ($p in $out,$source,$inputs) { Plain $p }
if ((Test-Path -LiteralPath $out) -or @(Get-ChildItem -LiteralPath $source -Recurse -Force -Attributes ReparsePoint).Count) { throw 'Fresh workspace and plain predecessor source required' }
[void][IO.Directory]::CreateDirectory($review)
function CopyMember($from,$to) {
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to))
    [IO.File]::Copy($from,$to,$false)
}
function SetEntryProps($scene,[bool]$enableOriginal) {
    $props = $scene.RootChunk.Props
    $names = @('shower','coffee_mug','guitar','guitar_pick')
    if ($props.Count -ne $names.Count) { throw 'Villa prop inventory changed' }
    for ($i=0; $i -lt $props.Count; $i++) {
        $prop = $props[$i]
        $original = if ($i -lt 2) {'findInNode'} else {'spawnDespawn'}
        $expected = if ($enableOriginal) {'spawnDespawn'} else {$original}
        $flag = if ($enableOriginal) {'False'} else {'True'}
        if ($prop.PropName.ToString() -cne $names[$i] -or $prop.PropId.Id.ToString() -cne "$i" -or
            $prop.EntityAcquisitionPlan.ToString() -cne $expected -or $prop.SpawnDespawnParams.SpawnOnStart.ToString() -cne $flag -or
            $prop.SpawnDespawnParams.IsEnabled.ToString() -cne $flag) { throw "Unexpected acquisition for prop $i" }
        # Keep the original prop slots available to an existing scene. New entries have no producer or consumer for them.
        $acquisition = if ($enableOriginal) {$original} else {'spawnDespawn'}
        $prop.EntityAcquisitionPlan = [Enum]::Parse([WolvenKit.RED4.Types.Enums+scnEntityAcquisitionPlan],$acquisition)
        $prop.SpawnDespawnParams.IsEnabled = $enableOriginal
        $prop.SpawnDespawnParams.SpawnOnStart = $enableOriginal
    }
}
$managed = @($baseline.core_files) + @($baseline.recap_companion)
if ($managed.Count -ne 53) { throw 'Unexpected installed file count' }
foreach ($r in $managed) {
    $p = Join-Path $game $r.path
    Plain $p
    if ((Hash $p) -cne $r.sha256) { throw "Installed file drift $($r.path)" }
    if ($r.path -cne $combined) { CopyMember $p (Join-Path $package $r.path) }
}
$old = OpenArchive (Join-Path $game $combined)
$expected = @{}
$changes = [ordered]@{}
foreach ($f in Get-ChildItem -LiteralPath $source -Recurse -File) {
    $relative = [IO.Path]::GetRelativePath($source,$f.FullName)
    $key = ArchiveKey $relative
    $before = Hash $f.FullName
    if (!$old.Files.ContainsKey($key) -or (MemberHash $old.Files[$key]) -cne $before) { throw "Source diverged at $relative" }
    $target = Join-Path $staged $relative
    if ($relative -ceq $sceneDepot) {
        $input = Join-Path $inputs 'kerry.scene'
        if ($before -cne $sceneBefore -or (Hash $input) -cne $before) { throw "Kerry scene input drift" }
        $doc = Read-Cr2wFile $input
        SetEntryProps $doc $false
        Write-Cr2wFile $doc $target
        $after = Hash $target
        if ($after -ceq $before) { throw "Villa entry edit was lost" }
        $changes.kerry = [ordered]@{depot=$relative;before=$before;after=$after}
    } else {
        CopyMember $f.FullName $target
        $after = $before
    }
    $expected.Add($key,$after)
}
if ($changes.Count -ne 1 -or $expected.Count -ne 1780 -or $old.Files.Count -ne $expected.Count) { throw 'Incomplete archive inventory' }
$packed = Join-Path $package $combined
[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($packed))
$stream = [IO.File]::Open($packed,'CreateNew','Write')
try {
    $writer = [WolvenKit.RED4.Archive.IO.ArchiveWriter]::new($hashes,[WolvenKit.SerilogWrapper]::new())
    if (!$writer.WriteArchive([IO.DirectoryInfo]::new($staged),$stream)) { throw 'Packing failed' }
} finally { $stream.Dispose() }
$back = OpenArchive $packed
if ($back.Files.Count -ne $expected.Count) { throw 'Incorrect packed member inventory' }
foreach ($key in $expected.Keys) {
    if (!$back.Files.ContainsKey($key) -or (MemberHash $back.Files[$key]) -cne $expected[$key]) { throw "Packed readback failed at $key" }
}
$raw = Join-Path $review 'kerry.scene'
ExtractTo $back.Files[(ArchiveKey $sceneDepot)] $raw
$asset = Read-Cr2wFile $raw
Export-Cr2wJson $asset ($raw+'.json')
SetEntryProps $asset $true
$roundtrip = Join-Path $review 'kerry.reversed.scene'
Write-Cr2wFile $asset $roundtrip
if ((Hash $roundtrip) -cne $sceneBefore) { throw 'Reversing the prop changes did not reproduce the installed scene' }
[ordered]@{archive=(Hash $packed);members=$expected.Count;unchanged_members=($expected.Count-$changes.Count);changes=$changes} | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $out 'readback.json') -Encoding utf8NoBOM
"Packed and checked $($expected.Count) members. Restoring the four prop definitions reproduced the original scene bytes."
