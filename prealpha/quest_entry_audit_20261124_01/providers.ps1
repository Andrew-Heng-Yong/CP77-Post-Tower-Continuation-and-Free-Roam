# Check actual archive bytes and competing providers against the pinned source.
$ErrorActionPreference='Stop'
$repo=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$w=Join-Path $PSScriptRoot 'work'
$out=Join-Path $PSScriptRoot 'providers.json'
if (Test-Path -LiteralPath $out) {throw 'Existing provider output'}
$m=Get-Content -Raw (Join-Path $repo 'prealpha/kerry_front_door_20261124_01/installed_manifest.json') | ConvertFrom-Json
$source=Get-Content -Raw (Join-Path $w 'source.json') | ConvertFrom-Json -AsHashtable
$wanted=[Collections.Generic.Dictionary[uint64,string]]::new()
foreach ($n in (@($source.Keys)+@('ep1\quest\ep1.quest','base\journal\cooked_journal.journal','ep1\journal\cooked_journal.journal'))) {
    $k=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($n)
    if (!$wanted.ContainsKey($k)) {$wanted.Add($k,$n)}
}
$roots=@('archive/pc','mods','r6/cache/modded') | ForEach-Object {Join-Path $m.game_root $_} | Where-Object {Test-Path $_ -PathType Container}
$archives=@(Get-ChildItem -LiteralPath $roots -Recurse -File -Filter '*.archive' | Sort-Object FullName -Unique)
$service=[WolvenKit.Common.Services.HashService]::new(); $service.Load()
$rows=@(foreach ($f in $archives) {
    $a=$null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($f.FullName,$service,[ref]$a).ToString() -cne 'NoError') {throw "Invalid archive $f"}
    foreach ($pair in $wanted.GetEnumerator()) {
        if (!$a.Files.ContainsKey($pair.Key)) {continue}
        $ms=[IO.MemoryStream]::new()
        try {
            $a.Files[$pair.Key].Extract($ms); $ms.Position=0
            $digest=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($ms))
            if ($f.Name -ceq 'zzzz_PTFR_Combined.archive' -and $source[$pair.Value] -cne $digest) {throw "Source mismatch: $($pair.Value)"}
            [ordered]@{depot=$pair.Value;provider=[IO.Path]::GetRelativePath($m.game_root,$f.FullName).Replace('\','/');sha256=$digest}
        } finally {$ms.Dispose()}
    }
})
$combined=@($rows | Where-Object provider -ceq 'archive/pc/mod/zzzz_PTFR_Combined.archive')
if ($combined.Count -ne $source.Count) {throw 'Incomplete source coverage'}
[ordered]@{archives=$archives.Count;matched_source_members=$combined.Count;rows=$rows} | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $out -Encoding utf8NoBOM
"Verified $($combined.Count) archive members across $($archives.Count) archives."
