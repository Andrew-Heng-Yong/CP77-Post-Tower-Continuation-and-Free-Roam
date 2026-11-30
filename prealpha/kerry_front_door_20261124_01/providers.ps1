param([switch]$CheckOnly)
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$manifest = Join-Path $repo 'prealpha/kerry_villa_walkin_20261124_02/installed_manifest.json'
if ((Get-FileHash -LiteralPath $manifest).Hash -cne '71C30B0DDB2CA677C2861165935FF8A30515634A72FBBE3B6C51D6D861EF3B20') { throw 'Changed baseline manifest' }
$game = (Get-Content -Raw -LiteralPath $manifest | ConvertFrom-Json).game_root
$out = Join-Path $PSScriptRoot 'work/providers'
$depots = [ordered]@{
    entrance='base\worlds\03_night_city\_compiled\default\exterior_2_16_3_0.streamingsector'
    side='base\worlds\03_night_city\_compiled\default\exterior_1_17_3_0.streamingsector'
    template='base\gameplay\devices\doors\custom\quest\kerrys_villa.ent'
    quest='base\quest\side_quests\sq011\scenes\sq011_01_kerry_mansion.scene'
    fixup='base\quest\bugfixing\sidequests\sq011\sq011_quest_bugfixes.questphase'
    visitor='towercontinued\housing_h1\native\kerry_visitor_owner.questphase'
    apartment='towercontinued\housing_h1\native\kerry_services.scene'
}
if (!$CheckOnly) {
    if (Test-Path -LiteralPath $out) { throw 'Captured providers already exist' }
    [void][IO.Directory]::CreateDirectory($out)
}
$keys = @{}
foreach ($alias in $depots.Keys) { $keys[$alias]=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($depots[$alias]) }
$hashes = [WolvenKit.Common.Services.HashService]::new()
$hashes.Load()
$roots = @('archive/pc','mods','r6/cache/modded') | ForEach-Object {Join-Path $game $_} | Where-Object {Test-Path -LiteralPath $_ -PathType Container}
foreach ($dir in $roots) {
    for ($p=[IO.DirectoryInfo]::new($dir); $p; $p=$p.Parent) {
        if ($p.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Linked path $p" }
    }
    if (@(Get-ChildItem -LiteralPath $dir -Recurse -Force -Attributes ReparsePoint).Count) { throw "Linked archive path in $dir" }
}
$archives = @(Get-ChildItem -LiteralPath $roots -Recurse -File -Filter '*.archive' | Sort-Object FullName -Unique)
$rows = @(foreach ($file in $archives) {
    $archive=$null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($file.FullName,$hashes,[ref]$archive).ToString() -cne 'NoError') { throw "Unreadable $file" }
    foreach ($alias in $depots.Keys) {
        $key=$keys[$alias]
        if (!$archive.Files.ContainsKey($key)) { continue }
        $stream=[IO.MemoryStream]::new()
        try {
            $archive.Files[$key].Extract($stream)
            $stream.Position=0
            $hash=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($stream))
            if (!$CheckOnly -and $alias -ceq 'template') {
                $dest=Join-Path $out ($file.BaseName+'.ent')
                [IO.File]::WriteAllBytes($dest,$stream.ToArray())
                Export-Cr2wJson (Read-Cr2wFile $dest) ($dest+'.json')
            }
            [pscustomobject][ordered]@{alias=$alias;depot=$depots[$alias];provider=[IO.Path]::GetRelativePath($game,$file.FullName).Replace('\','/');sha256=$hash}
        } finally { $stream.Dispose() }
    }
})
if (@($rows.alias | Sort-Object -Unique).Count -ne $depots.Count) { throw 'Required villa asset is absent' }
$result=[ordered]@{archives=$archives.Count;members=@($rows | Sort-Object alias,provider)} | ConvertTo-Json -Depth 4
if ($CheckOnly) { $result } else {
    $result | Set-Content -LiteralPath (Join-Path $out 'providers.json') -Encoding utf8NoBOM
    "Found $($rows.Count) matches across $($archives.Count) archives."
}
