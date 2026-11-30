param([ValidateSet('Before','After')][string]$State)
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$ws=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$base=Get-Content -Raw -LiteralPath (Join-Path $ws 'prealpha/tower_startup_recap_20261119_01/installed_manifest.json')|ConvertFrom-Json
$pack=Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'work/pack_01/pack.json')|ConvertFrom-Json
$proof=Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'verification.json')|ConvertFrom-Json
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$hs=[WolvenKit.Common.Services.HashService]::new();$hs.Load()
$expected=@{}
foreach($r in $proof.sectors){
    $k=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($r.depot);$expected[$k]=@{}
    foreach($p in $pack.native_providers|Where-Object depot -CEQ $r.depot){$expected[$k].Add($p.archive,$p.sha256)}
    if($State -ceq 'After'){$expected[$k].Add('zzzz_PTFR_Combined.archive',$r.packed)}
}
$archives=0;$hits=0
foreach($name in 'archive/pc','mods','r6/cache/modded'){
    $dir=Join-Path $base.game_root $name
    if(!(Test-Path -LiteralPath $dir)){continue}
    for($parent=[IO.DirectoryInfo]::new($dir);$null -ne $parent;$parent=$parent.Parent){
        if($parent.Attributes -band [IO.FileAttributes]::ReparsePoint){throw "Linked parent $parent"}
    }
    if(@(Get-ChildItem -LiteralPath $dir -Recurse -Force -Attributes ReparsePoint).Count){throw 'Linked archive directory'}
    foreach($f in Get-ChildItem -LiteralPath $dir -File -Filter '*.archive' -Recurse){
        $archives++;$a=$null
        if(([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($f.FullName,$hs,[ref]$a).ToString() -cne 'NoError'){throw "Unreadable archive $f"}
        foreach($k in $expected.Keys){
            if(!$a.Files.ContainsKey($k)){continue}
            $m=[IO.MemoryStream]::new()
            try{$a.Files[$k].Extract($m);$m.Position=0;$got=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($m))}
            finally{$m.Dispose()}
            if(!$expected[$k].ContainsKey($f.Name) -or $expected[$k][$f.Name] -cne $got){throw "Unexpected sector provider $f"}
            $expected[$k].Remove($f.Name);$hits++
        }
    }
}
foreach($h in $expected.Values){if($h.Count){throw 'Missing sector provider'}}
[ordered]@{state=$State;archives=$archives;matched_sector_members=$hits} | ConvertTo-Json -Compress
