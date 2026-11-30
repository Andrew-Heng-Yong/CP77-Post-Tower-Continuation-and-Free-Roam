param([string]$Cook = 'cook_03', [string]$Output = 'pack_03')
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ws = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$parent = Join-Path $ws 'prealpha/ncart_post_tower_20261118_01'
$basePath = Join-Path $ws 'prealpha/ncart_paradise_install_20261118_01/installed_manifest.json'
function Hash($p) {(Get-FileHash -LiteralPath $p).Hash}
if ((Hash $basePath) -cne '26D703A9084D8F6FD58E3BA98055E6C160085115B91E49E6B2EE12A359C5FC7A') {throw 'Installation manifest drift'}
$base = Get-Content -Raw -LiteralPath $basePath | ConvertFrom-Json
$relative = 'archive/pc/mod/zzzz_PTFR_Combined.archive'
$installed = (Get-Item -LiteralPath (Join-Path $base.game_root $relative)).FullName
$oldHash = 'E0E98ED087D8DF9E586FF94CFA439BE94885AEB7F795B12AD257F60ABD9FB0CB'
if ((Hash $installed) -cne $oldHash) {throw 'Installed archive drift'}
$work = Join-Path $PSScriptRoot 'work'
$out = Join-Path $work $Output
if ($Output -cnotmatch '^pack_\d+$' -or $Cook -cnotmatch '^cook_\d+$' -or (Test-Path $out)) {throw 'Fresh archive output required'}
$cooked = Join-Path $work "$Cook/source"
$donor = Join-Path $parent 'work/pack_01/source'
$template = Get-Content -Raw -LiteralPath (Join-Path $ws 'prealpha/misty_rooftop_seat_20261117_01/pack.ps1')
foreach ($pair in @(@('function Plain(', '$manifestPath ='), @('$hashService =', '$old = OpenArchive'))) {
    $start = $template.IndexOf($pair[0])
    $end = $template.IndexOf($pair[1], $start)
    if ($start -lt 0 -or $end -le $start) {throw 'Archive helper mismatch'}
    . ([scriptblock]::Create($template.Substring($start,$end-$start)))
}
$prefix = 'towercontinued\sidejobs_s29\native\base\quest\minor_quests\mq040\'
$changed = @(($prefix+'phases\mq040_bar_corpo.questphase'),($prefix+'scenes\mq040_01_bar.scene'))
$providers = 0
$keys = @($changed | ForEach-Object {DepotKey $_})
foreach ($dir in 'archive/pc','mods') {
    $folder = Join-Path $base.game_root $dir
    if (!(Test-Path -LiteralPath $folder)) {continue}
    Plain $folder
    if (@(Get-ChildItem -LiteralPath $folder -Recurse -Force -Attributes ReparsePoint).Count) {throw 'Linked provider tree'}
    foreach ($file in Get-ChildItem -LiteralPath $folder -Filter '*.archive' -Recurse -File) {
        $provider = OpenArchive $file.FullName
        foreach ($key in $keys) {
            if ($provider.Files.ContainsKey($key) -ne ($file.FullName -ieq $installed)) {throw "Unexpected provider $file"}
        }
        $providers++
    }
}
Plain $donor
Plain $cooked
if (@(Get-ChildItem -LiteralPath $donor,$cooked -Recurse -Force -Attributes ReparsePoint).Count) {throw 'Linked source input'}
$old = OpenArchive $installed
$files = @(Get-ChildItem -LiteralPath $donor -File -Recurse)
if ($old.Files.Count -ne 1772 -or $files.Count -ne 1772) {throw 'Source census drift'}
$members = @{}
$staging = Join-Path $out 'source'
foreach ($file in $files) {
    $depot = [IO.Path]::GetRelativePath($donor,$file.FullName)
    $key = DepotKey $depot
    $digest = Hash $file.FullName
    if ($members.ContainsKey($key) -or !$old.Files.ContainsKey($key) -or (MemberHash $old.Files[$key]) -cne $digest) {throw "Donor mismatch $depot"}
    $src = $file.FullName
    if ($depot -cin $changed) {
        $src = Join-Path $cooked $depot
        $newHash = Hash $src
        if ($newHash -ceq $digest) {throw "Expected replacement $depot"}
        $digest = $newHash
    }
    $dst = Join-Path $staging $depot
    [void][IO.Directory]::CreateDirectory((Split-Path $dst -Parent))
    [IO.File]::Copy($src,$dst,$false)
    $members[$key] = $digest
}
$packed = Join-Path $out ('package/'+$relative)
[void][IO.Directory]::CreateDirectory((Split-Path $packed -Parent))
$stream = [IO.File]::Open($packed,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write)
try {
    $writer = [WolvenKit.RED4.Archive.IO.ArchiveWriter]::new($hashService,[WolvenKit.SerilogWrapper]::new())
    if (!$writer.WriteArchive([IO.DirectoryInfo]::new($staging),$stream)) {throw 'Archive write failed'}
} finally {$stream.Dispose()}
$back = OpenArchive $packed
if ($back.Files.Count -ne $members.Count) {throw 'Packed member count mismatch'}
foreach ($key in $members.Keys) {
    if (!$back.Files.ContainsKey($key) -or (MemberHash $back.Files[$key]) -cne $members[$key]) {throw "Archive readback mismatch $key"}
}
if ((Hash $installed) -cne $oldHash) {throw 'Baseline changed during readback'}
@{archive_sha256=(Hash $packed);baseline_sha256=(Hash $basePath);providers=$providers;members=$members.Count;changed=$changed;unchanged_members=$members.Count-$changed.Count; cook=$Cook} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $out 'readback.json') -Encoding utf8NoBOM
Write-Output "Verified $($members.Count) archive members and $providers providers."
