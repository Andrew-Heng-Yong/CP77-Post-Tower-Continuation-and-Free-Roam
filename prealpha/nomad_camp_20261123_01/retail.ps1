$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$ws=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$out=Join-Path $PSScriptRoot 'work/retail'
if(Test-Path -LiteralPath $out){throw 'Occupied scene capture'}
$pins=(Get-Content -Raw -LiteralPath (Join-Path $ws 'diagnostics/nomad_camp_20261123_01/source_01/providers.json')|ConvertFrom-Json).providers
$hashes=[WolvenKit.Common.Services.HashService]::new();$hashes.Load()
[void][IO.Directory]::CreateDirectory($out)
foreach($p in $pins|Where-Object {$_.label -cin 'gun','ripper'}){
    $archive=$null
    if(([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($p.archive,$hashes,[ref]$archive).ToString() -cne 'NoError'){throw 'Unreadable shop scene provider'}
    $path=Join-Path $out ($p.label+'.scene')
    $s=[IO.File]::Open($path,'CreateNew','Write')
    try{$archive.Files[[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($p.depot)].Extract($s)}finally{$s.Dispose()}
    if((Get-FileHash -LiteralPath $path).Hash -cne $p.sha256){throw 'Shop scene drift'}
    Export-Cr2wJson (Read-Cr2wFile $path) ($path+'.json')
}
