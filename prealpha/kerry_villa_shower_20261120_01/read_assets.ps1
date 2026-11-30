# Read the shower, broadcast and mirror resources from their installed providers.
param([ValidatePattern('^assets_[0-9]+$')][string]$Output='assets_01')
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ws = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$old = Get-Content -Raw -LiteralPath (Join-Path $ws 'prealpha/tower_startup_recap_20261119_01/installed_manifest.json') | ConvertFrom-Json
$current = Get-Content -Raw -LiteralPath (Join-Path $ws 'prealpha/kerry_villa_scene_20261120_01/installed_manifest.json') | ConvertFrom-Json
foreach ($item in @($current.core_files) + @($current.recap_companion)) {
    if ((Get-FileHash -LiteralPath (Join-Path $old.game_root $item.path)).Hash -cne $item.sha256) { throw "Unexpected installed file $($item.path)" }
}
$out = Join-Path $PSScriptRoot ('work/' + $Output)
if (Test-Path -LiteralPath $out) { throw 'Use fresh output' }
$wk = Join-Path $ws 'prealpha/world_overlap_20261116_01/work/tooling/wolvenkit_10_0_0_beta_1/package'
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$hs = [WolvenKit.Common.Services.HashService]::new()
$hs.Load()
$paths = @(
    'base\media\radio\scenes\radio_growl.scene',
    'base\media\radio\radio_content.questphase',
    'towercontinued\world_interactions\radio_owner.questphase',
    'towercontinued\world_interactions\radio_gate.questphase',
    'towercontinued\housing_h1\native\kerry_services.scene',
    'base\open_world\scenes\mirrors\mirror_scene_kerrys_villa.scene',
    'towercontinued\relationship_mirrors\m20_gate.questphase',
    'towercontinued\relationship_mirrors\m20_owner.questphase',
    'towercontinued\relationship_mirrors\m20.scene',
    'base\animations\facial\_facial_graphs\player_woman_paperdoll_sermo.animgraph',
    'base\characters\head\pma\h0_001_ma_c__player\h0_001_ma_c__player_rigsetup.facialsetup',
    'base\localization\en-us\lipsync\base\open_world\street_stories\heywood\vista_del_rey\sts_hey_rey_06\scenes\sts_hey_rey_06_gangers\v.anims'
)
$aliases = @(
    'base\media\radio\scenes\lipsync\en\radio_growl\ash.anims',
    'dlc\dlc6_apart\scenes\lipsync\en\dlc6_apart_kerry_villa_interactions\kerry.anims',
    'dlc\dlc6_apart\scenes\lipsync\en\dlc6_apart_kerry_villa_interactions\v.anims',
    'base\open_world\scenes\mirrors\lipsync\en\mirror_scene_kerrys_villa\v.anims'
)
foreach ($alias in $aliases) {
    $paths += $alias
    $paths += 'base\localization\en-us\lipsync\' + $alias.Replace('\lipsync\en\','\')
}
$keys = @{}
foreach ($path in $paths) { $keys.Add([WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($path),$path) }
$result = [Collections.Generic.List[object]]::new()
$archives = 0
$wantedNames = @('f_32D40647678AE000','m_32D40647678AE000')
[void][IO.Directory]::CreateDirectory($out)
foreach ($dir in 'archive/pc','mods','r6/cache/modded') {
    $folder = Join-Path $old.game_root $dir
    if (!(Test-Path -LiteralPath $folder)) { continue }
    if (@(Get-ChildItem -LiteralPath $folder -Recurse -Force -Attributes ReparsePoint).Count) { throw 'Linked archive folder' }
    foreach ($file in Get-ChildItem -LiteralPath $folder -Filter '*.archive' -Recurse -File) {
        $arc = $null
        if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($file.FullName,$hs,[ref]$arc).ToString() -cne 'NoError') { throw "Unreadable archive $file" }
        $archives++
        foreach ($key in $keys.Keys) {
            if (!$arc.Files.ContainsKey($key)) { continue }
            $path = $keys[$key]
            $bytes = [IO.MemoryStream]::new()
            try {
                $arc.Files[$key].Extract($bytes)
                $record = [ordered]@{depot=$path;key=('{0:x16}' -f $key);archive=$file.Name;bytes=$bytes.Length;
                    sha256=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes.ToArray()))}
                if ($path.EndsWith('.scene') -or $path.EndsWith('.questphase') -or $path.EndsWith('.anims')) {
                    $bytes.Position = 0
                    $reader = [WolvenKit.RED4.Archive.IO.CR2WReader]::new($bytes)
                    try {
                        $reader.add_ParsingError([WolvenKit.RED4.Types.ParsingErrorEventHandler]{
                            param($eventArgs)
                            return ($eventArgs -is [WolvenKit.RED4.Types.InvalidDefaultValueEventArgs])
                        })
                        $asset = $null
                        if ($reader.ReadFile([ref]$asset,$true).ToString() -cne 'NoError') { throw 'CR2W decode failed' }
                        $record['type'] = $asset.RootChunk.GetType().Name
                        if ($path.EndsWith('.anims')) {
                            $names = @($asset.RootChunk.Animations | ForEach-Object { $_.Chunk.Animation.Chunk.Name.ToString() })
                            $record['animation_count'] = $names.Length
                            $record['matching_clips'] = @($names | Where-Object { $_ -cin $wantedNames })
                        } else {
                            $json = Join-Path $out ($file.BaseName + '/' + $path + '.json')
                            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($json))
                            Export-Cr2wJson $asset $json
                        }
                    } catch { $record['decode_error'] = $_.Exception.GetBaseException().Message } finally { $reader.Dispose() }
                }
                $result.Add($record)
            } finally { $bytes.Dispose() }
        }
    }
}
$missing = @($paths | Where-Object { $_ -cnotin $result.depot })
[ordered]@{archive_count=$archives;managed_files=@(@($current.core_files) + @($current.recap_companion)).Count;providers=$result.ToArray();no_exact_provider=$missing} |
    ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $out 'providers.json') -Encoding utf8NoBOM
"Read $archives archives and $($result.Count) matching members"
