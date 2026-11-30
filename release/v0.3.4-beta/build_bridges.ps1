# Repackage the two PTFR entry graphs. Their author-provided controllers stay in the optional mods.
param([ValidatePattern('^bridges_[0-9]+$')][string]$OutputName='bridges_01')
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$work = Join-Path $PSScriptRoot ('work/'+$OutputName)
if (Test-Path -LiteralPath $work) {throw 'Bridge output already exists'}
$review = Join-Path $work 'review'
$payload = Join-Path $work 'payload/archive/pc/mod'
foreach ($dir in $review,$payload) {[void][IO.Directory]::CreateDirectory($dir)}
$service = [WolvenKit.Common.Services.HashService]::new()
$service.Load()
function OpenArchive([string]$file) {
    $a=$null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($file,$service,[ref]$a).ToString() -cne 'NoError') {throw "Could not read $file"}
    return $a
}
function Extract($archive,[string]$depot,[string]$target) {
    $key=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($depot)
    $stream=[IO.File]::Open($target,'CreateNew','Write')
    try {$archive.Files[$key].Extract($stream)} finally {$stream.Dispose()}
}
function AddCoreMarker($condition,[string]$authorMarker) {
    if ($condition -isnot [WolvenKit.RED4.Types.questLogicalCondition]) {return 0}
    $added=0
    $marker=$null
    foreach ($handle in $condition.Conditions) {
        $c=$handle.Chunk
        if ($c -is [WolvenKit.RED4.Types.questTriggerCondition] -and $c.TriggerAreaRef.ToString() -ceq $authorMarker) {
            $marker=$c
        } else {
            $added+=AddCoreMarker $c $authorMarker
        }
    }
    if ($null -ne $marker) {
        if ($condition.Operation.ToString() -cne 'AND' -or $marker.Type.ToString() -cne 'IsInside') {throw 'Different activation condition'}
        $coreMarker=$marker.DeepCopy()
        $coreMarker.TriggerAreaRef=[WolvenKit.RED4.Types.NodeRef]'$/03_night_city/ne3/#DeceptiousQuestCore/#DeceptiousQuestCore_tr'
        Add-RedHandle $condition.Conditions $coreMarker
        $added++
    }
    return $added
}
$components=@(
    @{name='ComputerAnywhere';part='computer_anywhere';receipt='prealpha/computer_anywhere_activation_20261125_01/installed.json';hash='413ED073E6DA397F8ED6B27BB93F000EB43795D4F97428A1F0C4399F5B2122AC';marker='$/03_night_city/#AnywhereComp_tr'},
    @{name='IdleAnywhere';part='idle_anywhere';receipt='prealpha/idle_anywhere_20261125_01/h10_installed.json';hash='D3A3065B4C92830532CC65127640D9B1CD6454112215202C92E369697AE2B7E6';marker='$/03_night_city/ne3/#AnywhereIdle/#AnywhereIdle_tr'}
)
foreach ($component in $components) {
    $receipt=Join-Path $repo $component.receipt
    if ((Get-FileHash -LiteralPath $receipt).Hash -cne $component.hash) {throw 'Different bridge receipt'}
    $m=Get-Content -Raw -LiteralPath $receipt | ConvertFrom-Json
    $filename='PTFR_'+$component.name+'_Compat.archive'
    $old=Join-Path $m.game_root ('archive/pc/mod/'+$filename)
    foreach ($row in $m.files) {
        if ((Get-FileHash -LiteralPath (Join-Path $m.game_root $row.path)).Hash -cne $row.sha256) {throw "Predecessor changed: $($row.path)"}
    }
    $depot='towercontinued\compat\'+$component.part+'\h10_entry.questphase'
    $raw=Join-Path $review ($component.name+'.previous.questphase')
    Extract (OpenArchive $old) $depot $raw
    $doc=Read-Cr2wFile $raw
    Export-Cr2wJson $doc ($raw+'.json')
    $graph=$doc.RootChunk.Graph.Chunk
    foreach ($id in 3,6,11,14) {
        if ((AddCoreMarker (Get-QuestNode $graph $id).Condition.Chunk $component.marker) -ne 1) {throw "Expected one dependency check in node $id"}
    }
    $source=Join-Path $work ('source/'+$component.name)
    Write-Cr2wFile $doc (Join-Path $source $depot)
    $target=Join-Path $payload $filename
    $stream=[IO.File]::Open($target,'CreateNew','Write')
    try {
        $writer=[WolvenKit.RED4.Archive.IO.ArchiveWriter]::new($service,[WolvenKit.SerilogWrapper]::new())
        if (!$writer.WriteArchive([IO.DirectoryInfo]::new($source),$stream)) {throw 'Could not pack phase'}
    } finally {$stream.Dispose()}
    $xl=if ($component.name -ceq 'ComputerAnywhere') {Join-Path $PSScriptRoot 'ComputerAnywhere.archive.xl'} else {$old+'.xl'}
    [IO.File]::Copy($xl,$target+'.xl',$false)
    $packed=OpenArchive $target
    if ($packed.Files.Count -ne 1) {throw 'The package must contain only the PTFR H10 entry'}
    $back=Join-Path $review ($component.name+'.questphase')
    Extract $packed $depot $back
    if ((Get-FileHash -LiteralPath $back).Hash -cne (Get-FileHash -LiteralPath (Join-Path $source $depot)).Hash) {throw 'Packed graph differs'}
    Export-Cr2wJson (Read-Cr2wFile $back) ($back+'.json')
}
$script=Join-Path $work 'payload/r6/scripts/PTFR_Anywhere/Anywhere.reds'
[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($script))
[IO.File]::Copy((Join-Path $PSScriptRoot 'Anywhere.reds'),$script,$false)
[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'work/selected.txt'),$OutputName)
Write-Output 'Read back both PTFR-owned entries. The public archives contain no copied tablet controller.'
