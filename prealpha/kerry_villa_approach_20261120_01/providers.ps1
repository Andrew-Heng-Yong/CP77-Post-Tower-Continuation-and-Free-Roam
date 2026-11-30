param([string]$OwnerHash='44FB1941A911AA211AE8D237E93EE09B70158AAD9A30CB8E36FBF962F02156E4',
      [string]$CaptureDirectory='')
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$ws=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$root=(Get-Content -Raw -LiteralPath (Join-Path $ws 'prealpha/tower_startup_recap_20261119_01/installed_manifest.json')|ConvertFrom-Json).game_root
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$hs=[WolvenKit.Common.Services.HashService]::new(); $hs.Load()
$files=[ordered]@{
    owner='towercontinued\housing_h1\native\kerry_visitor_owner.questphase'
    scene='towercontinued\housing_h1\native\kerry_services.scene'
    donor='base\quest\side_quests\sq028\phases\sq028_kerrys_sms.questphase'
    sector='base\worlds\03_night_city\_compiled\default\quest_a0d9d95e675f2f21.streamingsector'
    wardrobe='base\gameplay\devices\wardrobe\wardrobe.ent'
    stash='base\gameplay\devices\stash\invisiblescenestash.ent'
}
$pinned=@{
    owner=@('zzzz_PTFR_Combined.archive',$OwnerHash)
    scene=@('zzzz_PTFR_Combined.archive','8824520DFB6D8BFF508C2F6F0C2CEA3157BD853C6F3360E7C2459809D43C9A6A')
    donor=@('basegame_4_gamedata.archive','C66281507208AB595036DBF155D16A1BEF35BD267A8DD0D65C63A70053B97E79')
    sector=@('basegame_3_nightcity.archive','35C96AB359513513493F3EE01D33F74B34B79E834036C71145BE72CE7B219D3B')
}
$keys=@{}
foreach($name in $files.Keys){ $keys.Add([WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($files[$name]),$name) }
$rows=[Collections.Generic.List[object]]::new()
if($CaptureDirectory){ [void][IO.Directory]::CreateDirectory($CaptureDirectory) }
$count=0
foreach($dir in 'archive/pc','mods','r6/cache/modded'){
    $path=Join-Path $root $dir
    if(!(Test-Path -LiteralPath $path)){continue}
    for($p=[IO.DirectoryInfo]::new($path);$p;$p=$p.Parent){
        if($p.Attributes -band [IO.FileAttributes]::ReparsePoint){throw "Linked archive location $p"}
    }
    if(@(Get-ChildItem -LiteralPath $path -Recurse -Force -Attributes ReparsePoint).Count){throw 'Linked archive tree'}
    foreach($f in Get-ChildItem -LiteralPath $path -File -Filter '*.archive' -Recurse){
        $count++; $a=$null
        if(([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($f.FullName,$hs,[ref]$a).ToString() -cne 'NoError'){throw "Unreadable archive $f"}
        foreach($key in $keys.Keys){
            if(!$a.Files.ContainsKey($key)){continue}
            $name=$keys[$key]; $m=[IO.MemoryStream]::new()
            try{ $a.Files[$key].Extract($m); $bytes=$m.ToArray() }finally{ $m.Dispose() }
            $sha=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
            if($pinned.ContainsKey($name)){
                if($f.Name -cne $pinned[$name][0] -or $sha -cne $pinned[$name][1]){throw "Different $name provider $f"}
            }elseif($f.Name -cnotmatch '^(basegame_|ep1_)'){throw "External $name provider $f"}
            $rows.Add([pscustomobject]@{label=$name;depot=$files[$name];archive=$f.Name;sha256=$sha})
            if($CaptureDirectory -and $name -in 'owner','donor'){
                $dest=Join-Path $CaptureDirectory ($name+'.questphase')
                if(Test-Path -LiteralPath $dest){throw "Capture already exists $dest"}
                [IO.File]::WriteAllBytes($dest,$bytes)
            }
        }
    }
}
foreach($name in $files.Keys){
    $n=@($rows|Where-Object label -CEQ $name).Count
    if($n -lt 1 -or ($pinned.ContainsKey($name) -and $n -ne 1)){throw "Missing or duplicate $name"}
}
[ordered]@{archives=$count;members=@($rows|Sort-Object label,archive)} | ConvertTo-Json -Depth 5
