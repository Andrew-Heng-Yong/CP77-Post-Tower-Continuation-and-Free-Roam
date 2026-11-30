$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$prior = Join-Path $repo 'prealpha/kerry_villa_entry_20261124_01'
$manifest = Join-Path $prior 'installed_manifest.json'
$baselineHash = '74521DCD370D7A90C33D5F4768308C6D051D0B6A51A583B3E38118718A987BA5'
if ((Get-FileHash -LiteralPath $manifest).Hash -cne $baselineHash) { throw 'The installed manifest has changed' }
$baseline = Get-Content -Raw -LiteralPath $manifest | ConvertFrom-Json
$game = $baseline.game_root
$combined = 'archive/pc/mod/zzzz_PTFR_Combined.archive'
$work = Join-Path $PSScriptRoot 'work'
$sceneDepot = 'towercontinued\housing_h1\native\kerry_services.scene'
$sceneBefore = 'AAC44AF49167474CFA3C8EDDB844270B4BDD83B839DE2ED9027D3AFA923B7B29'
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
