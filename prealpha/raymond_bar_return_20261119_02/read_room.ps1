Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ws = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$prior = Join-Path $ws 'prealpha/raymond_bar_reentry_20261119_01'
$baseline = Get-Content -Raw -LiteralPath (Join-Path $prior 'installed_manifest.json') | ConvertFrom-Json
$fixtures = Get-Content -Raw -LiteralPath (Join-Path $prior 'work/save_fixtures.json') | ConvertFrom-Json
$out = Join-Path $PSScriptRoot 'work/room_sources.json'
if (Test-Path -LiteralPath $out) { throw 'Fresh room evidence required' }
$readerType = [WolvenKit.RED4.Save.IO.CyberpunkSaveReader]
if ((Get-FileHash -LiteralPath $readerType.Assembly.Location).Hash -cne 'EF17F40D73F207F0F71F1F41A70A4549A19792D438F680A9BFBB4800D2EE2987') { throw 'Save reader drift' }
$key = [WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString('mq040_bar')
$rows = @(foreach ($s in $fixtures.saves) {
    $path = Join-Path $baseline.save_root ($s.slot + '/sav.dat')
    $bytes = [IO.File]::ReadAllBytes($path)
    $digest = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
    if ($digest -cne $s.sha256) { throw "Fixture rotated $($s.slot)" }
    $stream = [IO.MemoryStream]::new($bytes,$false)
    $reader = $readerType::new($stream)
    try {
        $save = $null
        if ($reader.ReadFile([ref]$save).ToString() -cne 'NoError' -or $save.FileHeader.SaveVersion -ne 277) { throw 'Unsupported save schema' }
        $nodes = @($save.Nodes | Where-Object Name -ceq 'questContentSystem')
        if ($nodes.Count -ne 1) { throw 'Missing quest content system' }
        $blob = $nodes[0].Value.HeaderBlob
        if ($blob.Length -lt 20) { throw 'Missing content lock table' }
        $count = [BitConverter]::ToUInt32($blob,8)
        if (12L + 8L * $count + 8L -ne $blob.Length) { throw "Unexpected source table shape $($s.slot)" }
        $hits = 0
        for ($i = 0; $i -lt $count; $i++) {
            if ([BitConverter]::ToUInt64($blob, 12 + 8 * $i) -eq $key) { $hits++ }
        }
        if ($hits -gt 1 -or (Get-FileHash -LiteralPath $path).Hash -cne $digest) { throw 'Duplicate source or changed save' }
        [ordered]@{slot=$s.slot; sha256=$digest; source_count=$count; mq040_bar=($hits -eq 1)}
    } finally { $reader.Dispose(); $stream.Dispose() }
})
[void][IO.Directory]::CreateDirectory((Split-Path $out -Parent))
@{saves=$rows; save_writes=0} | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $out -Encoding utf8NoBOM
Write-Output "Read the saved native room source for $($rows.Count) fixtures."
