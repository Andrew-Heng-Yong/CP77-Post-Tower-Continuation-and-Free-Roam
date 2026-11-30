$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$prior = Join-Path $repo 'prealpha/apartment_shower_20261124_01'
$manifest = Join-Path $prior 'installed_manifest.json'
$baselineHash = '27174ADD146EEF9E67BBAD9556D525EA94429426A307C6CEA9EEE3DB0509E5EA'
if ((Get-FileHash -LiteralPath $manifest).Hash -cne $baselineHash) { throw 'The installed manifest has changed' }
$baseline = Get-Content -Raw -LiteralPath $manifest | ConvertFrom-Json
$game = $baseline.game_root
$combined = 'archive/pc/mod/zzzz_PTFR_Combined.archive'
$work = Join-Path $PSScriptRoot 'work'
$sceneDepot = 'towercontinued\housing_h1\native\kerry_services.scene'
$sceneBefore = 'B8B905E7729126D9449048E222281DA7C5029EB3B9C94E638C8CF0219815F5C0'
$wk = Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package'
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk

function Hash($file) { (Get-FileHash -Algorithm SHA256 -LiteralPath $file).Hash }
function Plain($path) {
    for ($p = [IO.FileInfo]::new([IO.Path]::GetFullPath($path)); $p;) {
        if ((Test-Path -LiteralPath $p.FullName) -and ((Get-Item -LiteralPath $p.FullName -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Linked path $p" }
        $p = if ($p -is [IO.FileInfo]) { $p.Directory } else { $p.Parent }
    }
}
function ArchiveKey($path) { [WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($path) }
$hashes = [WolvenKit.Common.Services.HashService]::new()
$hashes.Load()
function OpenArchive($path) {
    $archive = $null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($path,$hashes,[ref]$archive).ToString() -cne 'NoError') { throw "Unreadable archive $path" }
    $archive
}
function ExtractTo($member,$path) {
    $stream = [IO.File]::Open($path,'CreateNew','Write')
    try { $member.Extract($stream) } finally { $stream.Dispose() }
}
function MemberHash($member) {
    $stream = [IO.MemoryStream]::new()
    try { $member.Extract($stream); $stream.Position=0; [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($stream)) }
    finally { $stream.Dispose() }
}
