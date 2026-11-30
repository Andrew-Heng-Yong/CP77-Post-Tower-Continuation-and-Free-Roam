# Recreate the local inputs for the media build and save-fixture comparison.
$ErrorActionPreference = 'Stop'
$ws = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$wk = Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package'
$prefix = 'ep1\gameplay\gui\world\loading_screens\loading_screen_5_after_q305\'
& (Join-Path $PSScriptRoot 'read_ui.ps1') -Depots @(($prefix+'loading_screen_5a_after_q305.inkwidget'),
    ($prefix+'loading_screen_5a_after_q305_animation.inkanim'),($prefix+'assets\shot_01_5a.inkatlas'))
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$installed = Get-Content -Raw -LiteralPath (Join-Path $ws 'prealpha/setup_perk_equipment_20261119_01/installed_manifest.json') | ConvertFrom-Json
$stream = [IO.File]::OpenRead((Join-Path $installed.game_root 'r6/cache/tweakdb_ep1.bin'))
try {
    $db = $null
    if (([WolvenKit.RED4.TweakDB.TweakDBReader]::new($stream)).ReadFile([ref]$db).ToString() -ne 'NoError') { throw 'Unreadable expansion database' }
} finally { $stream.Dispose() }
$record = [ordered]@{}
foreach ($name in 'loadingScreenResource','firstAnimLibraryName','secondAnimLibraryName','thirdAnimLibraryName',
    'firstAnimName','secondAnimName','thirdAnimName','voTrackAnimName','loopAnimName','mainMenuResource','isBase') {
    $key = [WolvenKit.RED4.Types.TweakDBID]::CalculateHash("InitLoadingScreen.Ep1LoadingScreenAfterQ305a.$name")
    $value = $db.Flats.GetValue($key)
    $record[$name] = if ($null -eq $value) { '' } else { $value.ToString() }
}
$record | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $PSScriptRoot 'work/stock-record.json') -Encoding utf8NoBOM
& (Join-Path $ws 'prealpha/misty_rooftop_seat_repair_20261118_01/read_saved_facts.ps1') -Slots @('ManualSave-32','AutoSave-13','AutoSave-16') |
    Set-Content -LiteralPath (Join-Path $PSScriptRoot 'work/wk-facts.json') -Encoding utf8NoBOM
