$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$prior = Join-Path $repo 'prealpha/recap_adams_timing_20261124_01'
$manifest = Join-Path $prior 'installed_manifest.json'
$baselineHash = 'E8EFFFBB90697E13F967AA73E8E85854A1312E76176D8AE2C4972746FC60E9D4'
if ((Get-FileHash -LiteralPath $manifest).Hash -cne $baselineHash) { throw 'The installed manifest has changed' }
$baseline = Get-Content -Raw -LiteralPath $manifest | ConvertFrom-Json
$game = $baseline.game_root
$combined = 'archive/pc/mod/zzzz_PTFR_Combined.archive'
$work = Join-Path $PSScriptRoot 'work'
$houses = [ordered]@{
    northside = 'B20C5B6FA3B6FD8E2217FB7340D6B3C355A9622BFD8D171B6DCB12943C55BCDD'
    japantown = '1490EF0B72C66B0AF2E8CA807DA3F8A2D13F5D7279A49EFB00E286BA847D3B00'
    glen = 'F7E03689F9A74A3A6A7EA80ED9A3C72306A6F73256311E7CC09DF1C6AE032DFC'
    corpo = '48944166F10CDAFD986EA9D445B9FFE7A117FA704794A3DDC7BAF508C39D13CA'
    kerry = '8824520DFB6D8BFF508C2F6F0C2CEA3157BD853C6F3360E7C2459809D43C9A6A'
}
$wk = Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package'
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk

function Depot($house) { "towercontinued\housing_h1\native\$($house)_services.scene" }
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
