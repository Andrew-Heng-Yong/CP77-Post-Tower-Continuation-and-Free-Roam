param([Parameter(Mandatory)][string[]]$Files)
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$work=(Resolve-Path -LiteralPath (Join-Path $PSScriptRoot 'work')).Path
$ws=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$wk=Join-Path $ws 'prealpha/world_overlap_20261116_01/work/tooling/wolvenkit_10_0_0_beta_1/package'
if((Get-FileHash -LiteralPath (Join-Path $wk 'WolvenKit.RED4.dll')).Hash -cne '5C5AE3FAE40020ACB08A04B098C09AFE70C674FB02A1B5A14087A2341C5E24B4'){throw 'Different independent reader'}
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$hs=[WolvenKit.Common.Services.HashService]::new();$hs.Load()
foreach($file in $Files){
    $path=(Resolve-Path -LiteralPath $file).Path
    if(!$path.StartsWith($work+'\',[StringComparison]::OrdinalIgnoreCase) -or (Test-Path -LiteralPath ($path+'.json'))){throw 'Use new workspace readbacks'}
    $stream=[IO.File]::OpenRead($path)
    $reader=[WolvenKit.RED4.Archive.IO.CR2WReader]::new($stream)
    try{
        $reader.add_ParsingError([WolvenKit.RED4.Types.ParsingErrorEventHandler]{param($a) return ($a -is [WolvenKit.RED4.Types.InvalidDefaultValueEventArgs])})
        $asset=$null
        if($reader.ReadFile([ref]$asset,$true).ToString() -cne 'NoError'){throw "Read failed for $path"}
        Export-Cr2wJson $asset ($path+'.json')
        "$($asset.RootChunk.GetType().Name) $([IO.Path]::GetFileName($path))"
    } finally {$reader.Dispose();$stream.Dispose()}
}
