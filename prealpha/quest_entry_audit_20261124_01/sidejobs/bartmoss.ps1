$ErrorActionPreference='Stop'
$root=(Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../..')).Path
. (Join-Path $root 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $root 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$game=(Get-Content -Raw (Join-Path $root 'prealpha/kerry_front_door_20261124_01/installed_manifest.json') | ConvertFrom-Json).game_root
$map=(Get-Content -Raw (Join-Path $PSScriptRoot '../work/stores.json') | ConvertFrom-Json -AsHashtable).journal_values
$script=[IO.File]::ReadAllText((Join-Path $game 'r6/scripts/PTFR_Consolidated/PTFR_SideJobsS29.reds'))
$paths=[regex]::Match($script,'func Paths2\(\).*?return (\[[^\n;]*\])').Groups[1].Value | ConvertFrom-Json
$numbers=[regex]::Match($script,'func StatesA2\(\).*?return (\[[^\n;]*\])').Groups[1].Value | ConvertFrom-Json
$rows=@(foreach($p in ($paths+@('contacts/bartmoss','contacts/bartmoss/bartmoss_spam')+@('msg01','msg02','msg05','msg06','msg07').ForEach({'contacts/bartmoss/bartmoss_spam/'+$_}))) {
    $key=[string][WolvenKit.Core.Murmur3.Murmur32]::Hash($p,[uint32]0x5EEDBA5E,[Text.Encoding]::UTF8)
    [ordered]@{path=$p;state=$map[$key]}
})
$hashes=[WolvenKit.Common.Services.HashService]::new()
$hashes.Load()
$roots=@('archive/pc','mods','r6/cache/modded') | ForEach-Object {Join-Path $game $_} | Where-Object {Test-Path -LiteralPath $_}
$archives=@(Get-ChildItem -LiteralPath $roots -File -Recurse -Filter '*.archive' | Sort-Object FullName -Unique)
$journals=@(foreach ($file in $archives) {
    $archive=$null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($file.FullName,$hashes,[ref]$archive).ToString() -cne 'NoError') {throw "Failed to open $file"}
    foreach ($depot in 'base\journal\cooked_journal.journal','ep1\journal\cooked_journal.journal') {
        $key=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($depot)
        if (!$archive.Files.ContainsKey($key)){continue}
        $s=[IO.MemoryStream]::new()
        try {$archive.Files[$key].Extract($s);$s.Position=0;$hash=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($s))}
        finally {$s.Dispose()}
        [ordered]@{depot=$depot;archive=$file.FullName;sha256=$hash}
    }
})
$out=Join-Path $PSScriptRoot 'work/bartmoss.json'
if(Test-Path $out){throw 'Already collected'}
[ordered]@{paths=$rows;sample_size=$numbers.Length;journals=$journals;archives=$archives.Count} | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $out -Encoding utf8NoBOM
