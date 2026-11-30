param([ValidatePattern('^repair_[0-9]+$')][string]$Output='repair_01')
$ErrorActionPreference = 'Stop'
$ws = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$wk = Join-Path $ws 'prealpha/world_overlap_20261116_01/work/tooling/wolvenkit_10_0_0_beta_1/package'
if ((Get-FileHash -LiteralPath (Join-Path $wk 'WolvenKit.RED4.dll')).Hash -cne '5C5AE3FAE40020ACB08A04B098C09AFE70C674FB02A1B5A14087A2341C5E24B4') { throw 'Different independent reader' }
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$hashes = [WolvenKit.Common.Services.HashService]::new()
$hashes.Load()
$folder = Join-Path $PSScriptRoot ('work/' + $Output)
$decoded = Join-Path $folder 'decoded'
if (Test-Path -LiteralPath $decoded) { throw 'Use fresh decoded outputs' }
[void][IO.Directory]::CreateDirectory($decoded)
foreach ($name in 'packed.scene','packed.questphase') {
    $path = Join-Path $folder $name
    $stream = [IO.File]::OpenRead($path)
    $reader = [WolvenKit.RED4.Archive.IO.CR2WReader]::new($stream)
    try {
        # Use the same default-value handling as the independent native and baseline captures.
        $reader.add_ParsingError([WolvenKit.RED4.Types.ParsingErrorEventHandler]{
            param($eventArgs)
            return ($eventArgs -is [WolvenKit.RED4.Types.InvalidDefaultValueEventArgs])
        })
        $resource = $null
        if ($reader.ReadFile([ref]$resource,$true).ToString() -cne 'NoError') { throw "Could not decode $path" }
        Export-Cr2wJson $resource (Join-Path $decoded ($name + '.json'))
    } finally { $reader.Dispose(); $stream.Dispose() }
}
