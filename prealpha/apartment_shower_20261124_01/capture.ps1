param([switch]$CheckOnly)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'inputs.ps1')
$out = Join-Path $work 'inputs_03'
if (!$CheckOnly) {
    Plain $out
    if (Test-Path -LiteralPath $out) { throw 'Fresh capture required' }
    [void][IO.Directory]::CreateDirectory($out)
}
$depots = [ordered]@{}
foreach ($house in $houses.Keys) {
    $depots[$house] = Depot $house
    $owner = if ($house -eq 'kerry') {'kerry_visitor_owner'} else {"$($house)_owner"}
    $depots["$($house)_owner"] = "towercontinued\housing_h1\native\$owner.questphase"
}
$depots.h10 = 'towercontinued\b0_h10_persistent\h10_interactions.scene'
$wsDir = 'base\workspots\quest\main_quests\epilogue\q203\q203_01_wakeup'
$depots.normal_idle = "$wsDir\player__stand_wall_lean_front_shower__01.workspot"
$depots.blood_idle = "$wsDir\player__stand_wall_lean_front_shower_blood__01.workspot"
$keys = @{}
foreach ($alias in $depots.Keys) { $keys[$alias] = ArchiveKey $depots[$alias] }
$roots = @('archive/pc','mods','r6/cache/modded') | ForEach-Object { Join-Path $game $_ } | Where-Object { Test-Path -LiteralPath $_ -PathType Container }
$archives = @(Get-ChildItem -LiteralPath $roots -Recurse -File -Filter '*.archive' | Sort-Object FullName -Unique)
$found = @{}
$members = [Collections.Generic.List[object]]::new()
foreach ($file in $archives) {
    $parsed = OpenArchive $file.FullName
    foreach ($alias in $depots.Keys) {
        $key = $keys[$alias]
        if (!$parsed.Files.ContainsKey($key)) { continue }
        $provider = [IO.Path]::GetRelativePath($game,$file.FullName).Replace('\','/')
        $depot = $depots[$alias]
        $isWorkspot = $depot.EndsWith('.workspot')
        if (!$isWorkspot -and ($found.ContainsKey($alias) -or $provider -cne $combined)) { throw "Unexpected provider for $depot in $provider" }
        $sha = MemberHash $parsed.Files[$key]
        $stem = if ($isWorkspot) { $alias+'_'+[regex]::Replace($provider, '[^a-zA-Z0-9_-]+', '_') } else { $alias }
        $filename = $stem+[IO.Path]::GetExtension($depot)
        if (!$CheckOnly) {
            if ($houses.Contains($alias) -and $houses[$alias] -cne $sha) { throw "Baseline changed for $alias" }
            $raw = Join-Path $out $filename
            ExtractTo $parsed.Files[$key] $raw
            Export-Cr2wJson (Read-Cr2wFile $raw) ($raw+'.json')
        }
        $found[$alias] = $true
        $members.Add([pscustomobject][ordered]@{alias=$alias;depot=$depot;provider=$provider;file=$filename;sha256=$sha})
    }
}
if ($found.Count -ne $depots.Count) { throw "Missing provider for $(@($depots.Keys | Where-Object { !$found.ContainsKey($_) }) -join ', ')" }
$result = [ordered]@{archives=$archives.Count;members=@($members | Sort-Object alias,provider)}
$json = $result | ConvertTo-Json -Depth 5
if ($CheckOnly) { $json } else { $json | Set-Content -LiteralPath (Join-Path $out 'providers.json') -Encoding utf8NoBOM; "Captured $($found.Count) resources from the installed archives" }
