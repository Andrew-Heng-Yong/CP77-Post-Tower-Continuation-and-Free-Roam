$ErrorActionPreference='Stop'
$root=(Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../..')).Path
$work=Join-Path $PSScriptRoot 'work'
$plan=Get-Content -Raw -LiteralPath (Join-Path $work 'plan.json') | ConvertFrom-Json
$base=Get-Content -Raw -LiteralPath (Join-Path $root 'prealpha/kerry_front_door_20261124_01/installed_manifest.json') | ConvertFrom-Json
. (Join-Path $root 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $root 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$hashes=[WolvenKit.Common.Services.HashService]::new()
$hashes.Load()
$queries=@{}
foreach ($r in $plan.resources) {
    $key=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($r.depot)
    $queries.Add($key,$r)
}
$roots=@('archive/pc','mods','r6/cache/modded') | ForEach-Object {Join-Path $base.game_root $_} | Where-Object {Test-Path -LiteralPath $_}
$archives=@(Get-ChildItem -LiteralPath $roots -File -Recurse -Filter '*.archive' | Sort-Object FullName -Unique)
$seen=@{}
$output=Join-Path $work 'providers.json'
if (Test-Path $output) {throw 'Fresh output required'}
$found=@(foreach ($file in $archives) {
    $archive=$null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($file.FullName,$hashes,[ref]$archive).ToString() -cne 'NoError') {throw "Archive read failed $file"}
    foreach ($key in $queries.Keys) {
        if (!$archive.Files.ContainsKey($key)) {continue}
        $s=[IO.MemoryStream]::new()
        try {
            $archive.Files[$key].Extract($s)
            $s.Position=0
            $digest=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($s))
            $compiler=$queries[$key]
            $json=$null
            if ($compiler.prior_hashes -cnotcontains $digest -and $compiler.candidate_hash -ceq $digest) {
                $raw=Join-Path $base.archive_source $compiler.depot
                if ((Get-FileHash -LiteralPath $raw).Hash -cne $digest) {throw 'Staged raw drift'}
                $json=Join-Path $work ($key.ToString()+'.json')
                if (!(Test-Path -LiteralPath $json)) { Export-Cr2wJson (Read-Cr2wFile $raw) $json }
            }
            $seen[$key]=$true
            [ordered]@{depot=$compiler.depot;provider=[IO.Path]::GetRelativePath($base.game_root,$file.FullName);sha256=$digest;new_export=if ($json) {[IO.Path]::GetFileName($json)} else {$null}}
        } finally {$s.Dispose()}
    }
})
if ($seen.Count -ne $queries.Count) {throw "Missing provider: $($seen.Count) / $($queries.Count)"}
[ordered]@{archive_count=$archives.Count;rows=$found} | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $output -Encoding utf8NoBOM
"Verified $($found.Count) providers for $($seen.Count) distinct depots."
