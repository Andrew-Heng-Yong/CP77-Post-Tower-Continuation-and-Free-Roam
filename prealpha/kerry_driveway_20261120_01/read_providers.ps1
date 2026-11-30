# Locate game 2.50's actual villa assets and keep extracted game bytes under work/.
param([string[]]$Depots, [string]$Output='providers', [switch]$IndexOnly)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$workspace = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$manifest = Get-Content -LiteralPath (Join-Path $workspace 'prealpha/tower_startup_recap_20261119_01/installed_manifest.json') -Raw | ConvertFrom-Json
$core = @($manifest.core_files) + @($manifest.recap_companion)
foreach ($entry in $core) {
    if ((Get-FileHash -LiteralPath (Join-Path $manifest.game_root $entry.path)).Hash -cne $entry.sha256) { throw "Installed drift in $($entry.path)" }
}
if ($Output -cnotmatch '^[a-z][a-z0-9_]*$') { throw 'Invalid output directory' }
$out = Join-Path $PSScriptRoot ('work/'+$Output)
if (Test-Path -LiteralPath $out) { throw 'Use a fresh output directory' }
$wk = Join-Path $workspace 'prealpha/world_overlap_20261116_01/work/tooling/wolvenkit_10_0_0_beta_1/package'
. (Join-Path $workspace 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$hs = [WolvenKit.Common.Services.HashService]::new()
$hs.Load()
if (!$Depots) {
    $Depots = @(
        'towercontinued\housing_h1\native\kerry_visitor_owner.questphase',
        'towercontinued\housing_h1\native\kerry_services.scene',
        'towercontinued\relationship_mirrors\m20_gate.questphase',
        'towercontinued\relationship_mirrors\m20_owner.questphase',
        'towercontinued\relationship_mirrors\m20.scene',
        'dlc\dlc6_apart\phases\dlc6_apart_kerry_villa.questphase',
        'dlc\dlc6_apart\scenes\dlc6_apart_kerry_villa_interactions.scene',
        'base\worlds\03_night_city\_compiled\default\blocks\all.streamingblock',
        'base\worlds\03_night_city\_compiled\default\quest_a0d9d95e675f2f21.streamingsector',
        'base\worlds\03_night_city\_compiled\default\quest_f4363ebf4fc9bba0.streamingsector'
    )
}
$keys = @{}
foreach ($depot in $Depots) {
    if ($depot -cnotmatch '^[a-zA-Z0-9_\\\-]+\.[a-z]+$') { throw 'Unexpected depot path' }
    $keys.Add([WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($depot), $depot)
}
[void][IO.Directory]::CreateDirectory($out)
$hits = [Collections.Generic.List[object]]::new()
$archives = 0
foreach ($rel in @('archive/pc','mods','r6/cache/modded')) {
    $folder = Join-Path $manifest.game_root $rel
    if (!(Test-Path -LiteralPath $folder)) { continue }
    if (@(Get-ChildItem -LiteralPath $folder -Recurse -Force -Attributes ReparsePoint).Count) { throw 'Linked archive path' }
    foreach ($file in Get-ChildItem -LiteralPath $folder -Recurse -Filter '*.archive' -File) {
        $arc = $null
        if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($file.FullName,$hs,[ref]$arc).ToString() -cne 'NoError') { throw "Unreadable archive $file" }
        $archives++
        foreach ($key in $keys.Keys) {
            if (!$arc.Files.ContainsKey($key)) { continue }
            $depot = $keys[$key]
            $raw = Join-Path $out ($file.BaseName+'/'+$depot)
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($raw))
            $s = [IO.MemoryStream]::new()
            try {
                $arc.Files[$key].Extract($s)
                $bytes = $s.ToArray()
                $sha = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
                $row = [ordered]@{depot=$depot;archive=$file.Name;sha256=$sha;bytes=$bytes.Length;decode=$null}
                if (!$IndexOnly -and !$depot.EndsWith('all.streamingblock')) {
                    [IO.File]::WriteAllBytes($raw,$bytes)
                    $s.Position = 0
                    $reader = [WolvenKit.RED4.Archive.IO.CR2WReader]::new($s)
                    try {
                        $reader.add_ParsingError([WolvenKit.RED4.Types.ParsingErrorEventHandler]{
                            param($eventArgs)
                            return ($eventArgs -is [WolvenKit.RED4.Types.InvalidDefaultValueEventArgs])
                        })
                        $resource = $null
                        if ($reader.ReadFile([ref]$resource,$true).ToString() -cne 'NoError') { throw 'CR2W read failed' }
                        Export-Cr2wJson $resource ($raw+'.json')
                        $row.decode = 'exported'
                    } catch {
                        $row.decode = $_.Exception.GetBaseException().Message
                    } finally { $reader.Dispose() }
                }
                $hits.Add($row)
            } finally { $s.Dispose() }
        }
    }
}
$missing = @($keys.Values | Where-Object { $_ -cnotin $hits.depot })
if ($missing.Count -and !$IndexOnly) { throw "Missing depots: $missing" }
$result = [ordered]@{core_matches=$core.Count;archives_read=$archives;tool_sha256=(Get-FileHash -LiteralPath (Join-Path $wk 'WolvenKit.RED4.dll')).Hash;hits=$hits.ToArray();missing=$missing}
$result | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $out 'sources.json') -Encoding utf8NoBOM
$result | ConvertTo-Json -Depth 6
