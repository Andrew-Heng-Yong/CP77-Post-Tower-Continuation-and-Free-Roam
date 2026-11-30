param([ValidatePattern('^cook_[0-9]+$')][string]$Output = 'cook_01')
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ws = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$prior = Join-Path $ws 'prealpha/raymond_bar_reentry_20261119_01'
$donor = Join-Path $prior 'work/pack_03/source'
$out = Join-Path $PSScriptRoot "work/$Output/source"
if (Test-Path -LiteralPath (Split-Path $out -Parent)) { throw 'Fresh cook output required' }
$prefix = 'towercontinued\sidejobs_s29\native\base\quest\minor_quests\mq040\'
$bar = $prefix + 'phases\mq040_bar_corpo.questphase'
$scene = $prefix + 'scenes\mq040_01_bar.scene'
$fact = 'PTFRS29_mq040_biosculpt_BarPresence'
if ((Get-FileHash -LiteralPath (Join-Path $donor $bar)).Hash -cne 'E7EE4A8D6CB2D4C222D178820D6A01B7816EAB3290674C1A44FF19145044CE15' -or
    (Get-FileHash -LiteralPath (Join-Path $donor $scene)).Hash -cne '3D01A13FA46E8B19151287568B69544766F7AE900CE50D0E5C98D51E51B31767') { throw 'Unexpected private bar resources' }

function New-RoomCondition([bool]$Inside) {
    $comparison = [WolvenKit.RED4.Types.scnVarComparison_FactConditionType]::new()
    $comparison.Params.FactName = $fact
    $comparison.Params.ComparisonType = [WolvenKit.RED4.Types.Enums+EComparisonType]::Equal
    if ($Inside) {
        $comparison.Params.Value = 1
        $condition = [WolvenKit.RED4.Types.scnCheckFactReturnCondition]::new()
    } else {
        $comparison.Params.Value = 2
        $condition = [WolvenKit.RED4.Types.scnCheckFactInterruptCondition]::new()
    }
    Set-RedHandleProperty $condition.Params 'FactCondition' $comparison
    return $condition
}

function Set-RoomConditions($Interrupt, $Return) {
    if ($Interrupt.Count -ne 1 -or $Return.Count -ne 1) { throw 'Unexpected scene conditions' }
    $Interrupt.Clear()
    $Return.Clear()
    Add-RedHandle $Interrupt (New-RoomCondition $false)
    Add-RedHandle $Return (New-RoomCondition $true)
}

function Add-RoomObservation($Graph, [int]$From, [int]$To, [int]$Id, [int]$Value) {
    $source = Get-QuestSocket (Get-QuestNode $Graph $From) 'Out'
    $destination = Get-QuestSocket (Get-QuestNode $Graph $To) 'In'
    if ($source.Connections.Count -ne 1 -or @($Graph.Nodes | Where-Object { $_.Chunk.Id.ToString() -eq "$Id" }).Count) {
        throw 'Room observation source changed'
    }
    $edge = $source.Connections[0].Chunk
    if (![object]::ReferenceEquals($edge.Destination.Chunk, $destination)) { throw 'Unexpected room edge' }
    $node = New-SetFactNode $Id $fact $Value
    Add-RedHandle $Graph.Nodes $node
    $inputSocket = Get-QuestSocket $node 'In'
    $match = @($destination.Connections | Where-Object { [object]::ReferenceEquals($_.Chunk, $edge) })
    if ($match.Count -ne 1) { throw 'Room edge has no unique reverse reference' }
    [void]$destination.Connections.Remove($match[0])
    Set-RedHandleProperty $edge 'Destination' $inputSocket
    Add-RedHandle $inputSocket.Connections $edge
    [void](Connect-QuestSockets (Get-QuestSocket $node 'Out') $destination)
}

$phase = Read-Cr2wFile (Join-Path $donor $bar)
$dialogue = Read-Cr2wFile (Join-Path $donor $scene)
$graph = $phase.RootChunk.Graph.Chunk
$watch = (Get-QuestNode $graph 90).PhaseGraph.Chunk
# Write only after the native transition, including its cleanup. Zero means unknown.
Add-RoomObservation $watch 3 4 65010 1
Add-RoomObservation $watch 5 2 65011 2
Add-RoomObservation $watch 8 1 65012 0

$caller = (Get-QuestNode $graph 17).InterruptionOperations[0].Chunk
if ($caller.ScenarioId.Id.ToString() -ne '0' -or $caller.ScenarioOperations.Count -ne 2 -or
    $dialogue.RootChunk.InterruptionScenarios.Count -ne 1) { throw 'Unexpected scene ownership' }
$scenario = $dialogue.RootChunk.InterruptionScenarios[0]
Set-RoomConditions $caller.ScenarioOperations[0].Chunk.InterruptConditions $caller.ScenarioOperations[1].Chunk.ReturnConditions
Set-RoomConditions $scenario.InterruptConditions $scenario.ReturnConditions
foreach ($item in @(@($bar,$phase), @($scene,$dialogue))) {
    $path = Join-Path $out $item[0]
    Write-Cr2wFile $item[1] $path
    Export-Cr2wJson (Read-Cr2wFile $path) ($path + '.json')
}
Write-Output 'Cooked and read back the private bar phase and scene.'
