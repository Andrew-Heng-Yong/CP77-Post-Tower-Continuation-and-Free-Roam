$ErrorActionPreference='Stop'
$repo=(Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../..')).Path
$wk=Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package'
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$game=(Get-Content -Raw -LiteralPath (Join-Path $repo 'prealpha/kerry_front_door_20261124_01/installed_manifest.json')|ConvertFrom-Json).game_root
$depots=Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'work/requested.json') | ConvertFrom-Json
$keys=@{}; foreach ($d in $depots){$keys[$d]=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($d)}
$hashes=[WolvenKit.Common.Services.HashService]::new();$hashes.Load()
$roots=@('archive/pc','mods','r6/cache/modded')|ForEach-Object {Join-Path $game $_}|Where-Object {Test-Path -LiteralPath $_ -PathType Container}
$archives=@(Get-ChildItem -LiteralPath $roots -File -Recurse -Filter '*.archive' | Sort-Object FullName -Unique)
$rows=@(foreach($archiveFile in $archives){
    $archive=$null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($archiveFile.FullName,$hashes,[ref]$archive).ToString() -ne 'NoError'){throw "Cannot read $archiveFile"}
    foreach($d in $depots){
        if (!$archive.Files.ContainsKey($keys[$d])){continue}
        $stream=[IO.MemoryStream]::new()
        try {
            $archive.Files[$keys[$d]].Extract($stream)
            $stream.Position=0
            $sha=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($stream))
            [ordered]@{depot=$d;archive=[IO.Path]::GetRelativePath($game,$archiveFile.FullName).Replace('\','/');sha256=$sha}
        } finally {$stream.Dispose()}
    }
})
[ordered]@{archives=$archives.Count;requested=$depots.Count;members=$rows}|ConvertTo-Json -Depth 4|Set-Content -LiteralPath (Join-Path $PSScriptRoot 'work/providers.json') -Encoding utf8NoBOM
"Scanned $($archives.Count) archives and found $($rows.Count) matching resources."
