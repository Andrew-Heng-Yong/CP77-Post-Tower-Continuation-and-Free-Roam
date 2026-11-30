param([ValidatePattern('^pack_[0-9]+$')][string]$Output = 'pack_02')
$ErrorActionPreference = 'Stop'
$ws = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$wk = Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package'
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$base = Join-Path $ws 'prealpha/setup_perk_equipment_20261119_01/installed_manifest.json'
if ((Get-FileHash $base).Hash -ne 'E84FE91030EA0592925A82EFB29B8008FED4B04BB8981F6BD970257A36FD2A0D') { throw 'Baseline drift' }
$manifest = Get-Content -Raw -LiteralPath $base | ConvertFrom-Json
$game = $manifest.game_root
$out = Join-Path $PSScriptRoot "work/$Output"
if (Test-Path -LiteralPath $out) { throw 'Use a fresh archive build' }
$hashes = [WolvenKit.Common.Services.HashService]::new(); $hashes.Load()
function OpenArchive($path) {
    $arc = $null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($path,$hashes,[ref]$arc).ToString() -ne 'NoError') { throw $path }
    return $arc
}
function MemberDigest($entry) {
    $s = [IO.MemoryStream]::new()
    try { $entry.Extract($s); $s.Position=0; return [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($s)) } finally { $s.Dispose() }
}
function Key($depot) { [WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($depot) }
$oldfile = Join-Path $game 'archive/pc/mod/zzzz_PTFR_Combined.archive'
if ((Get-FileHash -LiteralPath $oldfile).Hash -ne 'F6CD3178007E99939BD9888FFE4B350848113F3676FFABB0F872AD26F4CCDA16') { throw 'Installed archive drift' }
$old = OpenArchive $oldfile
$donor = Join-Path $ws 'prealpha/raymond_bar_return_20261119_02/work/pack_01/source'
$private = Join-Path $PSScriptRoot 'work/private'
$members = @{}
$newKeys = @{}
$source = Join-Path $out 'source'
foreach ($root in @($donor,$private)) {
    if (@(Get-ChildItem -LiteralPath $root -Recurse -Force -Attributes ReparsePoint).Count) { throw 'Linked resource source' }
    foreach ($file in Get-ChildItem -LiteralPath $root -Recurse -File) {
        $depot = [IO.Path]::GetRelativePath($root,$file.FullName)
        $key = Key $depot
        $digest = (Get-FileHash -LiteralPath $file.FullName).Hash
        if ($members.ContainsKey($key)) { throw "Duplicate $depot" }
        if ($root -eq $donor) {
            if (!$old.Files.ContainsKey($key) -or (MemberDigest $old.Files[$key]) -ne $digest) { throw "Source drift $depot" }
        } else { $newKeys[$key]=$depot }
        $members[$key]=$digest
        $target = Join-Path $source $depot
        [void][IO.Directory]::CreateDirectory((Split-Path -Parent $target))
        [IO.File]::Copy($file.FullName,$target,$false)
    }
}
if ($newKeys.Count -ne 4 -or $old.Files.Count -ne 1772 -or $members.Count -ne 1776) { throw 'Member inventory drift' }
$voice = Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'work/cues.json') | ConvertFrom-Json
$voiceKeys = @{}
foreach ($cue in $voice) {
    $actor = if ($cue.speaker -eq 'radio_host1') {'stanley_media_radio'} else {'civ_mid_m_15_enus_25'}
    $depot = "ep1\localization\en-us\vo\$($actor)_q307_f_$($cue.voice.ToLowerInvariant()).wem"
    $voiceKeys[(Key $depot)] = $depot
}
$stockPrefix='ep1\gameplay\gui\world\loading_screens\loading_screen_5_after_q305'
$stock = @{}
foreach ($file in 'loading_screen_5a_after_q305.inkwidget','loading_screen_5a_after_q305_animation.inkanim','assets\shot_01_5a.inkatlas') {
    $depot="$stockPrefix\$file"; $stock[(Key $depot)]=$depot
}
$providers=0; $voices=0; $stockCount=0
foreach ($folder in 'archive/pc','mods','r6/cache/modded') {
    $tree = Join-Path $game $folder
    if (!(Test-Path -LiteralPath $tree)) { continue }
    foreach ($file in Get-ChildItem -LiteralPath $tree -Recurse -Filter '*.archive' -File) {
        $arc=OpenArchive $file.FullName; $providers++
        foreach ($key in $newKeys.Keys) { if ($arc.Files.ContainsKey($key)) { throw "Private resource collision $($newKeys[$key]) in $file" } }
        foreach ($key in $stock.Keys) {
            if (!$arc.Files.ContainsKey($key)) { continue }
            if ($file.Name -ne 'ep1_2_gamedata.archive' -or (MemberDigest $arc.Files[$key]) -ne (Get-FileHash -LiteralPath (Join-Path "$PSScriptRoot/work/native" $stock[$key])).Hash) { throw "Stock recap provider changed $file" }
            $stockCount++
        }
        foreach ($key in $voiceKeys.Keys) {
            if (!$arc.Files.ContainsKey($key)) { continue }
            $s=[IO.MemoryStream]::new()
            try {
                $arc.Files[$key].Extract($s)
                if ($file.Name -ne 'lang_en_voice.archive' -or $s.Length -lt 128 -or [Text.Encoding]::ASCII.GetString($s.GetBuffer(),0,4) -ne 'RIFF') { throw "Invalid voice provider $file" }
            } finally { $s.Dispose() }
            $voices++
        }
    }
}
if ($voices -ne 9 -or $stockCount -ne 3) { throw "Expected nine unique original English voice assets and three native recap templates, found $voices/$stockCount" }
$packed = Join-Path $out 'zzzz_PTFR_Combined.archive'
$stream = [IO.File]::Open($packed,'CreateNew','Write')
try {
    if (!([WolvenKit.RED4.Archive.IO.ArchiveWriter]::new($hashes,[WolvenKit.SerilogWrapper]::new())).WriteArchive([IO.DirectoryInfo]::new($source),$stream)) { throw 'Archive write failed' }
} finally { $stream.Dispose() }
$back=OpenArchive $packed
if ($back.Files.Count -ne $members.Count) { throw 'Readback inventory drift' }
foreach ($key in $members.Keys) {
    if (!$back.Files.ContainsKey($key) -or (MemberDigest $back.Files[$key]) -ne $members[$key]) { throw "Readback failed $key" }
}
@{sha256=(Get-FileHash -LiteralPath $packed).Hash; preserved=$old.Files.Count; added=$newKeys.Count; providers=$providers; english_voice_cues=$voices; native_templates=$stockCount} |
    ConvertTo-Json | Set-Content -LiteralPath (Join-Path $out 'readback.json') -Encoding utf8NoBOM
