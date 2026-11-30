param([switch]$CheckOnly, [string]$ExpectedOwner='', [switch]$Staged)
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$ws=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$diag=Join-Path $ws 'diagnostics/nomad_camp_20261123_01'
$game=(Get-Content -Raw -LiteralPath (Join-Path $ws 'prealpha/tower_startup_recap_20261119_01/installed_manifest.json')|ConvertFrom-Json).game_root
$wk=Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package'
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$hs=[WolvenKit.Common.Services.HashService]::new(); $hs.Load()
$out=Join-Path $PSScriptRoot 'work/inputs'
if($Staged -and (!$CheckOnly -or !$ExpectedOwner)){throw 'Staged provider readback requires the expected private resource'}
if(!$CheckOnly){
    if(Test-Path -LiteralPath $out){throw 'Occupied capture'}
    [void][IO.Directory]::CreateDirectory($out)
}
$inputs=@{}
function AddInput([string]$label,[string]$depot) {
    $key=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($depot)
    if(!$inputs.ContainsKey($key)){ $inputs[$key]=@($label,$depot) }
}
$pins=(Get-Content -Raw -LiteralPath (Join-Path $diag 'source_01/providers.json')|ConvertFrom-Json).providers
foreach($r in $pins){AddInput $r.label $r.depot}
AddInput 'owner' 'towercontinued\nomad_camp\relocated_services.questphase'
AddInput 'ep1' 'ep1\quest\ep1.quest'
foreach($n in 0,1,2){AddInput "always$n" "base\worlds\03_night_city\_compiled\default\always_loaded_${n}.streamingsector"}
foreach($p in (Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'work/sectors.json')|ConvertFrom-Json)){
    AddInput ([IO.Path]::GetFileNameWithoutExtension($p)) $p
}
$terms='q114_ws_nomads_default','q114_ws_nomads_child_default','q114_tr_weapon_restriction_area','bls_ina_se1_gunsmith_01b_mp','bls_ina_se1_ripperdoc_01b_mp','bls_sm_ina_se1_gunsmith_01_02','bls_sm_ina_se1_ripperdoc_01b','bls_ina_se1_ws_gunsmith_01_2nd_camp','bls_ina_se1_ws_ripperdoc_01_2nd_camp'
$rows=[Collections.Generic.List[object]]::new()
$count=0
foreach($sub in 'archive/pc','mods','r6/cache/modded'){
    $dir=Join-Path $game $sub
    if(!(Test-Path -LiteralPath $dir)){continue}
    for($p=[IO.DirectoryInfo]::new($dir);$p;$p=$p.Parent){if($p.Attributes -band [IO.FileAttributes]::ReparsePoint){throw "Linked archive path $p"}}
    if(@(Get-ChildItem -LiteralPath $dir -Recurse -Force -Attributes ReparsePoint).Count){throw 'Linked archive tree'}
    foreach($f in Get-ChildItem -LiteralPath $dir -Recurse -File -Filter '*.archive'){
        $count++; $a=$null
        $inputPath=$f.FullName
        $relative='archive/pc/mod/zzzz_PTFR_Combined.archive'
        if($Staged -and $inputPath -ieq (Join-Path $game $relative)){$inputPath=Join-Path $PSScriptRoot ('work/package_01/package/'+$relative)}
        if(([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($inputPath,$hs,[ref]$a).ToString() -cne 'NoError'){throw "Unreadable $inputPath"}
        foreach($key in $inputs.Keys){
            if(!$a.Files.ContainsKey($key)){continue}
            $label,$depot=$inputs[$key]
            $m=[IO.MemoryStream]::new()
            try{$a.Files[$key].Extract($m);$bytes=$m.ToArray()}finally{$m.Dispose()}
            $sha=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
            $hit=@()
            if($depot.EndsWith('.streamingsector')){
                $raw=[Text.Encoding]::Latin1.GetString($bytes)
                $hit=@($terms|Where-Object {$raw.Contains($_,[StringComparison]::Ordinal)})
            }
            $rows.Add([ordered]@{label=$label;depot=$depot;archive=$f.Name;sha256=$sha;matches=$hit})
            if(!$CheckOnly -and ($label -in 'regional','inland','main','ep1' -or ($hit.Count -and $label -notlike 'always*'))){
                $p=Join-Path $out ($f.Name+'.'+[IO.Path]::GetFileName($depot))
                [IO.File]::WriteAllBytes($p,$bytes)
                if($label -eq 'ep1'){Export-Cr2wJson (Read-Cr2wFile $p) ($p+'.json')}
            }
        }
    }
}
foreach($r in $pins){
    $hits=@($rows|Where-Object {$_.depot -ceq $r.depot})
    if($hits.Count -ne 1 -or $hits[0].archive -cne [IO.Path]::GetFileName($r.archive) -or $hits[0].sha256 -cne $r.sha256){throw "Source changed: $($r.depot)"}
}
$owner=@($rows|Where-Object {$_.label -ceq 'owner'})
if($ExpectedOwner){
    if($owner.Count -ne 1 -or $owner[0].archive -cne 'zzzz_PTFR_Combined.archive' -or $owner[0].sha256 -cne $ExpectedOwner){throw 'Unexpected private owner'}
}elseif($owner.Count){throw 'Private resource already supplied'}
$result=[ordered]@{archives=$count;members=@($rows|Sort-Object depot,archive)}
if($CheckOnly){$result|ConvertTo-Json -Depth 6 -Compress}
else{$result|ConvertTo-Json -Depth 6|Set-Content -LiteralPath (Join-Path $out 'providers.json') -Encoding utf8NoBOM; "Checked $count archives and $($rows.Count) payloads"}
