param([ValidatePattern('^package_[0-9]+$')][string]$Output='package_03')
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$manifest = Join-Path $repo 'prealpha/kerry_front_door_20261124_01/installed_manifest.json'
function Digest($file) { (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash }
if ((Digest $manifest) -cne '5D1BC5CE517A7810310BF7FC8C7FC064F98BFC0852ECAF73B14D0B3CA6FF451E') { throw 'Baseline manifest changed' }
$baseline = Get-Content -Raw -LiteralPath $manifest | ConvertFrom-Json
$game = $baseline.game_root
$archiveRelative = 'archive/pc/mod/zzzz_PTFR_Combined.archive'
$bootDepot = 'towercontinued\sidejobs_s23\ep1\voodoo_boot.questphase'
$nativeDepot = 'ep1\quest\main_quests\q304\phases\q304_slider_stash.questphase'
$remoteDepot = 'towercontinued\sidejobs_s23\ep1\voodoo_stash_remote.questphase'
$target = Join-Path (Join-Path $PSScriptRoot 'work') $Output
$staged = Join-Path $target 'source'
$payload = Join-Path $target 'package'
$review = Join-Path $target 'review'
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
. (Join-Path $PSScriptRoot 'quest.ps1')

function Plain($p) {
    for ($item = [IO.DirectoryInfo]::new([IO.Path]::GetFullPath($p)); $item; $item = $item.Parent) {
        if ((Test-Path -LiteralPath $item.FullName) -and ((Get-Item -LiteralPath $item.FullName -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Linked path $p" }
    }
}
function CopyFile($from,$to) {
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to))
    [IO.File]::Copy($from,$to,$false)
}
function Key($name) { [WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($name) }
$hashService = [WolvenKit.Common.Services.HashService]::new()
$hashService.Load()
function Archive($path) {
    $arc=$null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($path,$hashService,[ref]$arc).ToString() -cne 'NoError') { throw "Unreadable archive $path" }
    return $arc
}
function MemberDigest($member) {
    $ms=[IO.MemoryStream]::new()
    try { $member.Extract($ms); $ms.Position=0; [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($ms)) }
    finally { $ms.Dispose() }
}
function Extract($member,$path) {
    $stream=[IO.File]::Open($path,'CreateNew','Write')
    try { $member.Extract($stream) } finally { $stream.Dispose() }
}
Plain $target
Plain $baseline.archive_source
if ((Test-Path -LiteralPath $target) -or @(Get-ChildItem -LiteralPath $baseline.archive_source -Recurse -Force -Attributes ReparsePoint).Count) { throw 'Fresh plain source and output required' }
[void][IO.Directory]::CreateDirectory($review)
$managed=@($baseline.core_files)+@($baseline.recap_companion)
if ($managed.Count -ne 53) { throw 'Unexpected managed file count' }
foreach ($row in $managed) {
    $file=Join-Path $game $row.path
    Plain $file
    if ((Digest $file) -cne $row.sha256) { throw "Installed drift at $($row.path)" }
    if ($row.path -cne $archiveRelative) { CopyFile $file (Join-Path $payload $row.path) }
}
$before=Archive (Join-Path $game $archiveRelative)
$roots=@('archive/pc','mods','r6/cache/modded') | ForEach-Object { Join-Path $game $_ } | Where-Object { Test-Path -LiteralPath $_ -PathType Container }
foreach ($root in $roots) {
    Plain $root
    if (@(Get-ChildItem -LiteralPath $root -Recurse -Force -Attributes ReparsePoint).Count) { throw "Linked archive paths in $root" }
}
$archives=@(Get-ChildItem -LiteralPath $roots -Recurse -Filter '*.archive' -File | Sort-Object FullName -Unique)
$providers=[ordered]@{}
foreach ($file in $archives) {
    $a=Archive $file.FullName
    foreach ($depot in $bootDepot,$nativeDepot,$remoteDepot) {
        $k=Key $depot
        if (!$a.Files.ContainsKey($k)) { continue }
        if ($depot -ceq $remoteDepot -or $providers.Contains($depot)) { throw "Competing depot $depot in $file" }
        $providers[$depot]=[ordered]@{archive=[IO.Path]::GetRelativePath($game,$file.FullName).Replace('\','/');sha256=(MemberDigest $a.Files[$k])}
        $raw=Join-Path $review ([IO.Path]::GetFileName($depot))
        Extract $a.Files[$k] $raw
        Export-Cr2wJson (Read-Cr2wFile $raw) ($raw+'.json')
    }
}
if ($providers.Count -ne 2 -or $providers[$bootDepot].archive -cne $archiveRelative -or
    $providers[$bootDepot].sha256 -cne '130C276B05BCBAB1B977A97986ED3D17C5BB9B157B2E4BCE0452BC0762C116BD' -or
    $providers[$nativeDepot].archive -cne 'archive/pc/ep1/ep1_2_gamedata.archive' -or
    $providers[$nativeDepot].sha256 -cne 'F00FBE5F669CE247043F047A0CAE99CD5520763C2D188490B5BA738C6BA7A28A') { throw 'Unexpected quest providers' }
$boot=Read-Cr2wFile (Join-Path $review ([IO.Path]::GetFileName($bootDepot)))
$native=Read-Cr2wFile (Join-Path $review ([IO.Path]::GetFileName($nativeDepot)))
ChangeQuest $boot $native $remoteDepot
$expected=[Collections.Generic.Dictionary[uint64,string]]::new()
foreach ($file in Get-ChildItem -LiteralPath $baseline.archive_source -Recurse -File) {
    $name=[IO.Path]::GetRelativePath($baseline.archive_source,$file.FullName)
    $k=Key $name
    $digest=Digest $file.FullName
    if (!$before.Files.ContainsKey($k) -or (MemberDigest $before.Files[$k]) -cne $digest) { throw "Source diverged at $name" }
    $dest=Join-Path $staged $name
    if ($name -ceq $bootDepot) {
        Write-Cr2wFile $boot $dest
        $digest=Digest $dest
        if ($digest -ceq $providers[$bootDepot].sha256) { throw 'Boot edit lost' }
    } else { CopyFile $file.FullName $dest }
    $expected.Add($k,$digest)
}
if ($before.Files.Count -ne 1780 -or $expected.Count -ne $before.Files.Count) { throw 'Incomplete predecessor' }
$remotePath=Join-Path $staged $remoteDepot
Write-Cr2wFile $native $remotePath
$expected.Add((Key $remoteDepot),(Digest $remotePath))
$packed=Join-Path $payload $archiveRelative
[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($packed))
$stream=[IO.File]::Open($packed,'CreateNew','Write')
try {
    $writer=[WolvenKit.RED4.Archive.IO.ArchiveWriter]::new($hashService,[WolvenKit.SerilogWrapper]::new())
    if (!$writer.WriteArchive([IO.DirectoryInfo]::new($staged),$stream)) { throw 'Pack failed' }
} finally { $stream.Dispose() }
$back=Archive $packed
if ($back.Files.Count -ne $expected.Count) { throw 'Packed inventory changed' }
foreach ($k in $expected.Keys) {
    if (!$back.Files.ContainsKey($k) -or (MemberDigest $back.Files[$k]) -cne $expected[$k]) { throw "Packed readback failed at $k" }
}
foreach ($depot in $bootDepot,$remoteDepot) {
    $raw=Join-Path $review ('packed_'+[IO.Path]::GetFileName($depot))
    Extract $back.Files[(Key $depot)] $raw
    Export-Cr2wJson (Read-Cr2wFile $raw) ($raw+'.json')
}
$proof=[ordered]@{archives=$archives.Count;providers=$providers;predecessor=(Digest (Join-Path $game $archiveRelative));archive=(Digest $packed);
    members=$expected.Count;unchanged_members=1779;wrapper=$expected[(Key $bootDepot)];remote_body=$expected[(Key $remoteDepot)]}
$proof | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $target 'readback.json') -Encoding utf8NoBOM
"Verified $($expected.Count) packed members and captured both quest resources for independent checks."
