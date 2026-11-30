param([ValidatePattern('^cook_\d+$')][string]$Output='cook_01')
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
$ws=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$helpers=Get-Content -Raw -LiteralPath (Join-Path $ws 'tools/build_fresh_gigs_b5.ps1')
$start=$helpers.IndexOf('function ClearB5(')
. ([scriptblock]::Create($helpers.Substring($start,$helpers.IndexOf('$pauseTemplate=')-$start)))
$work=Join-Path $PSScriptRoot 'work'
$out=Join-Path $work $Output
if(Test-Path -LiteralPath $out){throw 'Cook output is occupied'}
$inventory=(Get-Content -Raw -LiteralPath (Join-Path $work 'inputs/providers.json') | ConvertFrom-Json).members
function Donor([string]$label){
    $rows=@($inventory|Where-Object label -ceq $label)
    if($rows.Count -ne 1){throw "Ambiguous $label"}
    $file=Join-Path $work ('inputs/'+$rows[0].archive+'.'+[IO.Path]::GetFileName($rows[0].depot))
    if((Get-FileHash -LiteralPath $file).Hash -cne $rows[0].sha256){throw "Donor changed: $label"}
    Read-Cr2wFile $file
}
$regional=(Donor 'regional').RootChunk.Graph.Chunk
$inland=Donor 'inland'
if($inland.EmbeddedFiles[0].FileName.ToString() -cne 'base\quest\side_quests\sq027\phases\subphases\sq027_switch_camp_variants.questphase'){throw 'Wrong embedded camp graph'}
$camp=NestedB5 $inland.EmbeddedFiles[0].Content.Graph.Chunk @(40)
$main=(Donor 'main').RootChunk.Graph.Chunk
$pause=Get-QuestNode $main 106
function WaitNode([int]$id,$condition){
    $n=$pause.DeepCopy();$n.Id=[uint16]$id;ClearB5 $n
    Set-RedHandleProperty $n Condition $condition
    return $n
}
function CopyNode($source,[int]$id,[int]$newID){
    $old=Get-QuestNode $source $id
    $new=$old.DeepCopy();$new.Id=[uint16]$newID;ClearB5 $new
    if($old.GetType().Name -ceq 'questPhaseNodeDefinition'){RewireB5 $new.PhaseGraph.Chunk $old.PhaseGraph.Chunk}
    return $new
}
function Logic([string]$op,$conditions){
    $c=[WolvenKit.RED4.Types.questLogicalCondition]::new()
    $c.Operation=[WolvenKit.RED4.Types.Enums+questLogicalOperation]$op
    foreach($condition in $conditions){Add-RedHandle $c.Conditions $condition}
    return $c
}
# Use complementary predicates so a lost camp or shop releases its existing lease once.
function Permit([string]$shop,[bool]$lost){
    $tests=@(
        @('PostTowerFreeRoamActive',1,'Equal','NotEqual'),
        @('PTFRPA2_Fault',0,'Equal','NotEqual'),
        @('sq027_done',0,'Greater','LessOrEqual'),
        @('sq027_camp_moved',0,'Greater','LessOrEqual'),
        @('nomad_camp_02_active_default',0,'Greater','LessOrEqual'),
        @('nomad_camp_01_active_default',0,'Equal','NotEqual'),
        @('sq027_camp_abandoned',0,'Equal','NotEqual')
    )
    if($shop){
        $tests+=,@(('bls_ina_se1_'+$shop+'_01_default_on'),0,'Greater','LessOrEqual')
        $tests+=,@('nomad_camp_01_active_combat',1,'Less','GreaterOrEqual')
    }
    $op=if($lost){'OR'}else{'AND'}
    $index=if($lost){3}else{2}
    $conditions=foreach($t in $tests){New-FactCondition $t[0] $t[1] ([WolvenKit.RED4.Types.Enums+EComparisonType]$t[$index])}
    return (Logic $op $conditions)
}
$graph=[WolvenKit.RED4.Types.questGraphDefinition]::new()
$edges=[Collections.Generic.List[object]]::new()
function Edge([int]$from,[string]$socket,[int]$to,[string]$inputSocket='In'){$edges.Add(@($from,$socket,$to,$inputSocket))}
function Put($n){AddNodeB5 $graph $n}
$gate=AllB5 ([ordered]@{PostTowerFreeRoamActive=1;PTFRPA2_Finished=1;PTFRPA2_Fault=0;q307_done=1;q307_finished=1;q307_2079=1;q307_main_game_killed=1;q307_ep1_killed=1;q307_active=0;q307_debug_reset=0;q115_point_of_no_return=0;PTFRNomadCamp_Issued=0})
Add-RedHandle $gate.Conditions $pause.Condition.Chunk.DeepCopy()
Put (New-InputNode 0 'In1')
Put (WaitNode 1 $gate)
Put (New-ConditionNode 2 $gate.DeepCopy())
Put (New-SetFactNode 3 'PTFRNomadCamp_Issued' 1)
Edge 0 Out 1;Edge 1 Out 2;Edge 2 False 1;Edge 2 True 3

