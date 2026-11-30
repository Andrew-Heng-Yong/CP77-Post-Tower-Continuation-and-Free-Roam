# The newer WolvenKit sector reader exposes the placed node index and persistent world node ID.
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$wk = Join-Path $repo 'prealpha/world_overlap_20261116_01/work/tooling/wolvenkit_10_0_0_beta_1/package'
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$inputs = Join-Path $PSScriptRoot 'work/assets'
$dest = Join-Path $PSScriptRoot 'work/geometry'
if (Test-Path -LiteralPath $dest) { throw 'Fresh geometry export required' }
[void][IO.Directory]::CreateDirectory($dest)
$sources = (Get-Content -Raw -LiteralPath (Join-Path $inputs 'providers.json') | ConvertFrom-Json).members
foreach ($r in $sources | Where-Object alias -in 'area','mirror_area') {
    $file = Join-Path $inputs $r.file
    if ((Get-FileHash -LiteralPath $file).Hash -cne $r.sha256) { throw 'Captured sector drift' }
    Export-Cr2wJson (Read-Cr2wFile $file) (Join-Path $dest ($r.file+'.json'))
}
