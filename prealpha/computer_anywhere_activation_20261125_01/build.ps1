param([ValidatePattern('^build_[0-9]+$')][string]$OutputName='build_01')
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$baseline = Join-Path $repo 'prealpha/computer_net_20261125_01/installed_manifest.json'
$external = Join-Path $repo 'prealpha/computer_anywhere_20261125_01/installed.json'
if ((Get-FileHash -LiteralPath $baseline).Hash -cne '3E5E4CFFF98126BBAD2C4AAA09D7FA201C156E183C9DFD850EBF9F184CF93156' -or
    (Get-FileHash -LiteralPath $external).Hash -cne '679D7B1892DC918DF1C484DEA4DFF44B5062A277BE0CBF13A0DD8ADE952E7EAA') {throw 'Different installation manifests'}
$tower = Get-Content -Raw -LiteralPath $baseline | ConvertFrom-Json
$mods = Get-Content -Raw -LiteralPath $external | ConvertFrom-Json
$game = $tower.game_root
$runtimeDeps=@($mods.dependencies | Where-Object {$_.path -match '^(archive/pc/mod/|red4ext/)'})
foreach ($row in @($tower.core_files)+@($tower.recap_companion)+@($mods.files)+$runtimeDeps) {
    if ((Get-FileHash -LiteralPath (Join-Path $game $row.path)).Hash -cne $row.sha256) {throw "Input changed: $($row.path)"}
}
$work = Join-Path $PSScriptRoot ('work/'+$OutputName)
if (Test-Path -LiteralPath $work) {throw 'Build output exists'}
$sources = Join-Path $work 'source'
$review = Join-Path $work 'review'
$installFiles = Join-Path $work 'payload/archive/pc/mod'
foreach ($dir in $sources,$review,$installFiles) {[void][IO.Directory]::CreateDirectory($dir)}
$entryDepot = 'towercontinued\compat\computer_anywhere\h10_entry.questphase'
$bodyDepot = 'towercontinued\compat\computer_anywhere\tablet.questphase'
$archiveName = 'PTFR_ComputerAnywhere_Compat.archive'
$hs = [WolvenKit.Common.Services.HashService]::new()
$hs.Load()
function OpenArchive([string]$file) {
    $a=$null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($file,$hs,[ref]$a).ToString() -cne 'NoError') {throw "Unreadable archive $file"}
    return $a
}
function Key([string]$depot) {[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($depot)}
function Extract($archive,[string]$depot,[string]$out) {
    $s=[IO.File]::Open($out,'CreateNew','Write')
    try {$archive.Files[(Key $depot)].Extract($s)} finally {$s.Dispose()}
}
function Donor([string]$archive,[string]$depot,[string]$name,[string]$expected) {
    $raw=Join-Path $review $name
    Extract (OpenArchive (Join-Path $game $archive)) $depot $raw
    if ((Get-FileHash -LiteralPath $raw).Hash -cne $expected) {throw "Unexpected $depot"}
    $file=Read-Cr2wFile $raw
    Export-Cr2wJson $file ($raw+'.json')
    return $file
}
$controller=Donor 'archive/pc/mod/ComputerAnywhere.archive' 'base\quest\deceptious_quests\deceptious_quest_23.questphase' 'computer.phase' 'EE4A3A9B85B354D2522FC3DAF2F7E68979673482E3755F4A6AF5F06741AB71AC'
$core=Donor 'archive/pc/mod/zDeceptiousQuestCore.archive' 'base\quest\minor_quests\mq000\mq000.questphase' 'core.phase' 'E3F89E2A5A8217DCBE27D808A62CE4473E0FF667D4EE91379DFC5057BAF7CC44'
$native=Donor 'archive/pc/content/basegame_4_gamedata.archive' 'base\quest\cyberpunk2077.questphase' 'main.phase' '78D8AFD0784575216B090F003610CA973BE9D1781BAB948C9E4DC12006D750B2'
$ep1=Donor 'archive/pc/ep1/ep1_2_gamedata.archive' 'ep1\quest\ep1.quest' 'expansion.quest' 'A7021A4BF056C48DBDDE4C526E5C6462E7F71B5307861875000B100598048632'
$baseGraph=$core.RootChunk.Graph.Chunk
foreach ($id in 13,103) {$baseGraph=(Get-QuestNode $baseGraph $id).PhaseGraph.Chunk}
$slots=(Get-QuestNode $baseGraph 999).PhaseGraph.Chunk
$h10=(Get-QuestNode $baseGraph 2).Condition.Chunk
$outside=(Get-QuestNode $baseGraph 4).Condition.Chunk
$dqcReady=(Get-QuestNode $slots 44).Condition.Chunk
$legacy=(Get-QuestNode $slots 83).Condition.Chunk
$delay=(Get-QuestNode $slots 39).Condition.Chunk
$journal=(Get-QuestNode $native.RootChunk.Graph.Chunk 106).Condition.Chunk
if ($legacy.TriggerAreaRef.ToString() -cne '#deceptious_qc_23' -or $h10.TriggerAreaRef.ToString() -cne '#mq000_tr_vs_apartment') {throw 'Different native entry'}

# Read the controller into its own document. All sockets, graph handles, scene
# references and control flow stay in that document. Its one world lease is
# unrelated to the tablet, and would request the Arasaka Tower location in 2079.
if ($controller.RootChunk.PhasePrefabs.Count -ne 1 -or $controller.RootChunk.PhasePrefabs[0].PrefabNodeRef.ToString() -cne '#loc_arasaka_tower') {throw 'Unknown tablet support manifest'}
$controller.RootChunk.PhasePrefabs.Clear()
Write-Cr2wFile $controller (Join-Path $sources $bodyDepot)

function Logic([string]$op,[object[]]$children) {
    $c=[WolvenKit.RED4.Types.questLogicalCondition]::new()
    $c.Operation=[WolvenKit.RED4.Types.Enums+questLogicalOperation]$op
    foreach ($part in $children) {Add-RedHandle $c.Conditions $part}
    return $c
}
function Fact([string]$name,[int]$value,[string]$op='Equal') {
    New-FactCondition $name $value ([WolvenKit.RED4.Types.Enums+EComparisonType]$op)
}
$claim='PTFR_ComputerAnywhere_H10Claim'
function Fresh {
    Logic 'AND' @((Fact $claim 0),(Fact 'deceptious_quest_23' 0),(Fact 'can_do_comp' 0))
}
function Occupied {
    Logic 'OR' @((Fact $claim 0 'NotEqual'),(Fact 'deceptious_quest_23' 0 'NotEqual'),(Fact 'can_do_comp' 0 'NotEqual'))
}
function Genuine {
    $checks=[ordered]@{PostTowerFreeRoamActive=1;PTFRP0_DR13=1;PTFRPA2_Finished=1;PTFRPA2_Fault=0;q307_done=1;q307_finished=1;q307_2079=1;q307_main_game_killed=1;q307_ep1_killed=1;q307_active=0;q307_debug_reset=0;q115_point_of_no_return=0}
    $tests=@(foreach ($c in $checks.GetEnumerator()) {Fact $c.Key $c.Value})
    Logic 'AND' ($tests+@($journal.DeepCopy()))
}
function Inside([string]$marker) {
    $c=$h10.DeepCopy()
    $c.TriggerAreaRef=[WolvenKit.RED4.Types.NodeRef]$marker
    return $c
}
function Eligible {
    Logic 'AND' @((Genuine),(Fact 'PTFRH1_Ready' 1),(Fact 'PTFRH1_Fault' 0),(Fact 'PTFRH1_h10_Entitled' 1),
        (Fact 'PTFRH1_h10_AccessApplied' 1),$dqcReady.DeepCopy(),$h10.DeepCopy(),
        (Inside '$/03_night_city/#AnywhereComp_tr'),(Inside '$/03_night_city/ne3/#AnywhereLogic/#AnywhereLogic_tr'))
}
function WaitNode([int]$id,$condition) {
    $n=[WolvenKit.RED4.Types.questPauseConditionNodeDefinition]::new()
    $n.Id=[uint16]$id
    Set-RedHandleProperty $n Condition $condition
    [void](New-QuestSocket $n CutDestination CutDestination)
    [void](New-QuestSocket $n In Input)
    [void](New-QuestSocket $n Out Output)
    return $n
}
$graph=[WolvenKit.RED4.Types.questGraphDefinition]::new()
function Put($node) {Add-RedHandle $graph.Nodes $node}
function Edge([int]$from,[string]$socket,[int]$to,[string]$dest='In') {
    [void](Connect-QuestSockets (Get-QuestSocket (Get-QuestNode $graph $from) $socket) (Get-QuestSocket (Get-QuestNode $graph $to) $dest))
}
Put (New-InputNode 0 In1)
Put (WaitNode 1 (Genuine))
Put (New-ConditionNode 2 (Fresh))
Put (WaitNode 3 (Logic 'OR' @((Occupied),(Eligible))))
Put (New-ConditionNode 4 (Fresh))
Put (WaitNode 5 $delay.DeepCopy())
Put (New-ConditionNode 6 (Logic 'AND' @((Eligible),(Fresh))))
Put (New-ConditionNode 7 $legacy.DeepCopy())
Put (New-SetFactNode 8 $claim 1)
$child=[WolvenKit.RED4.Types.questPhaseNodeDefinition]::new()
$child.Id=[uint16]9
$child.PhaseResource=[Activator]::CreateInstance($child.GetType().GetProperty('PhaseResource').PropertyType,[object[]]@([WolvenKit.RED4.Types.ResourcePath]$bodyDepot))
[void](New-QuestSocket $child CutDestination CutDestination)
[void](New-QuestSocket $child In1 Input)
[void](New-QuestSocket $child Out1 Output)
Put $child

# Only the actual child's normal terminating output arms another H10 visit.
# The native reset can leave can_do_comp stale. It is safe to ignore that
# display flag for a child whose termination this same wrapper just received.
Put (WaitNode 10 $outside.DeepCopy())
Put (WaitNode 11 (Logic 'OR' @((Fact 'deceptious_quest_23' 0 'NotEqual'),(Eligible))))
Put (New-ConditionNode 12 (Fact 'deceptious_quest_23' 0))
Put (WaitNode 13 $delay.DeepCopy())
Put (New-ConditionNode 14 (Logic 'AND' @((Eligible),(Fact 'deceptious_quest_23' 0),(Fact $claim 1))))
Put (New-ConditionNode 15 $legacy.DeepCopy())
Put (New-OutputNode 99 Out1)

Edge 0 Out 1; Edge 1 Out 2; Edge 2 False 99; Edge 2 True 3
Edge 3 Out 4; Edge 4 False 99; Edge 4 True 5; Edge 5 Out 6
Edge 6 False 3; Edge 6 True 7; Edge 7 True 99; Edge 7 False 8
Edge 8 Out 9 In1; Edge 9 Out1 10; Edge 10 Out 11
Edge 11 Out 12; Edge 12 False 99; Edge 12 True 13; Edge 13 Out 14
Edge 14 False 11; Edge 14 True 15; Edge 15 True 99; Edge 15 False 9 In1
$root=[WolvenKit.RED4.Types.questQuestPhaseResource]::new()
Set-RedHandleProperty $root Graph $graph
$entry=[WolvenKit.RED4.Archive.CR2W.CR2WFile]::new()
$entry.RootChunk=$root
Write-Cr2wFile $entry (Join-Path $sources $entryDepot)
$packed=Join-Path $installFiles $archiveName
$s=[IO.File]::Open($packed,'CreateNew','Write')
try {
    $writer=[WolvenKit.RED4.Archive.IO.ArchiveWriter]::new($hs,[WolvenKit.SerilogWrapper]::new())
    if (!$writer.WriteArchive([IO.DirectoryInfo]::new($sources),$s)) {throw 'Packing failed'}
} finally {$s.Dispose()}
[IO.File]::Copy((Join-Path $PSScriptRoot 'compat.archive.xl'),$packed+'.xl',$false)
$back=OpenArchive $packed
if ($back.Files.Count -ne 2) {throw 'Unexpected archive inventory'}
foreach ($depot in $entryDepot,$bodyDepot) {
    $raw=Join-Path $review ([IO.Path]::GetFileName($depot))
    Extract $back $depot $raw
    if ((Get-FileHash -LiteralPath $raw).Hash -cne (Get-FileHash -LiteralPath (Join-Path $sources $depot)).Hash) {throw "Packed mismatch: $depot"}
    Export-Cr2wJson (Read-Cr2wFile $raw) ($raw+'.json')
}
[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'work/selected_build.txt'),$OutputName)
Write-Output "Built and independently read back the H10 entry and tablet controller."
