# Rebuild the release archive with the private Kerry scene's surviving node indexes.
param([ValidatePattern('^repair_[0-9]+$')][string]$Output='repair_01')
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ws = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$release = Join-Path $ws 'prealpha/tower_startup_recap_20261119_01'
$trial = Join-Path $ws 'prealpha/kerry_driveway_20261120_01'
$manifest = Join-Path $release 'installed_manifest.json'
$receipt = Join-Path $trial 'installed_test.json'
$out = Join-Path $PSScriptRoot ('work/' + $Output)
$scenePath = 'towercontinued\housing_h1\native\kerry_services.scene'
$ownerPath = 'towercontinued\housing_h1\native\kerry_visitor_owner.questphase'
$sceneHash = '262F502611BB5AD67A0691CD88784D86AFD3CA94D800E6C9B179D41458E91775'
$normalOwner = '44FB1941A911AA211AE8D237E93EE09B70158AAD9A30CB8E36FBF962F02156E4'
$heldOwner = '73E2C10417E089E199FAC4E486C44268B899AE41A58E2DADC69C106E2AEE9000'
function Hash($file) { (Get-FileHash -LiteralPath $file).Hash }
function Plain($path) {
    for ($p = [IO.FileInfo]::new([IO.Path]::GetFullPath($path)); $null -ne $p;) {
        if ((Test-Path -LiteralPath $p.FullName) -and ((Get-Item -Force -LiteralPath $p.FullName).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Linked path $p" }
        $p = if ($p -is [IO.FileInfo]) { $p.Directory } else { $p.Parent }
    }
}
if ((Hash $manifest) -cne '9E3F58722FF81DCF2850F942A9F6A26F290123B6481F31DC4A6D5D7CCDDCED9C' -or (Hash $receipt) -cne '30E61B9E2DD68B2F8C5CA00751CCCBE1F69CB16A47CB93ED29AC7C95760D85BD') { throw 'Unexpected installation manifests' }
$base = Get-Content -LiteralPath $manifest -Raw | ConvertFrom-Json
$test = Get-Content -LiteralPath $receipt -Raw | ConvertFrom-Json
$relative = $test.installed_archive.path
$installed = Join-Path $base.game_root $relative
$baseline = Join-Path $trial $test.backup
$donors = Join-Path $release 'work/pack_02/source'
foreach ($p in $installed,$baseline,$donors,$out) { Plain $p }
if ((Test-Path -LiteralPath $out) -or @(Get-ChildItem -LiteralPath $donors -Recurse -Force -Attributes ReparsePoint).Count) { throw 'Fresh plain output and donors required' }
$managed = @($base.core_files) + @($base.recap_companion)
foreach ($entry in $managed) {
    $expected = if ($entry.path -ceq $relative) { $test.installed_archive.sha256 } else { $entry.sha256 }
    if ((Hash (Join-Path $base.game_root $entry.path)) -cne $expected) { throw "Different installed file $($entry.path)" }
}
if ((Hash $baseline) -cne $test.backup_sha256) { throw 'Different release archive backup' }
$wk = Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package'
if ((Hash (Join-Path $wk 'WolvenKit.RED4.dll')) -cne 'EF17F40D73F207F0F71F1F41A70A4549A19792D438F680A9BFBB4800D2EE2987') { throw 'Different writer' }
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$hashes = [WolvenKit.Common.Services.HashService]::new()
$hashes.Load()
function Key($name) { [WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($name) }
function Archive($path) {
    $arc = $null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($path,$hashes,[ref]$arc).ToString() -cne 'NoError') { throw "Unreadable archive $path" }
    return $arc
}
function Digest($entry) {
    $s = [IO.MemoryStream]::new()
    try { $entry.Extract($s); $s.Position = 0; [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($s)) } finally { $s.Dispose() }
}
$old = Archive $baseline
$live = Archive $installed
$sceneKey = Key $scenePath
$ownerKey = Key $ownerPath
if ($old.Files.Count -ne 1776 -or $live.Files.Count -ne 1776 -or (Digest $old.Files[$sceneKey]) -cne $sceneHash -or (Digest $live.Files[$sceneKey]) -cne $sceneHash -or (Digest $old.Files[$ownerKey]) -cne $normalOwner -or (Digest $live.Files[$ownerKey]) -cne $heldOwner) { throw 'Unexpected scene, owner or inventory' }
$providers = 0
foreach ($root in 'archive/pc','mods','r6/cache/modded') {
    $folder = Join-Path $base.game_root $root
    if (!(Test-Path -LiteralPath $folder)) { continue }
    Plain $folder
    if (@(Get-ChildItem -LiteralPath $folder -Recurse -Force -Attributes ReparsePoint).Count) { throw 'Linked archive path' }
    foreach ($file in Get-ChildItem -LiteralPath $folder -Recurse -Filter '*.archive' -File) {
        $providers++
        if ($file.FullName -eq $installed) { continue }
        $other = Archive $file.FullName
        if ($other.Files.ContainsKey($sceneKey) -or $other.Files.ContainsKey($ownerKey)) { throw "Conflicting villa provider $file" }
    }
}
$member = Join-Path $donors $scenePath
if ((Hash $member) -cne $sceneHash) { throw 'Scene donor drift' }
$resource = Read-Cr2wFile $member
$scene = $resource.RootChunk
$graph = $scene.SceneGraph.Chunk
$nodeIds = [Collections.Generic.HashSet[string]]::new()
foreach ($handle in $graph.Graph) {
    if (!$nodeIds.Add($handle.Chunk.NodeId.Id.ToString())) { throw 'Duplicate scene node' }
}
if ($nodeIds.Count -ne 44) { throw 'Different playable graph' }
function RemoveAbsent($list, [string]$nodeProperty, [int]$expected) {
    $removed = 0
    for ($i = $list.Count - 1; $i -ge 0; $i--) {
        $id = if ($nodeProperty) { $list[$i].$nodeProperty.Id.ToString() } else { $list[$i].Id.ToString() }
        if (!$nodeIds.Contains($id)) { $list.RemoveAt($i); $removed++ }
    }
    if ($removed -ne $expected) { throw "Unexpected removed count $removed for $nodeProperty" }
}
RemoveAbsent $graph.StartNodes '' 5
RemoveAbsent $scene.NotablePoints 'NodeId' 4
RemoveAbsent $scene.DebugSymbols.SceneNodesDebugSymbols 'NodeId' 77
RemoveAbsent $scene.DebugSymbols.SceneEventsDebugSymbols 'OriginNodeId' 20
RemoveAbsent $scene.DebugSymbols.WorkspotsDebugSymbols 'WsNodeId' 4
$source = Join-Path $out 'source'
$digests = @{}
foreach ($file in Get-ChildItem -LiteralPath $donors -Recurse -File) {
    $name = [IO.Path]::GetRelativePath($donors,$file.FullName)
    $key = Key $name
    $sha = Hash $file.FullName
    if ($digests.ContainsKey($key) -or !$old.Files.ContainsKey($key) -or !$live.Files.ContainsKey($key) -or (Digest $old.Files[$key]) -cne $sha) { throw "Unverified donor $name" }
    $expectedLive = if ($key -eq $ownerKey) { $heldOwner } else { $sha }
    if ((Digest $live.Files[$key]) -cne $expectedLive) { throw "Different live member $name" }
    $target = Join-Path $source $name
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target))
    if ($name -ceq $scenePath) {
        Write-Cr2wFile $resource $target
        $sha = Hash $target
        if ($sha -ceq $sceneHash) { throw 'Scene repair missing' }
    } else { [IO.File]::Copy($file.FullName,$target,$false) }
    $digests.Add($key,$sha)
}
if ($digests.Count -ne $old.Files.Count) { throw 'Incomplete donor inventory' }
$packed = Join-Path $out $relative
[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($packed))
$s = [IO.File]::Open($packed,'CreateNew','Write')
try {
    if (!([WolvenKit.RED4.Archive.IO.ArchiveWriter]::new($hashes,[WolvenKit.SerilogWrapper]::new())).WriteArchive([IO.DirectoryInfo]::new($source),$s)) { throw 'Archive write failed' }
} finally { $s.Dispose() }
$back = Archive $packed
if ($back.Files.Count -ne $digests.Count) { throw 'Packed inventory differs' }
foreach ($key in $digests.Keys) {
    if (!$back.Files.ContainsKey($key) -or (Digest $back.Files[$key]) -cne $digests[$key]) { throw "Packed member drift $key" }
}
foreach ($item in @(@($sceneKey,'packed.scene'),@($ownerKey,'packed.questphase'))) {
    $stream = [IO.File]::Open((Join-Path $out $item[1]),'CreateNew','Write')
    try { $back.Files[$item[0]].Extract($stream) } finally { $stream.Dispose() }
}
$summary = [ordered]@{relative=$relative;release=$test.backup_sha256;hold=$test.installed_archive.sha256;candidate=(Hash $packed);bytes=(Get-Item -LiteralPath $packed).Length;before_scene=$sceneHash;after_scene=$digests[$sceneKey];restored_owner=$digests[$ownerKey];members=$digests.Count;preserved_vs_release=1775;preserved_vs_hold=1774;archives_scanned=$providers}
$summary | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $out 'pack.json') -Encoding utf8NoBOM
$summary | ConvertTo-Json
