param([ValidatePattern('^package_[0-9]+$')][string]$Output='package_02')
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'inputs.ps1')
$out = Join-Path $work $Output
$source = Join-Path $prior 'work/package_01/source'
$staged = Join-Path $out 'source'
$package = Join-Path $out 'package'
$inputs = Join-Path $work 'inputs_03'
$review = Join-Path $out 'review'
foreach ($p in $out,$source,$inputs) { Plain $p }
if ((Test-Path -LiteralPath $out) -or @(Get-ChildItem -LiteralPath $source -Recurse -Force -Attributes ReparsePoint).Count) { throw 'Fresh workspace and plain predecessor source required' }
[void][IO.Directory]::CreateDirectory($review)
function CopyMember($from,$to) {
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to))
    [IO.File]::Copy($from,$to,$false)
}
function Redirect($scene,[uint32]$from,[uint32]$to) {
    $rolls = @($scene.RootChunk.SceneGraph.Chunk.Graph | Where-Object { [uint32]$_.Chunk.NodeId.Id -eq 183 })
    if ($rolls.Count -ne 1 -or $rolls[0].Chunk.GetType().Name -cne 'scnRandomizerNode') { throw 'Unexpected shower selector' }
    $sockets = $rolls[0].Chunk.OutputSockets
    if ($sockets.Count -ne 2) { throw 'Unexpected shower outcomes' }
    for ($i=0; $i -lt 2; $i++) {
        $outputSocket = $sockets[$i]
        if ($outputSocket.Stamp.Name.ToString() -cne '0' -or $outputSocket.Stamp.Ordinal.ToString() -cne "$i" -or $outputSocket.Destinations.Count -ne 1) { throw 'Unexpected shower socket stamp or fanout' }
        $dest = $outputSocket.Destinations[0]
        $expectedDestination = if ($i -eq 0) {193} else {$from}
        if ([uint32]$dest.NodeId.Id -ne $expectedDestination -or $dest.IsockStamp.Name.ToString() -cne '0' -or $dest.IsockStamp.Ordinal.ToString() -cne '0') { throw 'Unexpected shower destination' }
    }
    $sockets[1].Destinations[0].NodeId.Id = [WolvenKit.RED4.Types.CUInt32]::op_Implicit($to)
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
$allowed = @{}
foreach ($house in $houses.Keys) { $allowed[(Depot $house)] = $house }
$expected = @{}
$changes = [ordered]@{}
foreach ($f in Get-ChildItem -LiteralPath $source -Recurse -File) {
    $relative = [IO.Path]::GetRelativePath($source,$f.FullName)
    $key = ArchiveKey $relative
    $before = Hash $f.FullName
    if (!$old.Files.ContainsKey($key) -or (MemberHash $old.Files[$key]) -cne $before) { throw "Source diverged at $relative" }
    $target = Join-Path $staged $relative
    if ($allowed.ContainsKey($relative)) {
        $house = $allowed[$relative]
        $input = Join-Path $inputs "$house.scene"
        if ($before -cne $houses[$house] -or (Hash $input) -cne $before) { throw "Input drift $house" }
        $doc = Read-Cr2wFile $input
        Redirect $doc 175 193
        Write-Cr2wFile $doc $target
        $after = Hash $target
        if ($after -ceq $before) { throw "Edit was lost at $house" }
        $changes[$house] = [ordered]@{depot=$relative;before=$before;after=$after}
    } else {
        CopyMember $f.FullName $target
        $after = $before
    }
    $expected.Add($key,$after)
}
if ($changes.Count -ne 5 -or $expected.Count -ne 1780 -or $old.Files.Count -ne $expected.Count) { throw 'Incomplete archive inventory' }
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
foreach ($house in $houses.Keys) {
    $raw = Join-Path $review "$house.scene"
    ExtractTo $back.Files[(ArchiveKey (Depot $house))] $raw
    $asset = Read-Cr2wFile $raw
    Export-Cr2wJson $asset ($raw+'.json')
    Redirect $asset 193 175
    $roundtrip = Join-Path $review "$house.reversed.scene"
    Write-Cr2wFile $asset $roundtrip
    if ((Hash $roundtrip) -cne $changes[$house].before) { throw "Reversing $house did not reproduce the exact installed scene" }
}
[ordered]@{archive=(Hash $packed);members=$expected.Count;unchanged_members=($expected.Count-$changes.Count);changes=$changes} | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $out 'readback.json') -Encoding utf8NoBOM
"Packed and checked $($expected.Count) members. Each of the five edits reverses to the exact original bytes."
