param([ValidatePattern('^package_[0-9]+$')][string]$Output = 'package_01')
$ErrorActionPreference = 'Stop'
$ws = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$prior = Join-Path $ws 'prealpha/nomad_camp_20261123_01'
$baseline = Join-Path $prior 'installed_manifest.json'
$source = Join-Path $prior 'work/package_01/source'
$out = Join-Path $PSScriptRoot "work/$Output"
$staged = Join-Path $out 'source'
$package = Join-Path $out 'package'
$replacement = Join-Path $PSScriptRoot 'work/cook_01/arasaka.inkanim'
$depot = 'towercontinued\ui\startup_recap\arasaka.inkanim'
$archive = 'archive/pc/mod/zzzz_PTFR_Combined.archive'
function Hash($path) { (Get-FileHash -LiteralPath $path).Hash }
function Plain($path) {
    for ($p = [IO.FileInfo]::new([IO.Path]::GetFullPath($path)); $p;) {
        if ((Test-Path -LiteralPath $p.FullName) -and ((Get-Item -Force -LiteralPath $p.FullName).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Linked path $p" }
        $p = if ($p -is [IO.FileInfo]) { $p.Directory } else { $p.Parent }
    }
}
function CopyMember($from, $to) {
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to))
    [IO.File]::Copy($from,$to,$false)
}
foreach ($p in $source,$out,$replacement,$baseline) { Plain $p }
if ((Test-Path -LiteralPath $out) -or @(Get-ChildItem -LiteralPath $source -Recurse -Force -Attributes ReparsePoint).Count) { throw 'Fresh output and plain source required' }
if ((Hash $baseline) -cne '11A6E91DC5ACA01C60C854AC64EA932126EA453EE9BF2BF29019629F6F19F1C8') { throw 'Predecessor drift' }
$state = Get-Content -Raw -LiteralPath $baseline | ConvertFrom-Json
$game = $state.game_root
$managed = @($state.core_files) + @($state.recap_companion)
if ($managed.Count -ne 53) { throw 'Wrong managed inventory' }
foreach ($r in $managed) {
    $installed = Join-Path $game $r.path
    Plain $installed
    if ((Hash $installed) -cne $r.sha256) { throw "Installed drift at $($r.path)" }
    if ($r.path -cne $archive) { CopyMember $installed (Join-Path $package $r.path) }
}
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$hs = [WolvenKit.Common.Services.HashService]::new()
$hs.Load()
function OpenArchive($path) {
    $a = $null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($path,$hs,[ref]$a).ToString() -cne 'NoError') { throw "Unreadable archive $path" }
    return $a
}
function Digest($entry) {
    $s = [IO.MemoryStream]::new()
    try { $entry.Extract($s); $s.Position = 0; [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($s)) } finally { $s.Dispose() }
}
$old = OpenArchive (Join-Path $game $archive)
$expected = @{}
$changedCount = 0
foreach ($f in Get-ChildItem -LiteralPath $source -Recurse -File) {
    $name = [IO.Path]::GetRelativePath($source,$f.FullName)
    $key = [WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($name)
    $oldHash = Hash $f.FullName
    if (!$old.Files.ContainsKey($key) -or (Digest $old.Files[$key]) -cne $oldHash) { throw "Source mismatch $name" }
    $from = $f.FullName
    if ($name -ceq $depot) {
        if ($oldHash -cne 'A4D83E6F49E8EE7991276EF0826216DB35C1E7FBF202C4DDD1BB27C527DA6B9F' -or (Hash $replacement) -ceq $oldHash) { throw 'Unexpected replacement' }
        $from = $replacement
        $changedCount++
    }
    $expected.Add($key,(Hash $from))
    CopyMember $from (Join-Path $staged $name)
}
if ($changedCount -ne 1 -or $expected.Count -ne 1780 -or $old.Files.Count -ne $expected.Count) { throw 'Incomplete source inventory' }
$packed = Join-Path $package $archive
[void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($packed))
$stream = [IO.File]::Open($packed,'CreateNew','Write')
try {
    $writer = [WolvenKit.RED4.Archive.IO.ArchiveWriter]::new($hs,[WolvenKit.SerilogWrapper]::new())
    if (!$writer.WriteArchive([IO.DirectoryInfo]::new($staged),$stream)) { throw 'Pack failed' }
} finally { $stream.Dispose() }
$back = OpenArchive $packed
if ($back.Files.Count -ne $expected.Count) { throw 'Packed inventory mismatch' }
foreach ($k in $expected.Keys) {
    if (!$back.Files.ContainsKey($k) -or (Digest $back.Files[$k]) -cne $expected[$k]) { throw "Packed readback failed at $k" }
}
$raw = Join-Path $out 'packed.inkanim'
$stream = [IO.File]::Open($raw,'CreateNew','Write')
try { $back.Files[[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($depot)].Extract($stream) } finally { $stream.Dispose() }
Export-Cr2wJson (Read-Cr2wFile $raw) ($raw + '.json')
[ordered]@{ depot = $depot; before = (Hash (Join-Path $source $depot)); after = (Hash $raw); archive = (Hash $packed); members = $back.Files.Count; other_members_preserved = $expected.Count - $changedCount } |
    ConvertTo-Json | Set-Content -LiteralPath (Join-Path $out 'readback.json') -Encoding utf8NoBOM
"Verified all $($back.Files.Count) archive members"
