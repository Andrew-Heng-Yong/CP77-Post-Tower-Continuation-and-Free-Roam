# Inspect the matching native persistent-state records without writing to a save.
param([ValidateSet('AutoSave-10','ManualSave-10','AutoSave-13')][string]$Slot='AutoSave-10')
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$state = Get-Content -Raw -LiteralPath (Join-Path $repo 'prealpha/kerry_villa_walkin_20261124_02/installed_manifest.json') | ConvertFrom-Json
$path = Join-Path $state.save_root "$Slot/sav.dat"
$out = Join-Path $PSScriptRoot "work/saves/$Slot.json"
if (Test-Path -LiteralPath $out) { throw 'Fresh save readback required' }
$bytes = [IO.File]::ReadAllBytes($path)
$hash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
$stream = [IO.MemoryStream]::new($bytes,$false)
$reader = [WolvenKit.RED4.Save.IO.CyberpunkSaveReader]::new($stream)
try {
    $save = $null
    if ($reader.ReadFile([ref]$save).ToString() -cne 'NoError') { throw 'Unreadable save' }
    $system = ($save.Nodes | Where-Object Name -eq 'PersistencySystem2').Value
    $keys = @{
        '13571971157488049661'='front entity'; '11467757050947448966'='front controller'; '5293279856884262858'='front Component'
        '15228894341525552419'='side entity'; '14921697557676831728'='side controller'; '13946124205964832940'='side Component'
    }
    $matches = @(foreach ($row in $system.Entries) {
        $id = $row.Id.ToString()
        if (!$keys.ContainsKey($id)) { continue }
        $json = [WolvenKit.RED4.CR2W.JSON.RedJsonSerializer]::Serialize($row.Data,[WolvenKit.RED4.CR2W.JSON.RedJsonSerializerOptions]::new())
        [ordered]@{id=$id;identity=$keys[$id];state=($json | ConvertFrom-Json)}
    })
    $names = @('PostTowerFreeRoamActive','PTFRP0_DR13','PTFRH1_Ready','PTFRH1_Revision','PTFRH1_Fault','PTFRH1_kerry_ScopeIssued','PTFRH1_kerry_ServiceActive','sq028_kerry_friend','sq028_kerry_relationship','sq011_done','q307_done','q307_finished','q307_2079','q307_active','q307_main_game_killed','q307_ep1_killed')
    $names += @('q307_debug_reset','PTFRH1_RelationshipsApplied','PTFRPA2_Started','q101_done')
    $names += @('h10','northside','japantown','glen','corpo') | ForEach-Object {"PTFRH1_${_}_LossApplied"}
    $fn = [WolvenKit.RED4.Save.Fact].GetMethods() | Where-Object { $_.Name -ceq 'op_Implicit' -and $_.ReturnType -eq [uint32] }
    $facts = [ordered]@{}
    $wanted = @{}
    foreach ($n in $names) {
        $facts[$n] = $null
        $wanted[[uint32]$fn.Invoke($null,@([WolvenKit.RED4.Save.Fact]::op_Implicit($n)))] = $n
    }
    $quest = $save.Nodes | Where-Object Name -eq 'QuestSystem'
    $db = $quest.Children | Where-Object Name -eq 'FactsDB'
    foreach ($f in $db.Children[0].Value.FactEntries) {
        $k = [uint32]$fn.Invoke($null,@($f.FactName))
        if ($wanted.ContainsKey($k)) { $facts[$wanted[$k]] = [int]$f.Value }
    }
    if ((Get-FileHash -LiteralPath $path).Hash -cne $hash) { throw 'Save changed during read' }
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($out))
    [ordered]@{slot=$Slot;sha256=$hash;facts=$facts;matches=$matches} | ConvertTo-Json -Depth 35 | Set-Content -LiteralPath $out -Encoding utf8NoBOM
    "$Slot — $($matches.Count) matching saved device records"
} finally { $reader.Dispose(); $stream.Dispose() }
