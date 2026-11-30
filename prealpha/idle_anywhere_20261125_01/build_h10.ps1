param([ValidatePattern('^h10_[0-9]+$')][string]$OutputName='h10_01')
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$prior = Join-Path $repo 'prealpha/computer_anywhere_activation_20261125_01'
$manifest = Get-Content -LiteralPath (Join-Path $prior 'installed.json') -Raw | ConvertFrom-Json
$game = $manifest.game_root
$output = Join-Path $PSScriptRoot ('work/'+$OutputName)
if (Test-Path -LiteralPath $output) {throw 'Existing build'}
$source = Join-Path $output 'source'
$review = Join-Path $output 'review'
$dest = Join-Path $output 'payload/archive/pc/mod'
foreach ($dir in $source,$review,$dest) {[void][IO.Directory]::CreateDirectory($dir)}
$previous = 'towercontinued\compat\computer_anywhere\h10_entry.questphase'
$entry = 'towercontinued\compat\idle_anywhere\h10_entry.questphase'
$idle = 'base\quest\deceptious_quests\deceptious_quest_05.questphase'
$slot = 'deceptious_quest_05'
$claim = 'PTFR_IdleAnywhere_H10Claim'
$idleArea = '$/03_night_city/ne3/#AnywhereIdle/#AnywhereIdle_tr'
$service = [WolvenKit.Common.Services.HashService]::new()
$service.Load()
function Archive([string]$path) {
    $arc = $null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($path,$service,[ref]$arc).ToString() -cne 'NoError') {throw "Unreadable $path"}
    return $arc
}
function Extract($archive,[string]$depot,[string]$path) {
    $key=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($depot)
    $s=[IO.File]::Open($path,'CreateNew','Write')
    try {$archive.Files[$key].Extract($s)} finally {$s.Dispose()}
}
function Donor([string]$name,[string]$depot,[string]$file,[string]$hash) {
    $raw=Join-Path $review $file
    Extract (Archive (Join-Path $game $name)) $depot $raw
    if ((Get-FileHash -LiteralPath $raw).Hash -cne $hash) {throw "Donor changed: $depot"}
    $d=Read-Cr2wFile $raw
    Export-Cr2wJson $d ($raw+'.json')
    return $d
}
$doc=Donor 'archive/pc/mod/PTFR_ComputerAnywhere_Compat.archive' $previous 'computer_entry.phase' 'C0FDC7B1A9603542B3792F45B9E420C31C384682E944BE44DC8EDE5249F62BC8'
$core=Donor 'archive/pc/mod/zDeceptiousQuestCore.archive' 'base\quest\minor_quests\mq000\mq000.questphase' 'core.phase' 'E3F89E2A5A8217DCBE27D808A62CE4473E0FF667D4EE91379DFC5057BAF7CC44'
$controller=Donor 'archive/pc/mod/IdleAnywhere.archive' $idle 'idle.phase' '5B4119B9A2A4F43F777BB1477803960F5BB5B868999C9435F3CAC2AF533CFBC5'
$null=Donor 'archive/pc/ep1/ep1_2_gamedata.archive' 'ep1\quest\ep1.quest' 'expansion.quest' 'A7021A4BF056C48DBDDE4C526E5C6462E7F71B5307861875000B100598048632'
$slots=$core.RootChunk.Graph.Chunk
foreach ($id in 13,103,999) {$slots=(Get-QuestNode $slots $id).PhaseGraph.Chunk}
$original=Get-QuestNode $slots 5
if ($controller.RootChunk.PhasePrefabs.Count -ne 0 -or $original.PhaseInstancePrefabs.Count -ne 0 -or $original.PhaseResource.DepotPath.ToString() -cne $idle) {throw 'Slot ownership or world support changed'}
$legacy=(Get-QuestNode $slots 101).Condition.Chunk
if ($legacy.TriggerAreaRef.ToString() -cne '#deceptious_qc_05') {throw 'Unknown original slot trigger'}
$renamed=@{PTFR_ComputerAnywhere_H10Claim=$claim;deceptious_quest_23=$slot;can_do_comp='can_do_idle'}
function ResetCondition([string]$comparison) {
    return New-FactCondition 'idle_anywhere_reset' 0 ([WolvenKit.RED4.Types.Enums+EComparisonType]$comparison)
}
function Adapt($condition) {
    if ($condition -is [WolvenKit.RED4.Types.questLogicalCondition]) {
        $slotComparison=$null
        foreach ($h in $condition.Conditions) {
            $test=$h.Chunk
            Adapt $test
            if ($test -is [WolvenKit.RED4.Types.questFactsDBCondition] -and $test.Type.Chunk.FactName.ToString() -ceq $slot) {
                $slotComparison=$test.Type.Chunk.ComparisonType.ToString()
            }
        }
        if ($slotComparison) {Add-RedHandle $condition.Conditions (ResetCondition $slotComparison)}
    } elseif ($condition -is [WolvenKit.RED4.Types.questFactsDBCondition]) {
        $fact=$condition.Type.Chunk
        if ($renamed.ContainsKey($fact.FactName.ToString())) {$fact.FactName=$renamed[$fact.FactName.ToString()]}
    } elseif ($condition -is [WolvenKit.RED4.Types.questTriggerCondition] -and $condition.TriggerAreaRef.ToString() -ceq '$/03_night_city/#AnywhereComp_tr') {
        $condition.TriggerAreaRef=[WolvenKit.RED4.Types.NodeRef]$idleArea
    }
}
$graph=$doc.RootChunk.Graph.Chunk
foreach ($id in 1,2,3,4,5,6,10,11,12,13,14) {Adapt (Get-QuestNode $graph $id).Condition.Chunk}
foreach ($id in 7,15) {Set-RedHandleProperty (Get-QuestNode $graph $id) Condition $legacy.DeepCopy()}
# The one direct comparison is the re-entry decision after our own child exits.
$reentry=Get-QuestNode $graph 12
$both=[WolvenKit.RED4.Types.questLogicalCondition]::new()
$both.Operation=[WolvenKit.RED4.Types.Enums+questLogicalOperation]::AND
Add-RedHandle $both.Conditions $reentry.Condition.Chunk.DeepCopy()
Add-RedHandle $both.Conditions (ResetCondition 'Equal')
Set-RedHandleProperty $reentry Condition $both
(Get-QuestNode $graph 8).Type.Chunk.FactName=$claim
$child=Get-QuestNode $graph 9
$child.PhaseResource=$original.PhaseResource
# Slot 05 has no root or nested world lease. Call the installed author phase directly.
Write-Cr2wFile $doc (Join-Path $source $entry)
$packed=Join-Path $dest 'PTFR_IdleAnywhere_Compat.archive'
$stream=[IO.File]::Open($packed,'CreateNew','Write')
try {
    $writer=[WolvenKit.RED4.Archive.IO.ArchiveWriter]::new($service,[WolvenKit.SerilogWrapper]::new())
    if (!$writer.WriteArchive([IO.DirectoryInfo]::new($source),$stream)) {throw 'Could not pack H10 phase'}
} finally {$stream.Dispose()}
[IO.File]::Copy((Join-Path $PSScriptRoot 'h10.archive.xl'),$packed+'.xl',$false)
$arc=Archive $packed
if ($arc.Files.Count -ne 1) {throw 'Unexpected resource inventory'}
$back=Join-Path $review 'h10_entry.questphase'
Extract $arc $entry $back
if ((Get-FileHash -LiteralPath $back).Hash -cne (Get-FileHash -LiteralPath (Join-Path $source $entry)).Hash) {throw 'Packed resource differs'}
Export-Cr2wJson (Read-Cr2wFile $back) ($back+'.json')
[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'work/selected_h10.txt'),$OutputName)
Write-Output 'Packed and read back the H10 entry for the installed idle controller.'
