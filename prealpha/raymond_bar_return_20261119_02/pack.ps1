param([ValidatePattern('^cook_[0-9]+$')][string]$Cook = 'cook_01',
      [ValidatePattern('^pack_[0-9]+$')][string]$Output = 'pack_01')
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ws = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$prior = Join-Path $ws 'prealpha/raymond_bar_reentry_20261119_01'
$receipt = Join-Path $prior 'installed_manifest.json'
function Hash($p) { (Get-FileHash -LiteralPath $p).Hash }
if ((Hash $receipt) -cne '7ADB4D7045D6C97DC4C0D0101DAE429D6F87C58705E7CE1BB63F9547A29AF746') { throw 'Unexpected installation' }
$baseline = Get-Content -LiteralPath $receipt -Raw | ConvertFrom-Json
$relative = 'archive/pc/mod/zzzz_PTFR_Combined.archive'
$installed = (Get-Item -LiteralPath (Join-Path $baseline.game_root $relative)).FullName
$oldHash = 'C50FB28CAE4051BBE6B2838A60890CD011384015EAF324E7106A0AF0C4D35793'
if ((Hash $installed) -cne $oldHash) { throw 'Combined archive changed' }
$work = Join-Path $PSScriptRoot 'work'
$out = Join-Path $work $Output
if (Test-Path -LiteralPath $out) { throw 'Fresh package output required' }
$donor = Join-Path $prior 'work/pack_03/source'
$cooked = Join-Path $work "$Cook/source"
$prefix = 'towercontinued\sidejobs_s29\native\base\quest\minor_quests\mq040\'
$changed = @(($prefix+'phases\mq040_bar_corpo.questphase'), ($prefix+'scenes\mq040_01_bar.scene'))

$hashes = [WolvenKit.Common.Services.HashService]::new()
$hashes.Load()
$reader = [WolvenKit.RED4.Archive.IO.ArchiveReader]::new()
function OpenArchive([string]$Path) {
    $archive = $null
    if ($reader.ReadArchive($Path,$hashes,[ref]$archive).ToString() -cne 'NoError') { throw "Archive read failed $Path" }
    return $archive
}
function DepotKey([string]$Path) { [WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($Path) }
function MemberHash($Entry) {
    $s = [IO.MemoryStream]::new()
    try {
        $Entry.Extract($s)
        $s.Position = 0
        return [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($s))
    } finally { $s.Dispose() }
}
function PlainTree([string]$Path) {
    for ($p = Get-Item -LiteralPath $Path; $null -ne $p; $p = $p.Parent) {
        if ($p.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Linked directory $p" }
    }
    if (@(Get-ChildItem -LiteralPath $Path -Recurse -Force -Attributes ReparsePoint).Count) { throw "Linked member of $Path" }
}
$keys = @($changed | ForEach-Object { DepotKey $_ })
$providers = 0
foreach ($tree in 'archive/pc','mods') {
    $directory = Join-Path $baseline.game_root $tree
    if (!(Test-Path -LiteralPath $directory)) { continue }
    PlainTree $directory
    foreach ($file in Get-ChildItem -LiteralPath $directory -File -Filter '*.archive' -Recurse) {
        $provider = OpenArchive $file.FullName
        foreach ($key in $keys) {
            if ($provider.Files.ContainsKey($key) -ne ($file.FullName -ieq $installed)) { throw "Provider mismatch $file" }
        }
        $providers++
    }
}
PlainTree $donor
PlainTree $cooked
$old = OpenArchive $installed
$files = @(Get-ChildItem -LiteralPath $donor -File -Recurse)
if ($files.Count -ne 1772 -or $old.Files.Count -ne $files.Count) { throw 'Donor member census drift' }
$expected = @{}
$src = Join-Path $out 'source'
foreach ($file in $files) {
    $depot = [IO.Path]::GetRelativePath($donor,$file.FullName)
    $key = DepotKey $depot
    $path = $file.FullName
    $digest = Hash $path
    if ($expected.ContainsKey($key) -or !$old.Files.ContainsKey($key) -or (MemberHash $old.Files[$key]) -cne $digest) { throw "Donor mismatch $depot" }
    if ($depot -cin $changed) {
        $path = Join-Path $cooked $depot
        $replacement = Hash $path
        if ($replacement -ceq $digest) { throw "Missing change $depot" }
        $digest = $replacement
    }
    $dest = Join-Path $src $depot
    [void][IO.Directory]::CreateDirectory((Split-Path $dest -Parent))
    [IO.File]::Copy($path,$dest,$false)
    $expected[$key] = $digest
}
$packed = Join-Path $out "package/$relative"
[void][IO.Directory]::CreateDirectory((Split-Path $packed -Parent))
$stream = [IO.File]::Open($packed,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write)
try {
    $writer = [WolvenKit.RED4.Archive.IO.ArchiveWriter]::new($hashes,[WolvenKit.SerilogWrapper]::new())
    if (!$writer.WriteArchive([IO.DirectoryInfo]::new($src),$stream)) { throw 'Archive write failed' }
} finally { $stream.Dispose() }
$back = OpenArchive $packed
if ($back.Files.Count -ne $expected.Count) { throw 'Archive member count changed' }
foreach ($key in $expected.Keys) {
    if (!$back.Files.ContainsKey($key) -or (MemberHash $back.Files[$key]) -cne $expected[$key]) { throw "Readback mismatch $key" }
}
if ((Hash $installed) -cne $oldHash) { throw 'Installation changed during packing' }
@{archive_sha256=(Hash $packed); baseline_sha256=(Hash $receipt); providers=$providers; members=$back.Files.Count;
  unchanged_members=$back.Files.Count-$changed.Count; changed=$changed; cook=$Cook} |
    ConvertTo-Json | Set-Content -LiteralPath (Join-Path $out 'readback.json') -Encoding utf8NoBOM
Write-Output "Verified $($back.Files.Count) members across $providers providers."
