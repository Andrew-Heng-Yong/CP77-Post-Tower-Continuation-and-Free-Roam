param([ValidatePattern('^cook_[0-9]+$')][string]$Output = 'cook_01')
$ErrorActionPreference = 'Stop'
$ws = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$source = Join-Path $PSScriptRoot 'work/inputs/arasaka.inkanim'
$out = Join-Path $PSScriptRoot "work/$Output"
$rows = @(Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'work/timing.json') | ConvertFrom-Json)
if ((Test-Path -LiteralPath $out) -or (Get-FileHash -LiteralPath $source).Hash -cne 'A4D83E6F49E8EE7991276EF0826216DB35C1E7FBF202C4DDD1BB27C527DA6B9F') { throw 'Fresh output and pinned animation required' }
function SetTimes($file, $from, $to) {
    $tracks = @($file.RootChunk.Sequences | Where-Object { $_.Chunk.Name.ToString() -ceq 'vo_track' })
    if ($tracks.Count -ne 1 -or $tracks[0].Chunk.Definitions.Count -ne 1) { throw 'VO sequence changed' }
    $handles = $tracks[0].Chunk.Definitions[0].Chunk.Events
    if ($handles.Count -ne 9 -or $rows.Count -ne $handles.Count) { throw 'Cue count changed' }
    for ($i = 0; $i -lt $handles.Count; $i++) {
        $event = $handles[$i].Chunk
        $cue = $rows[$i]
        if ($event.GetType().Name -cne 'inkanimPlayVOEvent' -or $event.VOLine.ToString() -cne $cue.voice -or
            [Math]::Round(1000.0 * [float]$event.StartTime) -ne $cue.$from) { throw "Cue mismatch at $i" }
        $event.StartTime = [single]($cue.$to / 1000.0)
    }
}
$asset = Join-Path $out 'arasaka.inkanim'
$file = Read-Cr2wFile $source
SetTimes $file 'old_start_ms' 'start_ms'
Write-Cr2wFile $file $asset
$back = Read-Cr2wFile $asset
Export-Cr2wJson $back ($asset + '.json')
SetTimes $back 'start_ms' 'old_start_ms'
$reverted = Join-Path $out 'roundtrip.inkanim'
Write-Cr2wFile $back $reverted
if ((Get-FileHash -LiteralPath $source).Hash -cne (Get-FileHash -LiteralPath $reverted).Hash) { throw 'Restoring the old timestamps did not reproduce the installed asset byte for byte' }
"Reversing the timestamp edit reproduced the exact original animation"
