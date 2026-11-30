$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$ws=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$kit=Join-Path $ws 'prealpha/world_overlap_20261116_01/work/tooling/wolvenkit_10_0_0_beta_1/package'
if((Get-FileHash -LiteralPath (Join-Path $kit 'WolvenKit.RED4.dll')).Hash -cne '5C5AE3FAE40020ACB08A04B098C09AFE70C674FB02A1B5A14087A2341C5E24B4'){throw 'Independent reader changed'}
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $kit
$work=Join-Path $PSScriptRoot 'work'
$out=Join-Path $work 'decoded_01'
if(Test-Path -LiteralPath $out){throw 'Fresh decoded output required'}
[void][IO.Directory]::CreateDirectory($out)
foreach($name in 'inputs_01/owner.questphase','inputs_01/donor.questphase','package_01/packed.questphase'){
    $path=Join-Path $work $name
    $stream=[IO.File]::OpenRead($path)
    $reader=[WolvenKit.RED4.Archive.IO.CR2WReader]::new($stream)
    try{
        $reader.add_ParsingError([WolvenKit.RED4.Types.ParsingErrorEventHandler]{param($e) return ($e -is [WolvenKit.RED4.Types.InvalidDefaultValueEventArgs])})
        $resource=$null
        if($reader.ReadFile([ref]$resource,$true).ToString() -cne 'NoError'){throw "Failed to decode $name"}
        Export-Cr2wJson $resource (Join-Path $out ([IO.Path]::GetFileName($name)+'.json'))
    }finally{$reader.Dispose();$stream.Dispose()}
}
