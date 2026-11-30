$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$workspace = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
. (Join-Path $workspace 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $workspace 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$path = Join-Path $PSScriptRoot 'work/capture/report/attch/sav.dat'
$readerType = [WolvenKit.RED4.Save.IO.CyberpunkSaveReader]
if ((Get-FileHash -LiteralPath $readerType.Assembly.Location).Hash -cne 'EF17F40D73F207F0F71F1F41A70A4549A19792D438F680A9BFBB4800D2EE2987') { throw 'Different save reader' }
$bytes = [IO.File]::ReadAllBytes($path)
$saveHash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
if ($saveHash -cne '45E53F9DCEF6C3D098D6329527AAB46ED16E9491FCA91A1697F5A5931DE210BE') { throw 'Different save' }
function One($nodes,[string]$name) {
    $found = @($nodes | Where-Object Name -ceq $name)
    if ($found.Count -ne 1) { throw "Expected one $name" }
    $found[0]
}
$stream = [IO.MemoryStream]::new($bytes,$false)
$reader = $readerType::new($stream)
try {
    $save = $null
    if ($reader.ReadFile([ref]$save).ToString() -cne 'NoError' -or $save.FileHeader.SaveVersion -ne 277) { throw 'Save read failed' }
    $quest = One $save.Nodes 'questSystem'
    $facts = One $quest.Children 'FactsDB'
    $custom = One $quest.Children 'customArray'
    $start = [long]$facts.Offset + $facts.Size
    if ($custom.Offset - $start -ne 17) { throw 'Unexpected root array' }
    $binary = [IO.BinaryReader]::new([IO.MemoryStream]::new($bytes,$false))
    $settings = $null
    $raw = [WolvenKit.RED4.Save.Compression]::Decompress($binary,[ref]$settings)
    try {
        $raw.Position = $start
        $gap = [byte[]]::new(17)
        $raw.ReadExactly($gap)
        if ($gap[0] -ne 2) { throw 'Expected two packaged quest roots' }
        $names = @('base\quest\cyberpunk2077.quest','ep1\quest\ep1.quest')
        $roots = @(for ($i=0; $i -lt 2; $i++) {
            $key = [BitConverter]::ToUInt64($gap,1+8*$i)
            $known = @($names | Where-Object { [WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($_) -eq $key })
            [ordered]@{ordinal=$i; key=$key.ToString(); matched=$known}
        })
    } finally { $raw.Dispose(); $binary.Dispose() }
    $routes = @{}
    $index = $custom.Value.Unknown
    for ($i=0; $i -lt $index.Count;) {
        $len = $index[$i++]
        if ($len -lt 1 -or $i+$len -gt $index.Count) { throw 'Invalid route length' }
        $route = [uint16[]]$index[$i..($i+$len-1)]
        $i += $len
        $label = $route -join '/'
        if ($label -notmatch '^(0/2/82/3(/17(/154(/2(/13(/94(/11(/2)?)?)?)?)?)?|/22(/4(/15(/68)?)?)?)|1/(64078|37504)(/\d+)?)$' -and $label -notmatch '/13/94/11/2($|/)') { continue }
        $h = if ($route[0] -eq 0) { [uint64]0x811C9DC5L } elseif ($route[0] -eq 1) { [uint64]0x01800013L } else { throw 'Unknown root seed' }
        foreach ($word in $route) {
            $h = (($h -bxor ($word -band 255))*16777619) -band 4294967295
            $h = (($h -bxor ($word -shr 8))*16777619) -band 4294967295
        }
        if ($routes.ContainsKey([uint32]$h) -and $routes[[uint32]$h] -cne $label) { throw 'Phase hash collision' }
        $routes[[uint32]$h] = $label
    }
    $handlers = @(foreach ($r in (One $quest.Children 'eventManager').Value.Unknown) {
        $key = [uint32]$r.Unknown2
        if ($r.Unknown1 -and $routes.ContainsKey($key)) {
            [ordered]@{route=$routes[$key]; node=([uint32]$r.Unknown3 + (([uint32]$r.Unknown4) -shl 16)); token=('0x{0:X16}' -f $r.Unknown1)}
        }
    })
    [ordered]@{save_sha256=$saveHash; roots=$roots; paths=@($routes.Values | Sort-Object); registrations=$handlers} | ConvertTo-Json -Depth 6
} finally { $reader.Dispose(); $stream.Dispose() }
