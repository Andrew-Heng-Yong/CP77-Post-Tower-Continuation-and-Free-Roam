param([ValidatePattern('^package_\d+$')][string]$Output='package_01')
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$ws=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$prior=Join-Path $ws 'prealpha/kerry_villa_approach_20261120_01'
$source=Join-Path $prior 'work/package_01/source'
$baseline=Join-Path $prior 'installed_manifest.json'
$root=Join-Path $PSScriptRoot ('work/'+$Output)
$staged=Join-Path $root 'source'
$pkg=Join-Path $root 'package'
$archive='archive/pc/mod/zzzz_PTFR_Combined.archive';$xl=$archive+'.xl'
$depot='towercontinued\nomad_camp\relocated_services.questphase'
$owner=Join-Path $PSScriptRoot 'work/cook_01/relocated_services.questphase'
$game=(Get-Content -Raw -LiteralPath (Join-Path $ws 'prealpha/tower_startup_recap_20261119_01/installed_manifest.json')|ConvertFrom-Json).game_root
function Hash($path){(Get-FileHash -LiteralPath $path).Hash}
function Plain($path){
    for($p=[IO.FileInfo]::new([IO.Path]::GetFullPath($path));$p;){
        if((Test-Path -LiteralPath $p.FullName) -and ((Get-Item -Force -LiteralPath $p.FullName).Attributes -band [IO.FileAttributes]::ReparsePoint)){throw "Linked path $p"}
        $p=if($p -is [IO.FileInfo]){$p.Directory}else{$p.Parent}
    }
}
function CopyMember($from,$to){
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to))
    [IO.File]::Copy($from,$to,$false)
}
foreach($p in $source,$root,$owner,$baseline,$game){Plain $p}
if((Test-Path -LiteralPath $root) -or @(Get-ChildItem -LiteralPath $source -Recurse -Force -Attributes ReparsePoint).Count){throw 'Fresh output and plain inputs required'}
if((Hash $baseline) -cne '68047E16978357E716891B44F472A5A86B134E29160AC86B1A36F68CBD654C36'){throw 'Predecessor drift'}
$state=Get-Content -Raw -LiteralPath $baseline|ConvertFrom-Json
foreach($r in @($state.core_files)+@($state.recap_companion)){
    $path=Join-Path $game $r.path; Plain $path
    if((Hash $path) -cne $r.sha256){throw "Installed drift at $($r.path)"}
    if($r.path -cnotin @($archive,$xl)){CopyMember $path (Join-Path $pkg $r.path)}
}
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$hs=[WolvenKit.Common.Services.HashService]::new();$hs.Load()
function OpenArchive($path){
    $a=$null
    if(([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($path,$hs,[ref]$a).ToString() -cne 'NoError'){throw "Unreadable archive $path"}
    return $a
}
function Digest($file){
    $s=[IO.MemoryStream]::new()
    try{$file.Extract($s);$s.Position=0;[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($s))}finally{$s.Dispose()}
}
$old=OpenArchive (Join-Path $game $archive)
$expected=@{}
foreach($f in Get-ChildItem -LiteralPath $source -Recurse -File){
    $name=[IO.Path]::GetRelativePath($source,$f.FullName)
    $k=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($name)
    $h=Hash $f.FullName
    if(!$old.Files.ContainsKey($k) -or (Digest $old.Files[$k]) -cne $h){throw "Source mismatch $name"}
    $expected.Add($k,$h);CopyMember $f.FullName (Join-Path $staged $name)
}
if($expected.Count -ne 1779 -or $expected.Count -ne $old.Files.Count){throw 'Incomplete original inventory'}
$key=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($depot)
$expected.Add($key,(Hash $owner))
CopyMember $owner (Join-Path $staged $depot)
$packed=Join-Path $pkg $archive
[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($packed))
$stream=[IO.File]::Open($packed,'CreateNew','Write')
try{
    if(!([WolvenKit.RED4.Archive.IO.ArchiveWriter]::new($hs,[WolvenKit.SerilogWrapper]::new())).WriteArchive([IO.DirectoryInfo]::new($staged),$stream)){throw 'Pack failed'}
}finally{$stream.Dispose()}
$back=OpenArchive $packed
if($back.Files.Count -ne $expected.Count){throw 'Packed inventory mismatch'}
foreach($k in $expected.Keys){if(!$back.Files.ContainsKey($k) -or (Digest $back.Files[$k]) -cne $expected[$k]){throw "Packed member differs $k"}}
$raw=Join-Path $root 'packed.questphase'
$stream=[IO.File]::Open($raw,'CreateNew','Write')
try{$back.Files[$key].Extract($stream)}finally{$stream.Dispose()}
Export-Cr2wJson (Read-Cr2wFile $raw) ($raw+'.json')
$text=[Text.Encoding]::Latin1.GetString([IO.File]::ReadAllBytes((Join-Path $game $xl)))
$at=$text.IndexOf('streaming:',[StringComparison]::Ordinal)
if($at -lt 2 -or $text.LastIndexOf('streaming:',[StringComparison]::Ordinal) -ne $at -or $text[$at-1] -ne "`n"){throw 'Unexpected XL section'}
$nl=if($text[$at-2] -eq "`r"){"`r`n"}else{"`n"}
$addition=("    - path: $depot",'      parent: ep1\quest\ep1.quest','      input:','        node: [1]','        socket: Out','') -join $nl
[IO.File]::WriteAllBytes((Join-Path $pkg $xl),[Text.Encoding]::Latin1.GetBytes($text.Insert($at,$addition)))
[ordered]@{depot=$depot;archive=(Hash $packed);xl=(Hash (Join-Path $pkg $xl));owner=(Hash $raw);preserved=1779;members=$expected.Count;xl_addition=$addition} |
    ConvertTo-Json | Set-Content -LiteralPath (Join-Path $root 'readback.json') -Encoding utf8NoBOM
"Verified all $($expected.Count) packed members"
