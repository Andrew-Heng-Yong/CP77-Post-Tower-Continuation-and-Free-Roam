# Stage a diagnostic copy of the current archive with only the Kerry entry wait held.
param([ValidatePattern('^hold_[0-9]+$')][string]$Output='hold_01')
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$workspace = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$previous = Join-Path $workspace 'prealpha/tower_startup_recap_20261119_01'
$manifest = Join-Path $previous 'installed_manifest.json'
$out = Join-Path $PSScriptRoot ('work/' + $Output)
if ((Get-FileHash -LiteralPath $manifest).Hash -cne '9E3F58722FF81DCF2850F942A9F6A26F290123B6481F31DC4A6D5D7CCDDCED9C') { throw 'Different installed baseline' }
$base = Get-Content -LiteralPath $manifest -Raw | ConvertFrom-Json
$rel = 'archive/pc/mod/zzzz_PTFR_Combined.archive'
$depot = 'towercontinued\housing_h1\native\kerry_visitor_owner.questphase'
$memberHash = '44FB1941A911AA211AE8D237E93EE09B70158AAD9A30CB8E36FBF962F02156E4'
$donors = Join-Path $previous 'work/pack_02/source'
$installed = Join-Path $base.game_root $rel
$rows = @($base.core_files) + @($base.recap_companion)
function Plain($path) {
    for ($item = [IO.FileInfo]::new([IO.Path]::GetFullPath($path)); $null -ne $item;) {
        if ((Test-Path -LiteralPath $item.FullName) -and ((Get-Item -LiteralPath $item.FullName -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Linked path $item" }
        $item = if ($item -is [IO.FileInfo]) { $item.Directory } else { $item.Parent }
    }
}
foreach ($path in $out,$installed,$donors) { Plain $path }
if (Test-Path -LiteralPath $out) { throw 'Select fresh workspace output' }
if (@(Get-ChildItem -LiteralPath $donors -Recurse -Force -Attributes ReparsePoint).Count) { throw 'Linked archive donor' }
foreach ($entry in $rows) {
    if ((Get-FileHash -LiteralPath (Join-Path $base.game_root $entry.path)).Hash -cne $entry.sha256) { throw "Baseline drift in $($entry.path)" }
}
$wk = Join-Path $workspace 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package'
. (Join-Path $workspace 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$hashes = [WolvenKit.Common.Services.HashService]::new()
$hashes.Load()
function Key([string]$path) { [WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($path) }
function OpenArchive($path) {
    $arc = $null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($path,$hashes,[ref]$arc).ToString() -cne 'NoError') { throw "Unreadable archive $path" }
    return $arc
}
function Digest($entry) {
    $stream = [IO.MemoryStream]::new()
    try { $entry.Extract($stream); $stream.Position=0; return [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($stream)) } finally { $stream.Dispose() }
}
function Node($graph,$id) {
    $hits = @($graph.Nodes | ForEach-Object { $_.Chunk } | Where-Object { $_.Id.ToString() -ceq [string]$id })
    if ($hits.Count -ne 1) { throw "Expected one node $id" }
    return $hits[0]
}
$old = OpenArchive $installed
$source = Join-Path $out 'source'
$archive = Join-Path $out $rel
$member = Join-Path $donors $depot
if ($old.Files.Count -ne 1776 -or (Digest $old.Files[(Key $depot)]) -cne $memberHash -or (Get-FileHash -LiteralPath $member).Hash -cne $memberHash) { throw 'Different Kerry owner or inventory' }
$phase = Read-Cr2wFile $member
$wait = Node (Node $phase.RootChunk.Graph.Chunk 3).PhaseGraph.Chunk 3
if ($wait -isnot [WolvenKit.RED4.Types.questPauseConditionNodeDefinition] -or $wait.Condition.Chunk.Operation.ToString() -cne 'AND') { throw 'Unexpected saved wait' }
$comparisons = @($wait.Condition.Chunk.Conditions | ForEach-Object { $_.Chunk } | Where-Object { $_ -is [WolvenKit.RED4.Types.questFactsDBCondition] } | ForEach-Object { $_.Type.Chunk })
$ready = @($comparisons | Where-Object { $_.FactName.ToString() -ceq 'PTFRH1_Ready' -and $_.ComparisonType.ToString() -ceq 'Equal' -and $_.Value.ToString() -ceq '1' })
$hold = @($comparisons | Where-Object { $_.FactName.ToString() -ceq 'PTFRH1_Fault' -and $_.ComparisonType.ToString() -ceq 'Equal' -and $_.Value.ToString() -ceq '0' })
if ($ready.Count -ne 1 -or $hold.Count -ne 1) { throw 'Unexpected Kerry wait predicates' }
# Ready == 1 AND Ready == 0 can never release this one existing wait. No fact is written.
$hold[0].FactName = 'PTFRH1_Ready'
$digests = @{}
foreach ($file in Get-ChildItem -LiteralPath $donors -Recurse -File) {
    $name = [IO.Path]::GetRelativePath($donors,$file.FullName)
    $key = Key $name
    $sha = (Get-FileHash -LiteralPath $file.FullName).Hash
    if ($digests.ContainsKey($key) -or !$old.Files.ContainsKey($key) -or (Digest $old.Files[$key]) -cne $sha) { throw "Unexpected member $name" }
    $target = Join-Path $source $name
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target))
    if ($name -ceq $depot) {
        Write-Cr2wFile $phase $target
        $sha = (Get-FileHash -LiteralPath $target).Hash
        if ($sha -ceq $memberHash) { throw 'Gate edit missing' }
    } else { [IO.File]::Copy($file.FullName,$target,$false) }
    $digests.Add($key,$sha)
}
if ($digests.Count -ne $old.Files.Count) { throw 'Incomplete archive' }
[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($archive))
$s = [IO.File]::Open($archive,'CreateNew','Write')
try {
    if (!([WolvenKit.RED4.Archive.IO.ArchiveWriter]::new($hashes,[WolvenKit.SerilogWrapper]::new())).WriteArchive([IO.DirectoryInfo]::new($source),$s)) { throw 'Packing failed' }
} finally { $s.Dispose() }
$back = OpenArchive $archive
if ($back.Files.Count -ne $digests.Count) { throw 'Unexpected packed inventory' }
foreach ($key in $digests.Keys) {
    if (!$back.Files.ContainsKey($key) -or (Digest $back.Files[$key]) -cne $digests[$key]) { throw "Packed member mismatch $key" }
}
$file = [IO.File]::Open((Join-Path $out 'packed.questphase'),'CreateNew','Write')
try { $back.Files[(Key $depot)].Extract($file) } finally { $file.Dispose() }
if ((Get-FileHash -LiteralPath $installed).Hash -cne (@($rows | Where-Object path -ceq $rel)[0]).sha256) { throw 'Installed archive changed during staging' }
$result = [ordered]@{archive_path=$rel;before=(Get-FileHash -LiteralPath $installed).Hash;after=(Get-FileHash -LiteralPath $archive).Hash;bytes=(Get-Item -LiteralPath $archive).Length;depot=$depot;before_member=$memberHash;after_member=$digests[(Key $depot)];members=$back.Files.Count;other_members_preserved=($back.Files.Count-1);installed_files_checked=$rows.Count}
$result | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $out 'archive_readback.json') -Encoding utf8NoBOM
$result | ConvertTo-Json
