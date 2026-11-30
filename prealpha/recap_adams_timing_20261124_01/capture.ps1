param([switch]$CheckOnly)
$ErrorActionPreference = 'Stop'
$ws = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$work = Join-Path $PSScriptRoot 'work/inputs'
$prior = Join-Path $ws 'prealpha/nomad_camp_20261123_01/installed_manifest.json'
if ((Get-FileHash -LiteralPath $prior).Hash -cne '11A6E91DC5ACA01C60C854AC64EA932126EA453EE9BF2BF29019629F6F19F1C8') { throw 'Predecessor changed' }
$baseline = Get-Content -Raw -LiteralPath $prior | ConvertFrom-Json
$game = $baseline.game_root
$recap = 'towercontinued\ui\startup_recap\arasaka.inkanim'
$scene = 'ep1\quest\main_quests\q307\scenes\q307_04_cabride.scene'
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$hs = [WolvenKit.Common.Services.HashService]::new()
$hs.Load()
$keys = @{}
function Want($depot, $kind, $id) {
    $key = [WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($depot)
    $keys.Add($key, [ordered]@{ depot = $depot; kind = $kind; id = $id })
}
Want $recap 'recap' 'arasaka'
Want $scene 'scene' 'cabride'
$source = Join-Path $ws "prealpha/nomad_camp_20261123_01/work/package_01/source/$recap"
if ((Get-FileHash -LiteralPath $source).Hash -cne 'A4D83E6F49E8EE7991276EF0826216DB35C1E7FBF202C4DDD1BB27C527DA6B9F') { throw 'Original animation drift' }
$vo = @((Read-Cr2wFile $source).RootChunk.Sequences | Where-Object { $_.Chunk.Name.ToString() -ceq 'vo_track' })
if ($vo.Count -ne 1 -or $vo[0].Chunk.Definitions[0].Chunk.Events.Count -ne 9) { throw 'Unexpected interview' }
foreach ($handle in $vo[0].Chunk.Definitions[0].Chunk.Events) {
    $event = $handle.Chunk
    $actor = switch -CaseSensitive ($event.SpeakerName.ToString()) {
        'LocKey#34574' { 'stanley_media_radio' }
        'LocKey#91556' { 'civ_mid_m_15_enus_25' }
        default { throw 'Unknown speaker' }
    }
    foreach ($variant in 'f','m') {
        $id = $event.VOLine.ToString()
        Want "ep1\localization\en-us\vo\$($actor)_q307_$($variant)_$($id.ToLowerInvariant()).wem" $variant $id
    }
}
if (!$CheckOnly) {
    if (Test-Path -LiteralPath $work) { throw 'Provide fresh capture output' }
    [void][IO.Directory]::CreateDirectory($work)
}
$rows = @()
$count = 0
foreach ($root in 'archive/pc','mods','r6/cache/modded') {
    $dir = Join-Path $game $root
    if (!(Test-Path -LiteralPath $dir)) { continue }
    foreach ($f in Get-ChildItem -LiteralPath $dir -File -Recurse -Filter '*.archive') {
        $archive = $null
        $result = ([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($f.FullName,$hs,[ref]$archive)
        if ($result.ToString() -cne 'NoError') { throw "Unreadable provider $f" }
        $count++
        foreach ($key in $keys.Keys) {
            if (!$archive.Files.ContainsKey($key)) { continue }
            $item = $keys[$key]
            $stream = [IO.MemoryStream]::new()
            try {
                $archive.Files[$key].Extract($stream)
                $bytes = $stream.ToArray()
            } finally { $stream.Dispose() }
            $provider = [IO.Path]::GetRelativePath($game, $f.FullName).Replace('\','/')
            $rows += [pscustomobject]@{ depot = $item.depot; kind = $item.kind; id = $item.id; provider = $provider; bytes = $bytes.Length; sha256 = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes)) }
            if (!$CheckOnly -and $provider -cin @('archive/pc/mod/zzzz_PTFR_Combined.archive','archive/pc/ep1/lang_en_voice.archive')) {
                $dest = Join-Path $work ([IO.Path]::GetFileName($item.depot))
                if (Test-Path -LiteralPath $dest) { throw "Duplicate input $dest" }
                [IO.File]::WriteAllBytes($dest, $bytes)
            }
        }
    }
}
$inventory = [ordered]@{ archives = $count; members = @($rows | Sort-Object depot,provider) } | ConvertTo-Json -Depth 5
if ($CheckOnly) { $inventory } else {
    [IO.File]::WriteAllText((Join-Path $work 'providers.json'), $inventory)
    $raw = Join-Path $work 'arasaka.inkanim'
    Export-Cr2wJson (Read-Cr2wFile $raw) ($raw + '.json')
    "Checked $count providers, found $($rows.Count) matching members"
}
