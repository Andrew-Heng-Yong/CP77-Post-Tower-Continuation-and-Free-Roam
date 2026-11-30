$ErrorActionPreference='Stop'
$repo=(Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
$source=Join-Path $repo 'prealpha/kerry_villa_walkin_20261124_02/work/package_01/source'
$wk=Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package'
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$out=Join-Path $PSScriptRoot 'work/phases'
if (Test-Path $out) {throw 'Fresh export required'}
[void][IO.Directory]::CreateDirectory($out)
$dirs=@('native_gigs_u9','special_gigs_u9','gigs_u10','gig_phone_u9') | ForEach-Object {Join-Path $source "towercontinued/$_"}
$rows=@(foreach($f in (Get-ChildItem -LiteralPath $dirs -File -Recurse -Filter '*.questphase' | Sort-Object FullName)){
    $depot=[IO.Path]::GetRelativePath($source,$f.FullName)
    $dest=Join-Path $out ($depot+'.json')
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dest))
    Export-Cr2wJson (Read-Cr2wFile $f.FullName) $dest
    [ordered]@{depot=$depot;sha256=(Get-FileHash $f.FullName).Hash;export_sha256=(Get-FileHash $dest).Hash}
})
$rows | ConvertTo-Json -Depth 4 | Set-Content (Join-Path $PSScriptRoot 'gig_phase_manifest.json') -Encoding utf8NoBOM
"Read back $($rows.Count) private phases."
