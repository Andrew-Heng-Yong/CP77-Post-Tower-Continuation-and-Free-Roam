param([Parameter(Mandatory)][string[]]$Depots)
$ErrorActionPreference = 'Stop'
$ws = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$wk = Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package'
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$hashes = [WolvenKit.Common.Services.HashService]::new()
$hashes.Load()
$game = 'C:/Program Files (x86)/Steam/steamapps/common/Cyberpunk 2077'
$out = Join-Path $PSScriptRoot 'work/native'
foreach ($depot in $Depots) {
    if ($depot -notmatch '^(base|ep1)\\[\w.\\-]+$' -or $depot.Contains('..')) { throw "Invalid depot $depot" }
    $key = [WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($depot)
    $found = $false
    foreach ($file in (Get-ChildItem -LiteralPath (Join-Path $game 'archive/pc') -Recurse -File -Filter '*.archive' | Sort-Object { if ($_.Name -eq 'ep1_2_gamedata.archive') { 0 } elseif ($_.Name -eq 'basegame_4_gamedata.archive') { 1 } else { 2 } })) {
        $arc = $null
        if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($file.FullName, $hashes, [ref]$arc).ToString() -ne 'NoError') { throw $file.Name }
        if (!$arc.Files.ContainsKey([uint64]$key)) { continue }
        $path = Join-Path $out $depot
        [void][IO.Directory]::CreateDirectory((Split-Path -Parent $path))
        $s = [IO.MemoryStream]::new()
        try { $arc.Files[[uint64]$key].Extract($s); [IO.File]::WriteAllBytes($path, $s.ToArray()) } finally { $s.Dispose() }
        if ($depot -notmatch '\.(wem|bk2)$') { Export-Cr2wJson (Read-Cr2wFile $path) "$path.json" }
        Write-Output "$depot $($file.Name) $((Get-FileHash -LiteralPath $path).Hash)"
        $found = $true
        break
    }
    if (!$found) { throw "Missing $depot" }
}
