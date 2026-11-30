# Read the effective inputs independently before and after replacement.
$ErrorActionPreference='Stop'
$repo=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$m=Get-Content -Raw -LiteralPath (Join-Path $repo 'prealpha/kerry_front_door_20261124_01/installed_manifest.json') | ConvertFrom-Json
$depots=@('towercontinued\sidejobs_s23\ep1\voodoo_boot.questphase',
          'ep1\quest\main_quests\q304\phases\q304_slider_stash.questphase',
          'towercontinued\sidejobs_s23\ep1\voodoo_stash_remote.questphase')
$roots=@('archive/pc','mods','r6/cache/modded') | ForEach-Object { Join-Path $m.game_root $_ } | Where-Object { Test-Path -LiteralPath $_ -PathType Container }
$svc=[WolvenKit.Common.Services.HashService]::new()
$svc.Load()
$files=@(Get-ChildItem -LiteralPath $roots -Recurse -File -Filter '*.archive' | Sort-Object FullName -Unique)
$map=[ordered]@{}
foreach ($f in $files) {
    $a=$null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($f.FullName,$svc,[ref]$a).ToString() -cne 'NoError') { throw "Invalid archive $f" }
    foreach ($p in $depots) {
        $k=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($p)
        if (!$a.Files.ContainsKey($k)) { continue }
        if ($map.Contains($p)) { throw "Duplicate provider for $p" }
        $stream=[IO.MemoryStream]::new()
        try {
            $a.Files[$k].Extract($stream)
            $stream.Position=0
            $map[$p]=[ordered]@{archive=[IO.Path]::GetRelativePath($m.game_root,$f.FullName).Replace('\','/');
                sha256=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($stream))}
        } finally { $stream.Dispose() }
    }
}
[ordered]@{archives=$files.Count;providers=$map} | ConvertTo-Json -Depth 4
