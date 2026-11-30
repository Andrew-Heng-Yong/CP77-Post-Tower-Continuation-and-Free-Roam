param([switch]$Installed)
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$ws=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$game=(Get-Content -Raw -LiteralPath (Join-Path $ws 'prealpha/tower_startup_recap_20261119_01/installed_manifest.json')|ConvertFrom-Json).game_root
$dep='towercontinued\nomad_camp\relocated_services.questphase'
$target='archive/pc/mod/zzzz_PTFR_Combined.archive.xl'
$work=Join-Path $PSScriptRoot 'work'
[void][Reflection.Assembly]::LoadFrom((Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package/YamlDotNet.dll'))
function Field($node,[string]$name){
    if($node -isnot [YamlDotNet.RepresentationModel.YamlMappingNode]){return $null}
    $key=[YamlDotNet.RepresentationModel.YamlScalarNode]::new($name)
    if($node.Children.ContainsKey($key)){return ,$node.Children[$key]}
    return $null
}
$native=Get-Content -Raw -LiteralPath (Join-Path $work 'inputs/ep1_2_gamedata.archive.ep1.quest.json')|ConvertFrom-Json
$ids=@{};foreach($n in $native.Data.RootChunk.graph.Data.nodes){$ids[[int]$n.Data.id]='native'}
$nativeCount=$ids.Count
$total=0;$ours=0;$files=0
foreach($sub in 'archive/pc','mods','r6/cache/modded'){
    $base=Join-Path $game $sub
    if(!(Test-Path -LiteralPath $base)){continue}
    foreach($file in Get-ChildItem -LiteralPath $base -Recurse -File -Filter '*.xl'){
        $files++;$from=$file.FullName
        if(!$Installed -and $from -ieq (Join-Path $game $target)){$from=Join-Path $work ('package_01/package/'+$target)}
        $yaml=[YamlDotNet.RepresentationModel.YamlStream]::new()
        $reader=[IO.StreamReader]::new($from)
        try{$yaml.Load($reader)}finally{$reader.Dispose()}
        foreach($doc in $yaml.Documents){
            $phases=Field (Field $doc.RootNode 'quest') 'phases'
            if($null -eq $phases){continue}
            foreach($p in $phases.Children){
                $total++
                $path=(Field $p 'path').Value;$parent=(Field $p 'parent').Value
                if($parent -ceq $dep -or ($path -ceq $dep -and $file.FullName -ine (Join-Path $game $target))){throw 'Unexpected external camp registration'}
                if($parent -cne 'ep1\quest\ep1.quest'){continue}
                $inputMap=Field $p 'input';$nodes=Field $inputMap 'node'
                if($null -eq $nodes -or $nodes.Children.Count -ne 1 -or $nodes.Children[0].Value -cne '1' -or (Field $inputMap 'socket').Value -cne 'Out'){throw "Unexpected EP1 connection $path"}
                $crc=65535
                foreach($b in [Text.Encoding]::UTF8.GetBytes($path+':1')){
                    $crc=$crc -bxor ([int]$b -shl 8)
                    for($i=0;$i -lt 8;$i++){if($crc -band 32768){$crc=($crc -shl 1) -bxor 4129}else{$crc=$crc -shl 1};$crc=$crc -band 65535}
                }
                if($ids.ContainsKey($crc)){throw "Duplicate phase ID $crc for $path and $($ids[$crc])"}
                $ids.Add($crc,$path)
                if($path -ceq $dep){
                    if($crc -ne 4842 -or $p.Children.Count -ne 3){throw 'Unexpected camp registration'}
                    $ours++
                }
            }
        }
    }
}
if($ours -ne 1){throw 'Camp must register once'}
[ordered]@{files=$files;all_phases=$total;ep1_registrations=($ids.Count-$nativeCount);native_ids=$nativeCount;camp_id=4842}|ConvertTo-Json -Compress
