param([ValidatePattern('^package_\d+$')][string]$Output='package_01')
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$ws=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$prior=Join-Path $ws 'prealpha/kerry_villa_stability_20261120_01'
$work=Join-Path $PSScriptRoot 'work'
$outputPath=Join-Path $work $Output
$source=Join-Path $prior 'work/pack_01/source'
$manifest=Join-Path $prior 'installed_manifest.json'
$relative='archive/pc/mod/zzzz_PTFR_Combined.archive'
$depot='towercontinued\housing_h1\native\kerry_visitor_owner.questphase'
function Hash($path){(Get-FileHash -LiteralPath $path).Hash}
function Plain($path){
    for($p=[IO.FileInfo]::new([IO.Path]::GetFullPath($path));$p;){
        if((Test-Path -LiteralPath $p.FullName) -and ((Get-Item -Force -LiteralPath $p.FullName).Attributes -band [IO.FileAttributes]::ReparsePoint)){throw "Linked path $p"}
        $p=if($p -is [IO.FileInfo]){$p.Directory}else{$p.Parent}
    }
}
if((Hash $manifest) -cne '40805090D353CC9B877B7FF25A3BD96CA9D38EFE889D190B4DD4DD67D89ECCA8'){throw 'Installation manifest changed'}
$game=(Get-Content -Raw -LiteralPath (Join-Path $ws 'prealpha/tower_startup_recap_20261119_01/installed_manifest.json') | ConvertFrom-Json).game_root
$state=Get-Content -Raw -LiteralPath $manifest|ConvertFrom-Json
$installed=Join-Path $game $relative
foreach($p in $source,$outputPath,$installed,(Join-Path $work 'inputs_01')){Plain $p}
if((Test-Path -LiteralPath $outputPath) -or @(Get-ChildItem -LiteralPath $source -Recurse -Force -Attributes ReparsePoint).Count){throw 'Expected fresh output and plain donors'}
foreach($r in @($state.core_files)+@($state.recap_companion)){
    if((Hash (Join-Path $game $r.path)) -cne $r.sha256){throw "Installed drift at $($r.path)"}
}
$owner=Join-Path $work 'inputs_01/owner.questphase'
$donor=Join-Path $work 'inputs_01/donor.questphase'
if((Hash $owner) -cne '44FB1941A911AA211AE8D237E93EE09B70158AAD9A30CB8E36FBF962F02156E4' -or
   (Hash $donor) -cne 'C66281507208AB595036DBF155D16A1BEF35BD267A8DD0D65C63A70053B97E79'){throw 'Quest inputs changed'}
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$file=Read-Cr2wFile $owner
$inner=(Get-QuestNode $file.RootChunk.Graph.Chunk 3).PhaseGraph.Chunk
$wait=(Get-QuestNode $inner 3).Condition.Chunk
$nativeEntry=$wait.Conditions[12].Chunk
if($wait.Operation.ToString() -cne 'AND' -or $wait.Conditions.Count -ne 13 -or $nativeEntry.Operation.ToString() -cne 'AND' -or
   $nativeEntry.Conditions[2].Chunk.TriggerAreaRef.ToString() -cne '#dlc6_apart_kerry_villa_tr_apartment'){throw 'Expected the original villa entry and area test'}
$nativeFile=Read-Cr2wFile $donor
$nativeInner=(Get-QuestNode (Get-QuestNode $nativeFile.RootChunk.Graph.Chunk 42).PhaseGraph.Chunk 197).PhaseGraph.Chunk
$native=(Get-QuestNode $nativeInner 71).Condition.Chunk
$test=$native.Type.Chunk
if($test.ComparisonType.ToString() -cne 'LessOrEqual' -or $test.DistanceDefinition2.Chunk.DistanceValue.ToString() -cne '5' -or
   $test.DistanceDefinition1.Chunk.NodeRef2.Reference.ToString() -cne '#sq028_kerry_vinyl_switch'){throw 'Native player-to-device comparison changed'}
