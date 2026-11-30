param([ValidatePattern('^package_[0-9]+$')][string]$Output='package_01')
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'inputs.ps1')
$out = Join-Path $work $Output
$source = Join-Path $prior 'work/package_01/source'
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
$lipBase = 'dlc\dlc6_apart\scenes\lipsync\en\dlc6_apart_kerry_villa_interactions\'
function BindPlayerLipSync($scene) {
    $root = $scene.RootChunk
    $refs = $root.ResouresReferences.LipsyncAnimSets
    if ($root.PlayerActors.Count -ne 1 -or $root.PlayerActors[0].ActorId.Id.ToString() -cne '2' -or
        $root.PlayerActors[0].LipsyncAnimSet.Id.ToString() -cne '1' -or $root.Actors.Count -ne 2 -or
        $refs.Count -ne 2 -or $refs[0].AsyncRefLipsyncAnimSet.DepotPath.ToString() -cne ($lipBase+'kerry.anims') -or
        $refs[1].AsyncRefLipsyncAnimSet.DepotPath.ToString() -cne ($lipBase+'v.anims')) { throw 'Unexpected villa cast or lip-sync table' }
    foreach ($actor in $root.Actors) {
        if ($actor.LipsyncAnimSet.Id.ToString() -cne '4294967295') { throw 'Non-player actor still uses a lip-sync slot' }
    }
    $refs.RemoveAt(0)
    $root.PlayerActors[0].LipsyncAnimSet.Id = [WolvenKit.RED4.Types.CUInt32]::op_Implicit([uint32]0)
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
        BindPlayerLipSync $doc
        Write-Cr2wFile $doc $target
        $after = Hash $target
        if ($after -ceq $before) { throw "Villa lip-sync edit was lost" }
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
$refs = $asset.RootChunk.ResouresReferences.LipsyncAnimSets
if ($refs.Count -ne 1 -or $refs[0].AsyncRefLipsyncAnimSet.DepotPath.ToString() -cne ($lipBase+'v.anims') -or
    $asset.RootChunk.PlayerActors[0].LipsyncAnimSet.Id.ToString() -cne '0') { throw 'Incorrect packed lip-sync binding' }
$original = Read-Cr2wFile (Join-Path $inputs 'kerry.scene')
$refs.Insert(0,$original.RootChunk.ResouresReferences.LipsyncAnimSets[0].DeepCopy())
$asset.RootChunk.PlayerActors[0].LipsyncAnimSet.Id = [WolvenKit.RED4.Types.CUInt32]::op_Implicit([uint32]1)
$roundtrip = Join-Path $review 'kerry.reversed.scene'
Write-Cr2wFile $asset $roundtrip
if ((Hash $roundtrip) -cne $sceneBefore) { throw 'Reversing the lip-sync changes did not reproduce the installed scene' }
[ordered]@{archive=(Hash $packed);members=$expected.Count;unchanged_members=($expected.Count-$changes.Count);changes=$changes} | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $out 'readback.json') -Encoding utf8NoBOM
"Packed and checked $($expected.Count) members. Restoring the original lip-sync table and index reproduced the original scene bytes."
