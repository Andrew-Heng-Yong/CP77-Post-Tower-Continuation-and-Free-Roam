param([switch]$PilotOnly)
$ErrorActionPreference='Stop'
$repo=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$m=Get-Content -Raw (Join-Path $repo 'prealpha/kerry_front_door_20261124_01/installed_manifest.json') | ConvertFrom-Json
$out=Join-Path $PSScriptRoot 'work/graphs'
if ((Test-Path -LiteralPath $out) -and !$PilotOnly) {throw 'Existing graph outputs'}
[void][IO.Directory]::CreateDirectory($out)
$source=Get-Content -Raw (Join-Path $PSScriptRoot 'work/source.json') | ConvertFrom-Json -AsHashtable
$failed=@(foreach ($depot in $source.Keys) {
    if ($depot -notmatch '^towercontinued\\(sidejob|side_job|gig|native_gigs|special_gigs|cyberpsycho|ncpd_|courier_|races_|airdrop_|dogtown_|phone_|paradise|ncart|quest_parity|quest_restoration|resume_rd|judy_dennis)' -or !$depot.EndsWith('.questphase')) {continue}
    if ($PilotOnly -and !$depot.StartsWith('towercontinued\side_job_pilot_s1\')) {continue}
    $path=Join-Path $m.archive_source $depot; $dest=Join-Path $out ($depot+'.json')
    try {
        if ((Test-Path -LiteralPath $dest) -or (Get-FileHash -LiteralPath $path).Hash -cne $source[$depot]) {throw 'Existing export or source drift'}
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dest))
        Export-Cr2wJson (Read-Cr2wFile $path) $dest
    } catch { [ordered]@{depot=$depot;error=$_.Exception.Message} }
})
$result=if ($PilotOnly) {'pilot_failures.json'} else {'failures.json'}
ConvertTo-Json -InputObject $failed -Depth 3 | Set-Content -LiteralPath (Join-Path $out $result) -Encoding utf8NoBOM
"Decoded $(@(Get-ChildItem $out -Filter '*.questphase.json' -File -Recurse).Count) phases with $($failed.Count) failures."
