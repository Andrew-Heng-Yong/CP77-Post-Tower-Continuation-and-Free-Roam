param([switch]$CheckOnly)
$ErrorActionPreference='Stop'
$repo=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$manifest=Join-Path $repo 'prealpha/voodoo_entry_20261124_01/installed_manifest.json'
if ((Get-FileHash -LiteralPath $manifest).Hash -cne 'E6EFC9B44F2472936343B4400073C698A8B9C8480D279B88A5FF3F54A62B6B27') { throw 'Unexpected installed baseline' }
$prior=Get-Content -Raw -LiteralPath $manifest | ConvertFrom-Json
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$root=Join-Path $PSScriptRoot 'work/providers_02'
if (!$CheckOnly) {
    if (Test-Path -LiteralPath $root) { throw 'Fresh capture required' }
    [void][IO.Directory]::CreateDirectory($root)
}
$assets=[ordered]@{
    epilogue='ep1\gameplay\gui\world\internet\internet_2_years_later\internet_2_years_later.questphase'
    regular='base\gameplay\gui\world\internet\internet_content.questphase'
    media='ep1\quest\bugfixing\additional_content\ep1_media_bugfixing.questphase'
    epjournal='ep1\journal\cooked_journal.journal'
    basejournal='base\journal\cooked_journal.journal'
}
$ids=@{}
foreach ($name in $assets.Keys) { $ids[$name]=[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($assets[$name]) }
$service=[WolvenKit.Common.Services.HashService]::new()
$service.Load()
$roots=@('archive/pc','mods','r6/cache/modded') | ForEach-Object { Join-Path $prior.game_root $_ } | Where-Object { Test-Path -LiteralPath $_ -PathType Container }
foreach ($r in $roots) {
    if ((Get-Item -LiteralPath $r -Force).Attributes -band [IO.FileAttributes]::ReparsePoint -or @(Get-ChildItem -LiteralPath $r -Force -Recurse -Attributes ReparsePoint).Count) {throw "Unexpected archive reparse point at $r"}
}
$files=@(Get-ChildItem -LiteralPath $roots -File -Recurse -Filter '*.archive' | Sort-Object FullName -Unique)
$found=@(foreach ($f in $files) {
    $archive=$null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($f.FullName,$service,[ref]$archive).ToString() -cne 'NoError') { throw "Unreadable archive $f" }
    foreach ($name in $assets.Keys) {
        $key=$ids[$name]
        if (!$archive.Files.ContainsKey($key)) {continue}
        $stream=[IO.MemoryStream]::new()
        try {
            $archive.Files[$key].Extract($stream)
            $stream.Position=0
            $hash=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($stream))
            $label=$f.BaseName+'_'+$name+[IO.Path]::GetExtension($assets[$name])
            if (!$CheckOnly -and $name -ne 'basejournal') {
                $raw=Join-Path $root $label
                [IO.File]::WriteAllBytes($raw,$stream.ToArray())
                Export-Cr2wJson (Read-Cr2wFile $raw) ($raw+'.json')
            }
            [ordered]@{name=$name;depot=$assets[$name];provider=[IO.Path]::GetRelativePath($prior.game_root,$f.FullName).Replace('\','/');file=$label;sha256=$hash}
        } finally { $stream.Dispose() }
    }
})
if (@($found | ForEach-Object {$_['name']} | Sort-Object -Unique).Count -ne $assets.Count) {throw 'A required internet resource is missing'}
$json=[ordered]@{archives=$files.Count;members=$found} | ConvertTo-Json -Depth 4
if ($CheckOnly) {$json} else {
    $json | Set-Content -LiteralPath (Join-Path $root 'providers.json') -Encoding utf8NoBOM
    "Captured $($found.Count) providers across $($files.Count) archives."
}
