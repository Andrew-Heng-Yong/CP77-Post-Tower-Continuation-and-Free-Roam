param([string]$Output = 'cook_03')
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ws = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$parent = Join-Path $ws 'prealpha/ncart_post_tower_20261118_01'
$donor = Join-Path $parent 'work/pack_01/source'
$out = Join-Path $PSScriptRoot ('work/' + $Output)
if ($Output -cnotmatch '^cook_\d+$' -or (Test-Path $out)) {throw 'Fresh cook output required'}
$base = 'towercontinued\sidejobs_s29\native\base\quest\minor_quests\mq040\'
$bar = $base + 'phases\mq040_bar_corpo.questphase'
$scene = $base + 'scenes\mq040_01_bar.scene'
$pins = @{}
$pins[$bar] = 'D429308272546F97BFDA95F7884CDEBB9E2DD645A52084C75D62223342889E7B'
$pins[$scene] = 'ADC1FF444CC509A66FA502BA75E182C6C725A96CD0ABADCCE8CA4B5A57DA79F7'
foreach ($path in $pins.Keys) {
    if ((Get-FileHash -LiteralPath (Join-Path $donor $path)).Hash -cne $pins[$path]) {throw "Baseline changed $path"}
}
$phase = Read-Cr2wFile (Join-Path $donor $bar)
$dialogue = Read-Cr2wFile (Join-Path $donor $scene)
$graph = $phase.RootChunk.Graph.Chunk
$handler = Get-QuestNode $graph 17
$manager = $handler.InterruptionOperations[1].Chunk
$toggle = $handler.InterruptionOperations[0].Chunk
if ($handler.InterruptionOperations.Count -ne 2 -or $manager.ScenarioId.Id.ToString() -ne '0' -or
    $toggle.GetType().Name -cne 'scnToggleInterruption_InterruptionOperation' -or $toggle.Enable.ToString() -notin @('True','1')) {throw 'Unexpected bar scene operations'}

# Reapplying a global enable on load would undo the two authored disable nodes.
# Keep that operation on actual scene entry, before its original outgoing signals.
$sceneGraph = $dialogue.RootChunk.SceneGraph.Chunk
$scnNodes = @{}
foreach ($h in $sceneGraph.Graph) {$scnNodes[[int]$h.Chunk.NodeId.Id.ToString()] = $h.Chunk}
foreach ($pair in @(@(1,1061),@(389,1062),@(527,1063))) {
    $start = $scnNodes[$pair[0]]
    if ($start.GetType().Name -cne 'scnStartNode' -or $start.OutputSockets.Count -ne 1 -or $scnNodes.ContainsKey($pair[1])) {throw 'Unexpected scene entry'}
    $op = [WolvenKit.RED4.Types.scnInterruptManagerNode]::new()
    $op.NodeId.Id = [uint32]$pair[1]
    Add-RedHandle $op.InterruptionOperations $toggle.DeepCopy()
    $oldSocket = $start.OutputSockets[0]
    $op.OutputSockets.Add($oldSocket.DeepCopy())
    $oldSocket.Destinations.Clear()
    $dest = [WolvenKit.RED4.Types.scnInputSocketId]::new()
    $dest.NodeId.Id = [uint32]$pair[1]
    $dest.IsockStamp.Name = [uint16]0
    $dest.IsockStamp.Ordinal = [uint16]0
    $oldSocket.Destinations.Add($dest)
    Add-RedHandle $sceneGraph.Graph $op
}
$handler.InterruptionOperations.RemoveAt(0)
$handler.ReapplyInterruptionOperationsAfterGameLoad = $true
$room = (Get-QuestNode (Get-QuestNode $graph 90).PhaseGraph.Chunk 2).Condition.Chunk.TriggerAreaRef
if ($room.ToString() -cne '#mq040_tr_elcoyote') {throw 'Unexpected native bar trigger'}
$outside = [WolvenKit.RED4.Types.scnCheckTriggerInterruptCondition]::new()
$outside.Params.Inside = $false
$outside.Params.TriggerArea = $room
$interrupt = $manager.ScenarioOperations[0].Chunk
if ($interrupt.InterruptConditions.Count -ne 1 -or $interrupt.InterruptConditions[0].Chunk.Params.Distance.ToString() -ne '20') {throw 'Unexpected interruption predicate'}
$interrupt.InterruptConditions.Clear()
Add-RedHandle $interrupt.InterruptConditions $outside
$inside = [WolvenKit.RED4.Types.scnCheckTriggerReturnCondition]::new()
$inside.Params.Inside = $true
$inside.Params.TriggerArea = $room
$resume = [WolvenKit.RED4.Types.scnOverrideReturnConditions_InterruptionScenarioOperation]::new()
Add-RedHandle $resume.ReturnConditions $inside
Add-RedHandle $manager.ScenarioOperations $resume

# Native 80 already published the marker. On first approach, go straight to
# the same scene. Keep 81 and its original continuation for old activations.
$from = Get-QuestSocket (Get-QuestNode $graph 47) 'Out'
$old = Get-QuestSocket (Get-QuestNode $graph 81) 'Inactive'
$startScene = Get-QuestSocket $handler 'bar_encounter_in'
if ($from.Connections.Count -ne 1 -or $old.Connections.Count -ne 1 -or $startScene.Connections.Count -ne 1 -or
    ![object]::ReferenceEquals($from.Connections[0].Chunk,$old.Connections[0].Chunk)) {throw 'Unexpected marker wiring'}
$edge = $from.Connections[0].Chunk
$old.Connections.Clear()
Set-RedHandleProperty $edge Destination $startScene
Add-RedHandle $startScene.Connections $edge

foreach ($item in @(@($bar,$phase),@($scene,$dialogue))) {
    $raw = Join-Path $out ('source/' + $item[0])
    Write-Cr2wFile $item[1] $raw
    Export-Cr2wJson (Read-Cr2wFile $raw) ($raw+'.json')
}
Write-Output 'Cooked and read back the two private bar resources.'