$near=[WolvenKit.RED4.Types.questLogicalCondition]::new()
$near.Operation=[WolvenKit.RED4.Types.Enums+questLogicalOperation]::OR
$prefab='$/03_night_city/c_westbrook/north_oaks/loc_q108_kerrys_villa_prefabIKUFJJA/loc_q108_kerrys_villa_questdesign_prefab5U7U74A/#dlc6_apart_kerry_villa/dlc6_apart_kerry_villa_interactions_prefabZ56FNII/'
foreach($name in '#dlc6_apart_kerry_villa_apartment_scene_stash','#dlc6_apart_kerry_invis_wardrobe'){
    $distance=$native.DeepCopy()
    $distance.Type.Chunk.DistanceDefinition1.Chunk.NodeRef2.Reference=[WolvenKit.RED4.Types.NodeRef]::op_Implicit($prefab+$name)
    $distance.Type.Chunk.DistanceDefinition2.Chunk.DistanceValue=[single]32
    Add-RedHandle $near.Conditions $distance
}
Add-RedHandle $wait.Conditions $near
$staged=Join-Path $outputPath 'source'
[void][IO.Directory]::CreateDirectory($staged)
$hashes=[WolvenKit.Common.Services.HashService]::new();$hashes.Load()
function Archive($path){
    $a=$null
    if(([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($path,$hashes,[ref]$a).ToString() -cne 'NoError'){throw "Unreadable archive $path"}
    $a
}
function Digest($entry){
    $m=[IO.MemoryStream]::new()
    try{$entry.Extract($m);$m.Position=0;[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($m))}finally{$m.Dispose()}
}
$live=Archive $installed
if($live.Files.Count -ne 1779){throw 'Unexpected live archive member count'}
$expected=@{}; $ownerKey=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($depot)
foreach($f in Get-ChildItem -LiteralPath $source -Recurse -File){
    $name=[IO.Path]::GetRelativePath($source,$f.FullName); $k=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($name)
    $hash=Hash $f.FullName
    if(!$live.Files.ContainsKey($k) -or (Digest $live.Files[$k]) -cne $hash){throw "Unverified installed member $name"}
    $dest=Join-Path $staged $name; [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dest))
    if($k -eq $ownerKey){
        if($name -cne $depot -or $hash -cne (Hash $owner)){throw 'Owner identity mismatch'}
        Write-Cr2wFile $file $dest
        $hash=Hash $dest
        if($hash -ceq (Hash $owner)){throw 'Missing distance change'}
    }else{[IO.File]::Copy($f.FullName,$dest,$false)}
    $expected.Add($k,$hash)
}
if($expected.Count -ne $live.Files.Count -or !$expected.ContainsKey($ownerKey)){throw 'Incomplete member inventory'}
$packed=Join-Path $outputPath $relative
[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($packed))
$stream=[IO.File]::Open($packed,'CreateNew','Write')
try{
    if(!([WolvenKit.RED4.Archive.IO.ArchiveWriter]::new($hashes,[WolvenKit.SerilogWrapper]::new())).WriteArchive([IO.DirectoryInfo]::new($staged),$stream)){throw 'Packing failed'}
}finally{$stream.Dispose()}
$back=Archive $packed
if($back.Files.Count -ne $expected.Count){throw 'Packed inventory changed'}
foreach($k in $expected.Keys){
    if(!$back.Files.ContainsKey($k) -or (Digest $back.Files[$k]) -cne $expected[$k]){throw "Packed member differs $k"}
}
$stream=[IO.File]::Open((Join-Path $outputPath 'packed.questphase'),'CreateNew','Write')
try{$back.Files[$ownerKey].Extract($stream)}finally{$stream.Dispose()}
[ordered]@{baseline=(Hash $installed);archive=(Hash $packed);old_owner=(Hash $owner);new_owner=$expected[$ownerKey];preserved=($expected.Count-1);members=$expected.Count;depot=$depot} |
    ConvertTo-Json | Set-Content -LiteralPath (Join-Path $outputPath 'pack.json') -Encoding utf8NoBOM
"Packed and checked all $($expected.Count) members"
