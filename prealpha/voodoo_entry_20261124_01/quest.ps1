# The two entrances share the original receipts. Only one can leave the fresh-owner wait.
function Logical($operation, $children) {
    $result = [WolvenKit.RED4.Types.questLogicalCondition]::new()
    $result.Operation = [WolvenKit.RED4.Types.Enums+questLogicalOperation]::$operation
    foreach ($child in $children) { Add-RedHandle $result.Conditions $child }
    return $result
}

function WaitFor($id, $condition) {
    $node = [WolvenKit.RED4.Types.questPauseConditionNodeDefinition]::new()
    $node.Id = [uint16]$id
    Set-RedHandleProperty $node Condition $condition
    [void](New-QuestSocket $node CutDestination CutDestination)
    [void](New-QuestSocket $node In Input)
    [void](New-QuestSocket $node Out Output)
    return $node
}

function Link($graph, $from, $output, $to, $inSocketName) {
    $a = Get-QuestSocket (Get-QuestNode $graph $from) $output
    $b = Get-QuestSocket (Get-QuestNode $graph $to) $inSocketName
    [void](Connect-QuestSockets $a $b)
}

function Unlink($graph, $from, $output, $to, $inSocketName) {
    $a = Get-QuestSocket (Get-QuestNode $graph $from) $output
    $b = Get-QuestSocket (Get-QuestNode $graph $to) $inSocketName
    $edge = @($a.Connections | Where-Object { [object]::ReferenceEquals($_.Chunk.Destination.Chunk,$b) })
    if ($edge.Count -ne 1) { throw "Missing or ambiguous edge $from.$output to $to.$inSocketName" }
    foreach ($socket in $a,$b) {
        $handle = @($socket.Connections | Where-Object { [object]::ReferenceEquals($_.Chunk,$edge[0].Chunk) })
        if ($handle.Count -ne 1) { throw 'Incomplete edge removal' }
        $socket.Connections.RemoveAt($socket.Connections.IndexOf($handle[0]))
    }
}

function WithoutDoor($node) {
    $condition = $node.Condition.Chunk.DeepCopy()
    $c = $condition.Conditions
    $n = $c.Count
    if ($condition.Operation.ToString() -cne 'AND' -or $c[$n-2].Chunk.GetType().Name -cne 'questNodeLoadingCondition' -or
        $c[$n-1].Chunk.Operation.ToString() -cne 'NOR' -or $c[$n-1].Chunk.Conditions[0].Chunk.Type.Chunk.DeviceConditionFunction.ToString() -cne 'IsOpen') {
        throw 'Unexpected predecessor door checks'
    }
    $c.RemoveAt($n-1)
    $c.RemoveAt($n-2)
    return $condition
}

function ChangeQuest($wrapper, $native, $remoteDepot) {
    $g = $wrapper.RootChunk.Graph.Chunk
    $body = $native.RootChunk.Graph.Chunk
    $wait = Get-QuestNode $g 2
    $local = Get-QuestNode $g 3
    $late = Get-QuestNode $g 90
    $old = $local.Condition.Chunk.Conditions
    $loaded = $old[$old.Count-2].Chunk
    $closed = $old[$old.Count-1].Chunk
    $door = Logical AND @($loaded.DeepCopy(), $closed.DeepCopy())
    $info = (Get-QuestNode $body 14).Condition.Chunk
    $away = $loaded.DeepCopy()
    $away.Inverted = $true
    $remoteEntry = Logical AND @($info.DeepCopy(), $away)
    $entered = New-FactCondition 'PTFRS23_VOODOO_Entered' 0 Equal
    # Authorization before PTFR ever owned the stash leaves the physical claim ambiguous.
    # Once admitted, typing the real code must work throughout the two-tick handoff.
    $unusedKeypad = New-FactCondition '941229' 0 Equal
    $fresh = WithoutDoor $local
    Add-RedHandle $fresh.Conditions $entered.DeepCopy()
    Add-RedHandle $fresh.Conditions $unusedKeypad.DeepCopy()
    $either = $fresh.DeepCopy()
    Add-RedHandle $either.Conditions (Logical OR @($door.DeepCopy(), $remoteEntry.DeepCopy()))
    Set-RedHandleProperty $wait Condition $either
    Add-RedHandle $local.Condition.Chunk.Conditions $entered.DeepCopy()
    Add-RedHandle $local.Condition.Chunk.Conditions $unusedKeypad.DeepCopy()
    Add-RedHandle $fresh.Conditions $remoteEntry
    Add-RedHandle $g.Nodes (New-ConditionNode 93 $fresh)

    # At this old saved node the local route has already observed the loaded, closed door.
    # The original body waits for it to be loaded and open before doing anything physical.
    $afterIssue = WithoutDoor $late
    Add-RedHandle $afterIssue.Conditions $entered.DeepCopy()
    Set-RedHandleProperty $late Condition $afterIssue
    Add-RedHandle $g.Nodes (WaitFor 99 $afterIssue.DeepCopy())

    Add-RedHandle $g.Nodes (New-SetFactNode 94 'PTFRS23_VOODOO_Issued' 1)
    Add-RedHandle $g.Nodes (WaitFor 95 (Get-QuestNode $g 89).Condition.Chunk.DeepCopy())
    $remoteCheck = $afterIssue.DeepCopy()
    Add-RedHandle $remoteCheck.Conditions $info.DeepCopy()
    Add-RedHandle $g.Nodes (WaitFor 96 $remoteCheck)
    Add-RedHandle $g.Nodes (New-SetFactNode 97 'PTFRS23_VOODOO_Entered' 1)
    $remote = [WolvenKit.RED4.Types.questPhaseNodeDefinition]::new()
    $remote.Id = [uint16]98
    $remote.PhaseResource = [WolvenKit.RED4.Types.CResourceAsyncReference`1[WolvenKit.RED4.Types.questQuestPhaseResource]]::new($remoteDepot)
    [void](New-QuestSocket $remote CutDestination CutDestination)
    [void](New-QuestSocket $remote In1 Input)
    [void](New-QuestSocket $remote Out1 Output)
    Add-RedHandle $g.Nodes $remote

    Unlink $g 3 False 2 In
    Link $g 3 False 93 In
    Link $g 93 False 2 In
    Link $g 93 True 94 In
    Link $g 94 Out 95 In
    Link $g 95 Out 96 In
    Link $g 96 Out 97 In
    Link $g 97 Out 98 In1
    Link $g 98 Out1 101 In
    Unlink $g 90 False 91 In
    Link $g 90 False 99 In
    Link $g 99 Out 90 In

    # This private copy is entered only by the remote route. Keep the authored
    # information branch, root prefab, reward, cleanup and terminating output.
    Set-RedHandleProperty (Get-QuestNode $body 2) Condition $door
}
