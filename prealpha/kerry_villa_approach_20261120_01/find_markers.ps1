# Locate Kerry's scene marker in the installed always-loaded world sectors.
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$ws=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$previous=Join-Path $ws 'prealpha/kerry_villa_stability_20261120_01/installed_manifest.json'
$root=(Get-Content -Raw -LiteralPath (Join-Path $ws 'prealpha/tower_startup_recap_20261119_01/installed_manifest.json')|ConvertFrom-Json).game_root
$state=Get-Content -Raw -LiteralPath $previous|ConvertFrom-Json
foreach($row in @($state.core_files)+@($state.recap_companion)){
    if((Get-FileHash -LiteralPath (Join-Path $root $row.path)).Hash -cne $row.sha256){throw "Managed file drift at $($row.path)"}
}
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'prealpha/world_overlap_20261116_01/work/tooling/wolvenkit_10_0_0_beta_1/package')
$out=Join-Path $PSScriptRoot 'work/markers_02'
if(Test-Path -LiteralPath $out){throw 'Fresh marker extraction required'}
[void][IO.Directory]::CreateDirectory($out)
$hs=[WolvenKit.Common.Services.HashService]::new();$hs.Load()
$depots=@{}
foreach($n in 0,1,2){
    $p="base\worlds\03_night_city\_compiled\default\always_loaded_${n}.streamingsector"
    $depots.Add([WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($p),$p)
}
$members=[Collections.Generic.List[object]]::new()
foreach($dir in 'archive/pc','mods','r6/cache/modded'){
    $path=Join-Path $root $dir
    if(!(Test-Path -LiteralPath $path)){continue}
    foreach($f in Get-ChildItem -LiteralPath $path -Filter '*.archive' -File -Recurse){
        $a=$null
        if(([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($f.FullName,$hs,[ref]$a).ToString() -cne 'NoError'){throw "Unreadable archive $f"}
        foreach($key in $depots.Keys){
            if(!$a.Files.ContainsKey($key)){continue}
            $m=[IO.MemoryStream]::new()
            try{
                $a.Files[$key].Extract($m)
                $raw=$m.ToArray()
                $has=[Text.Encoding]::Latin1.GetString($raw).Contains('dlc6_sm_apart_kerry_villa_interactions')
                $members.Add([ordered]@{archive=$f.Name;depot=$depots[$key];sha256=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($raw));marker_text=$has})
                if($has){
                    $p=Join-Path $out ($f.BaseName+'_'+[IO.Path]::GetFileName($depots[$key]))
                    [IO.File]::WriteAllBytes($p,$raw)
                }
            }finally{$m.Dispose()}
        }
    }
}
$members.ToArray()|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $out 'providers.json') -Encoding utf8NoBOM
$members|Where-Object marker_text|Select-Object archive,depot
