$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$ws=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$previous=Join-Path $ws 'prealpha/kerry_villa_scene_20261120_01'
$manifest=Join-Path $previous 'installed_manifest.json'
function Hash($file){(Get-FileHash -LiteralPath $file).Hash}
if((Hash $manifest) -cne '115AB2EC87DD74D9AA1B4FA29E4295CB23DD8259976BF1BDE9F2E7590506067C'){throw 'Current manifest differs'}
$current=Get-Content -Raw -LiteralPath $manifest|ConvertFrom-Json
$base=Get-Content -Raw -LiteralPath (Join-Path $ws 'prealpha/tower_startup_recap_20261119_01/installed_manifest.json')|ConvertFrom-Json
$relative='archive/pc/mod/zzzz_PTFR_Combined.archive'
$installed=Join-Path $base.game_root $relative
$donors=Join-Path $previous 'work/repair_01/source'
$out=Join-Path $PSScriptRoot 'work/pack_01'
$edits=Join-Path $PSScriptRoot 'work/sectors_01'
function Plain($path){
    for($p=[IO.FileInfo]::new([IO.Path]::GetFullPath($path));$null -ne $p;){
        if((Test-Path -LiteralPath $p.FullName) -and ((Get-Item -Force -LiteralPath $p.FullName).Attributes -band [IO.FileAttributes]::ReparsePoint)){throw "Linked path $p"}
        $p=if($p -is [IO.FileInfo]){$p.Directory}else{$p.Parent}
    }
}
foreach($p in $installed,$donors,$edits,$out){Plain $p}
if((Test-Path -LiteralPath $out) -or @(Get-ChildItem -LiteralPath $donors,$edits -Recurse -Force -Attributes ReparsePoint).Count){throw 'Use fresh, plain output and inputs'}
foreach($row in @($current.core_files)+@($current.recap_companion)){
    if((Hash (Join-Path $base.game_root $row.path)) -cne $row.sha256){throw "Managed input differs $($row.path)"}
}
$wk=Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package'
if((Hash (Join-Path $wk 'WolvenKit.RED4.dll')) -cne 'EF17F40D73F207F0F71F1F41A70A4549A19792D438F680A9BFBB4800D2EE2987'){throw 'Unexpected archive writer'}
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$hashes=[WolvenKit.Common.Services.HashService]::new();$hashes.Load()
function Key($name){[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($name)}
function Archive($path){
    $a=$null
    if(([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($path,$hashes,[ref]$a).ToString() -cne 'NoError'){throw "Cannot read archive $path"}
    return $a
}
function Digest($entry){
    $s=[IO.MemoryStream]::new()
    try{$entry.Extract($s);$s.Position=0;[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($s))}finally{$s.Dispose()}
}
$changes=Get-Content -Raw -LiteralPath (Join-Path $edits 'selection.json')|ConvertFrom-Json
$lookup=@{}
foreach($item in $changes.sectors){
    if($item.depot -cnotmatch '^base\\worlds\\03_night_city\\_compiled\\default\\exterior_(1_17|2_16|2_17)_3_0\.streamingsector$'){throw 'Unexpected edit scope'}
    $lookup.Add((Key $item.depot),$item)
}
if($lookup.Count -ne 3){throw 'Expected three distinct sectors'}
$world=Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'work/world_02/inventory.json')|ConvertFrom-Json
$providers=[Collections.Generic.List[object]]::new()
foreach($name in 'archive/pc','mods','r6/cache/modded'){
    $repo=Join-Path $base.game_root $name
    if(!(Test-Path -LiteralPath $repo)){continue}
    Plain $repo
    if(@(Get-ChildItem -LiteralPath $repo -Recurse -Force -Attributes ReparsePoint).Count){throw 'Linked archive folder'}
    foreach($f in Get-ChildItem -LiteralPath $repo -Filter '*.archive' -File -Recurse){
        $a=Archive $f.FullName
        foreach($k in $lookup.Keys){
            if(!$a.Files.ContainsKey($k)){continue}
            $hit=@($world.hits|Where-Object {$_.depot -ceq $lookup[$k].depot -and $_.archive -ceq $f.Name})
            if($hit.Count -ne 1 -or $f.Name -notin 'basegame_3_nightcity.archive','ep1_1_nightcity.archive' -or (Digest $a.Files[$k]) -cne $hit[0].sha256){throw "Unexpected sector provider $f"}
            $providers.Add([ordered]@{depot=$lookup[$k].depot;archive=$f.Name;sha256=$hit[0].sha256})
        }
    }
}
if($providers.Count -ne 6){throw 'Missing or duplicate native provider'}
$old=Archive $installed
if($old.Files.Count -ne 1776){throw 'Unexpected consolidated inventory'}
$source=Join-Path $out 'source'
$digests=@{}
foreach($f in Get-ChildItem -LiteralPath $donors -Recurse -File){
    $name=[IO.Path]::GetRelativePath($donors,$f.FullName);$key=Key $name;$hash=Hash $f.FullName
    if(!$old.Files.ContainsKey($key) -or (Digest $old.Files[$key]) -cne $hash){throw "Donor differs from installed archive $name"}
    $target=Join-Path $source $name;[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target))
    [IO.File]::Copy($f.FullName,$target,$false);$digests.Add($key,$hash)
}
if($digests.Count -ne $old.Files.Count){throw 'Incomplete installed source'}
foreach($key in $lookup.Keys){
    $item=$lookup[$key];$p=Join-Path $edits $item.depot
    $ep1=@($providers|Where-Object {$_.depot -ceq $item.depot -and $_.archive -ceq 'ep1_1_nightcity.archive'})
    if($ep1.Count -ne 1 -or $ep1[0].sha256 -cne $item.native -or (Hash $p) -cne $item.candidate){throw 'Sector input drift'}
    $target=Join-Path $source $item.depot;[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target))
    [IO.File]::Copy($p,$target,$false);$digests.Add($key,$item.candidate)
}
$packed=Join-Path $out $relative;[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($packed))
$s=[IO.File]::Open($packed,'CreateNew','Write')
try{
    if(!([WolvenKit.RED4.Archive.IO.ArchiveWriter]::new($hashes,[WolvenKit.SerilogWrapper]::new())).WriteArchive([IO.DirectoryInfo]::new($source),$s)){throw 'Pack failed'}
}finally{$s.Dispose()}
$back=Archive $packed
if($back.Files.Count -ne $digests.Count){throw 'Different packed inventory'}
foreach($key in $digests.Keys){
    if(!$back.Files.ContainsKey($key) -or (Digest $back.Files[$key]) -cne $digests[$key]){throw "Packed member drift at $key"}
}
foreach($key in $lookup.Keys){
    $target=Join-Path $out ('readback/'+$lookup[$key].depot)
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($target))
    $s=[IO.File]::Open($target,'CreateNew','Write')
    try{$back.Files[$key].Extract($s)}finally{$s.Dispose()}
}
[ordered]@{before=(Hash $installed);candidate=(Hash $packed);bytes=(Get-Item -LiteralPath $packed).Length;
    native_providers=$providers.ToArray();before_members=$old.Files.Count;candidate_members=$back.Files.Count;preserved=$old.Files.Count} |
    ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $out 'pack.json') -Encoding utf8NoBOM
"Packed $($digests.Count) members and read all of them back"
