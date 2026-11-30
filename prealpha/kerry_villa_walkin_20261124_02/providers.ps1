param([switch]$CheckOnly)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'inputs.ps1')
$out = Join-Path $work 'assets'
if (!$CheckOnly) {
    Plain $out
    if (Test-Path -LiteralPath $out) { throw 'Fresh capture required' }
    [void][IO.Directory]::CreateDirectory($out)
}
$depots = [ordered]@{
    kerry=$sceneDepot
    owner='towercontinued\housing_h1\native\kerry_visitor_owner.questphase'
    mirror='towercontinued\relationship_mirrors\m20.scene'
    native='dlc\dlc6_apart\scenes\dlc6_apart_kerry_villa_interactions.scene'
    northside='towercontinued\housing_h1\native\northside_services.scene'
    japantown='towercontinued\housing_h1\native\japantown_services.scene'
    glen='towercontinued\housing_h1\native\glen_services.scene'
    corpo='towercontinued\housing_h1\native\corpo_services.scene'
}
$keys = @{}
foreach ($alias in $depots.Keys) { $keys[$alias] = ArchiveKey $depots[$alias] }
$roots = @('archive/pc','mods','r6/cache/modded') | ForEach-Object {Join-Path $game $_} | Where-Object {Test-Path -LiteralPath $_ -PathType Container}
foreach ($root in $roots) {
    Plain $root
    if (@(Get-ChildItem -LiteralPath $root -Recurse -Force -Attributes ReparsePoint).Count) { throw "Linked archive path in $root" }
}
$archives = @(Get-ChildItem -LiteralPath $roots -Recurse -File -Filter '*.archive' | Sort-Object FullName -Unique)
$found = @{}
$members = [Collections.Generic.List[object]]::new()
foreach ($file in $archives) {
    $parsed = OpenArchive $file.FullName
    foreach ($alias in $depots.Keys) {
        $key = $keys[$alias]
        if (!$parsed.Files.ContainsKey($key)) { continue }
        $depot = $depots[$alias]
        $provider = [IO.Path]::GetRelativePath($game,$file.FullName).Replace('\','/')
        if ($found.ContainsKey($alias) -or ($depot.StartsWith('towercontinued\') -and $provider -cne $combined)) { throw "Unexpected provider $provider for $alias" }
        $sha = MemberHash $parsed.Files[$key]
        $filename = $alias+[IO.Path]::GetExtension($depot)
        if (!$CheckOnly) {
            if ($alias -ceq 'kerry' -and $sha -cne $sceneBefore) { throw 'Unexpected installed Kerry scene' }
            $raw = Join-Path $out $filename
            ExtractTo $parsed.Files[$key] $raw
            Export-Cr2wJson (Read-Cr2wFile $raw) ($raw+'.json')
        }
        $found[$alias] = $true
        $members.Add([pscustomobject][ordered]@{alias=$alias;depot=$depot;provider=$provider;file=$filename;sha256=$sha})
    }
}
if ($found.Count -ne $depots.Count) { throw 'Incomplete provider inventory' }
$json = [ordered]@{archives=$archives.Count;members=@($members | Sort-Object alias,provider)} | ConvertTo-Json -Depth 5
if ($CheckOnly) { $json } else { $json | Set-Content -LiteralPath (Join-Path $out 'providers.json') -Encoding utf8NoBOM; "Captured $($members.Count) villa assets from $($archives.Count) installed archives" }
