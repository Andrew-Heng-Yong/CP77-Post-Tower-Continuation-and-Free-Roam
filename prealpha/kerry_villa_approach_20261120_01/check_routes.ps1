# Bind both original villa scene callers through the current installed quest roots.
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$ws=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$game=(Get-Content -Raw -LiteralPath (Join-Path $ws 'prealpha/tower_startup_recap_20261119_01/installed_manifest.json')|ConvertFrom-Json).game_root
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$hs=[WolvenKit.Common.Services.HashService]::new(); $hs.Load()
$base='base\quest\'
$dlc='dlc\dlc6_apart\'
$villa=$dlc+'phases\dlc6_apart_kerry_villa.questphase'
$scene=$dlc+'scenes\dlc6_apart_kerry_villa_interactions.scene'
$definitions=@(
    @{file=$base+'cyberpunk2077.quest'; nodes=@(2); target=$base+'cyberpunk2077.questphase'},
    @{file=$base+'cyberpunk2077.questphase'; nodes=@(82,3); target=$base+'additional_game_elements.questphase'},
    @{file=$base+'additional_game_elements.questphase'; nodes=@(17); target=$base+'persistent_content.questphase'},
    @{file=$base+'additional_game_elements.questphase'; nodes=@(22); target=$base+'default_dialogs.questphase'},
    @{file=$base+'persistent_content.questphase'; nodes=@(154,2); target=$base+'minor_quests\mq000\mq000.questphase'},
    @{file=$base+'minor_quests\mq000\mq000.questphase'; nodes=@(13,94); target=$dlc+'phases\dlc6_apart.questphase'},
    @{file=$dlc+'phases\dlc6_apart.questphase'; nodes=@(11,2); target=$villa},
    @{file=$villa; nodes=@(4); target=$scene},
    @{file=$base+'default_dialogs.questphase'; nodes=@(4,15,68,16); target=$scene}
)
$depots=@{}
foreach($row in $definitions){$depots[[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($row.file)]=$row.file}
$rows=[Collections.Generic.List[object]]::new()
foreach($sub in 'archive/pc','mods','r6/cache/modded'){
    $dir=Join-Path $game $sub
    if(!(Test-Path -LiteralPath $dir)){continue}
    foreach($f in Get-ChildItem -LiteralPath $dir -Recurse -File -Filter '*.archive'){
        $a=$null
        if(([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($f.FullName,$hs,[ref]$a).ToString() -cne 'NoError'){throw "Archive unreadable $f"}
        foreach($k in $depots.Keys){
            if(!$a.Files.ContainsKey($k)){continue}
            $m=[IO.MemoryStream]::new()
            try{
                $a.Files[$k].Extract($m);$m.Position=0
                $hash=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($m));$m.Position=0
                $reader=[WolvenKit.RED4.Archive.IO.CR2WReader]::new($m); $res=$null
                $reader.add_ParsingError([WolvenKit.RED4.Types.ParsingErrorEventHandler]{param($e) return ($e -is [WolvenKit.RED4.Types.InvalidDefaultValueEventArgs])})
                if($reader.ReadFile([ref]$res,$true).ToString() -cne 'NoError'){throw "Unreadable quest $($depots[$k])"}
                foreach($check in $definitions|Where-Object file -CEQ $depots[$k]){
                    $graph=$res.RootChunk.Graph.Chunk
                    for($i=0;$i -lt $check.nodes.Count;$i++){
                        $node=Get-QuestNode $graph $check.nodes[$i]
                        if($i -lt $check.nodes.Count-1){$graph=$node.PhaseGraph.Chunk}
                    }
                    $actual=if($node.GetType().Name -ceq 'questSceneNodeDefinition'){$node.SceneFile.DepotPath.ToString()}else{$node.PhaseResource.DepotPath.ToString()}
                    if($actual -cne $check.target){throw "Unexpected current caller $($check.file) in $f"}
                    $rows.Add([pscustomobject]@{resource=$depots[$k];archive=$f.Name;sha256=$hash;nodes=$check.nodes;target=$actual})
                }
            }finally{$m.Dispose()}
        }
    }
}
foreach($c in $definitions){
    if(!@($rows|Where-Object {$_.resource -ceq $c.file -and $_.target -ceq $c.target}).Count){throw "Missing current path $($c.file)"}
}
$rows.ToArray()|ConvertTo-Json -Depth 5