# Re-enter only through the original approach/area test. Re-arm world variants
# when the service becomes available, without rewriting them on ordinary visits.
function Service($base,$shop,$source,$setup,$delay,$approach,$nativeLeaf,$far){
    $allow=Permit $shop $false
    $lost=Permit $shop $true
    Put (WaitNode $base $allow)
    Edge 3 Out $base
    $tail=$base
    foreach($id in $setup){
        Put (CopyNode $source $id ($tail+1))
        Edge $tail Out ($tail+1);$tail++
    }
    if($delay){
        Put (CopyNode $source $delay ($tail+1))
        Edge $tail Out ($tail+1);$tail++
    }
    $wait=$base+4;$check=$base+5;$near=$base+6;$lease=$base+7
    Put (WaitNode $wait (Logic 'OR' @($approach.DeepCopy(),$lost.DeepCopy())))
    Put (New-ConditionNode $check $allow.DeepCopy())
    Put (New-ConditionNode $near $approach.DeepCopy())
    $inner=$nativeLeaf.PhaseGraph.Chunk
    $release=Get-QuestNode $inner $far
    Set-RedHandleProperty $release Condition (Logic 'OR' @($release.Condition.Chunk.DeepCopy(),$lost.DeepCopy()))
    if($shop){
        $sceneWait=Get-QuestNode $inner 3
        Set-RedHandleProperty $sceneWait Condition (Logic 'AND' @($sceneWait.Condition.Chunk.DeepCopy(),$allow.DeepCopy()))
    }
    Put $nativeLeaf
    Edge $tail Out $wait;Edge $wait Out $check;Edge $check False $base;Edge $check True $near
    Edge $near False $wait;Edge $near True $lease In1;Edge $lease Out1 $wait
}
$gun=NestedB5 $regional @(1,10)
$doc=NestedB5 $regional @(10,22)
Service 10 'gunsmith' $gun @(13,16) 9 (Get-QuestNode $gun 24).Condition.Chunk (CopyNode $gun 18 17) 11
Service 30 'ripperdoc' $doc @(10,8) 9 (Get-QuestNode $doc 18).Condition.Chunk (CopyNode $doc 12 37) 16
$area=NestedB5 $camp @(72)
Service 50 '' $camp @(31,8) 0 (Get-QuestNode $area 2).Condition.Chunk (CopyNode $area 4 57) 2
RebuildB5 $graph $edges.ToArray()
$root=[WolvenKit.RED4.Types.questQuestPhaseResource]::new()
Set-RedHandleProperty $root Graph $graph
$file=[WolvenKit.RED4.Archive.CR2W.CR2WFile]::new();$file.RootChunk=$root
[void][IO.Directory]::CreateDirectory($out)
$path=Join-Path $out 'relocated_services.questphase'
Write-Cr2wFile $file $path
Export-Cr2wJson (Read-Cr2wFile $path) ($path+'.json')
Write-Output (Get-FileHash -LiteralPath $path).Hash
