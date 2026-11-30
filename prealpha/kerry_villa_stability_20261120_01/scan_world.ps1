# Compare the crash object's identity with the actual installed entity and world-sector providers.
param([ValidatePattern('^world_[0-9]+$')][string]$Output='world_01',[switch]$AllCandidates,
    [ValidateSet('world_targets','grounds_targets')][string]$Targets='world_targets')
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
$ws=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$state=Get-Content -Raw -LiteralPath (Join-Path $ws 'prealpha/kerry_villa_scene_20261120_01/installed_manifest.json') | ConvertFrom-Json
$base=Get-Content -Raw -LiteralPath (Join-Path $ws 'prealpha/tower_startup_recap_20261119_01/installed_manifest.json') | ConvertFrom-Json
foreach($file in @($state.core_files)+@($state.recap_companion)){
    if((Get-FileHash -LiteralPath (Join-Path $base.game_root $file.path)).Hash -cne $file.sha256){throw "Installed drift $($file.path)"}
}
$out=Join-Path $PSScriptRoot ('work/'+$Output)
if(Test-Path -LiteralPath $out){throw 'Use a fresh output'}
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'prealpha/world_overlap_20261116_01/work/tooling/wolvenkit_10_0_0_beta_1/package')
$hs=[WolvenKit.Common.Services.HashService]::new();$hs.Load()
$entity='base\gameplay\loot\shard_cases\shard_case_container.ent'
$entityKey=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($entity)
$tid=[Convert]::ToUInt64('2bac7ef9be',16)
$item=[WolvenKit.RED4.Types.TweakDBID]::op_Implicit($tid)
if($item.GetResolvedText() -cne 'Items.generic_kerry_negative_review_1_shard'){throw 'Shard item ID mismatch'}
$keys=@{}
foreach($p in Get-Content -LiteralPath (Join-Path $PSScriptRoot ('work/'+$Targets+'.txt'))){
    $keys.Add([WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($p),$p)
}
$enc=[Text.Encoding]::Latin1
$patterns=[ordered]@{
    item_id=$enc.GetString([BitConverter]::GetBytes($tid))
    item_name='generic_kerry_negative_review_1_shard'
    entity_id=$enc.GetString([BitConverter]::GetBytes([Convert]::ToUInt64('79c3d86f973f67f7',16)))
    position=$enc.GetString([byte[]]([BitConverter]::GetBytes([single]164.38136)+[BitConverter]::GetBytes([single]1061.79211)))
}
$hits=[Collections.Generic.List[object]]::new();$archives=0;$candidates=0;$read=0
[void][IO.Directory]::CreateDirectory($out)
foreach($dir in 'archive/pc','mods','r6/cache/modded'){
    $root=Join-Path $base.game_root $dir
    if(!(Test-Path -LiteralPath $root)){continue}
    if(@(Get-ChildItem -LiteralPath $root -Recurse -Force -Attributes ReparsePoint).Count){throw 'Linked archive directory'}
    foreach($f in Get-ChildItem -LiteralPath $root -File -Filter '*.archive' -Recurse){
        $arc=$null
        if(([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($f.FullName,$hs,[ref]$arc).ToString() -cne 'NoError'){throw "Cannot index $f"}
        $archives++
        foreach($key in $keys.Keys){
            if(!$arc.Files.ContainsKey($key)){continue}
            $entry=$arc.Files[$key];$depot=$keys[$key];$candidates++
            $isCase=$key -eq $entityKey
            $refers=$false
            for($i=$entry.ResourceDependenciesStart;$i -lt $entry.ResourceDependenciesEnd;$i++){
                if($arc.Index.Dependencies[[int]$i].Hash -eq $entityKey){$refers=$true;break}
            }
            $mod=$f.Directory.Name -notin 'content','ep1'
            if(!$AllCandidates -and !$isCase -and !$refers -and !$mod){continue}
            $stream=[IO.MemoryStream]::new()
            try{$entry.Extract($stream);$bytes=$stream.ToArray()}finally{$stream.Dispose()}
            $read++;$text=$enc.GetString($bytes)
            $matches=@(foreach($k in $patterns.Keys){if($text.Contains($patterns[$k],[StringComparison]::Ordinal)){$k}})
            $importsCase=$text.Contains($entity,[StringComparison]::Ordinal)
            if(!$isCase -and !$refers -and !$importsCase -and !$matches.Count){continue}
            $path=Join-Path $out ($f.BaseName+'/'+$depot)
            [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
            [IO.File]::WriteAllBytes($path,$bytes)
            $hits.Add([ordered]@{depot=$depot;archive=$f.Name;bytes=$bytes.Length;case_dependency=$refers;case_import_text=$importsCase;matches=$matches;sha256=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))})
        }
    }
}
[ordered]@{archives=$archives;target_depots=$keys.Count;provider_candidates=$candidates;resources_read=$read;hits=$hits.ToArray()} | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $out 'inventory.json') -Encoding utf8NoBOM
"Read $archives archives, $candidates providers, $read resources, retained $($hits.Count)"
