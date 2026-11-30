# Read the downloaded archive, its ArchiveXL registration and every installed archive index.
param([switch]$Installed,[switch]$Capture)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$game = (Get-Content -Raw -LiteralPath (Join-Path $repo 'prealpha/computer_net_20261125_01/installed_manifest.json') | ConvertFrom-Json).game_root
$work = Join-Path $PSScriptRoot 'work'
$name = 'archive/pc/mod/IdleAnywhere.archive'
$source = if ($Installed) {Join-Path $game $name} else {Join-Path $work ('payload/'+$name)}
if ((Get-FileHash -LiteralPath $source).Hash -cne '38F5A1FABC575B9882D684F5DE9B691F5658CEFCE195CCB40C9E199FDEF06D3A') {throw 'Different Idle Anywhere archive'}
$svc = [WolvenKit.Common.Services.HashService]::new()
$svc.Load()
function OpenArchive($path) {
    $arc = $null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($path,$svc,[ref]$arc).ToString() -cne 'NoError') {throw "Cannot read $path"}
    return $arc
}
function FileBytes($file) {
    $s = [IO.MemoryStream]::new()
    try {$file.Extract($s); return ,$s.ToArray()} finally {$s.Dispose()}
}
function Hash($data) {[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([byte[]]$data))}
function Key([string]$depot) {[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($depot)}
$idle = OpenArchive $source
$refList = @((Get-Content -LiteralPath ($source+'.xl')) | ForEach-Object {if ($_ -match '^\s*(?:-\s+|[a-z]{2}-[a-z]{2}:\s+)(base\\\S+)$') {$Matches[1]}})
if ($refList.Count -ne 20 -or @($refList | Select-Object -Unique).Count -ne 20) {throw 'Different XL references'}
foreach ($ref in $refList) {if (!$idle.Files.ContainsKey((Key $ref))) {throw "Missing $ref"}}
$keys = [Collections.Generic.HashSet[uint64]]::new()
$named = @{}
foreach ($ref in $refList) {$named[(Key $ref)]=$ref}
$phase = 'base\quest\deceptious_quests\deceptious_quest_05.questphase'
$named[(Key $phase)]=$phase
$entities = @(Get-Content -LiteralPath (Join-Path $work 'payload/r6/tweaks/IdleAnywhere.yaml') | ForEach-Object {if ($_ -match '^\s+entityTemplatePath:\s+(\S+)$') {$Matches[1]}})
foreach ($ref in $entities) {$named[(Key $ref)]=$ref; [void]$keys.Add((Key $ref))}
$assets = Join-Path $work 'assets'
if ($Capture) {[void][IO.Directory]::CreateDirectory($assets)}
$packed = @(foreach ($pair in $idle.Files.GetEnumerator()) {
    $k = $pair.Key
    [void]$keys.Add($k)
    $depot = if ($named.ContainsKey($k)) {$named[$k]} else {$pair.Value.Name}
    $b = FileBytes $pair.Value
    if ($Capture -and ($depot -match '\.(questphase|scene|streamingsector|streamingblock)$' -or $depot -match '^\d+$')) {
        $raw = Join-Path $assets ([IO.Path]::GetFileName($depot))
        [IO.File]::WriteAllBytes($raw,$b)
        $doc = Read-Cr2wFile $raw
        Export-Cr2wJson $doc ($raw+'.json')
    }
    [ordered]@{key=$k.ToString();name=$depot;sha256=(Hash $b)}
})
$roots = @('archive/pc','mods','r6/cache/modded') | ForEach-Object {Join-Path $game $_} | Where-Object {Test-Path -LiteralPath $_ -PathType Container}
foreach ($root in $roots) {
    if ((Get-Item -LiteralPath $root -Force).Attributes -band [IO.FileAttributes]::ReparsePoint -or @(Get-ChildItem -LiteralPath $root -Force -Recurse -Attributes ReparsePoint).Count) {throw "Linked archive tree $root"}
}
$arcs = @(Get-ChildItem -LiteralPath $roots -Recurse -File -Filter '*.archive' | Sort-Object FullName -Unique)
$existing = @(foreach ($f in $arcs) {
    $a = OpenArchive $f.FullName
    $relative = [IO.Path]::GetRelativePath($game,$f.FullName).Replace('\','/')
    foreach ($k in $keys) {
        if ($a.Files.ContainsKey($k)) {
            $b = FileBytes $a.Files[$k]
            $depot = if ($named.ContainsKey($k)) {$named[$k]} else {$a.Files[$k].Name}
            [ordered]@{archive=$relative;key=$k.ToString();name=$depot;sha256=(Hash $b)}
        }
    }
})
$data = [ordered]@{archives=$arcs.Count;packed=$packed;existing=$existing;xl=$refList;entities=$entities}
$data | ConvertTo-Json -Depth 5
