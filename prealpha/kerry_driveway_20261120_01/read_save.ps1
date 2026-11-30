# Project only named villa facts, scene keys and quest registrations from the preserved save.
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$workspace = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$wk = Join-Path $workspace 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package'
. (Join-Path $workspace 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$readerType = [WolvenKit.RED4.Save.IO.CyberpunkSaveReader]
if ((Get-FileHash -LiteralPath $readerType.Assembly.Location).Hash -cne 'EF17F40D73F207F0F71F1F41A70A4549A19792D438F680A9BFBB4800D2EE2987') { throw 'Unexpected save reader' }
$file = Join-Path $workspace 'recovery/kerry_house_crash_20261120_01/saves/AutoSave-1/sav.dat'
$bytes = [IO.File]::ReadAllBytes($file)
$hash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
if ($hash -cne '45E53F9DCEF6C3D098D6329527AAB46ED16E9491FCA91A1697F5A5931DE210BE') { throw 'Different driveway fixture' }
$stream = [IO.MemoryStream]::new($bytes,$false)
$reader = $readerType::new($stream)
try {
    $save = $null
    if ($reader.ReadFile([ref]$save).ToString() -ne 'NoError' -or $save.FileHeader.SaveVersion -ne 277) { throw 'Unexpected save format' }
    function One($nodes, [string]$name) {
        $hits = @($nodes | Where-Object Name -ceq $name)
        if ($hits.Count -ne 1) { throw "Expected one $name" }
        return $hits[0]
    }
    $quest = One $save.Nodes 'questSystem'
    $db = One $quest.Children 'FactsDB'
    if ($db.Children.Count -ne 10) { throw 'Unexpected FactsDB' }
    $getHash = [WolvenKit.RED4.Save.Fact].GetMethods() | Where-Object { $_.Name -ceq 'op_Implicit' -and $_.ReturnType -eq [uint32] }
    $wanted = @{}
    $facts = [ordered]@{}
    foreach ($name in @('PostTowerFreeRoamActive','PTFRH1_Ready','PTFRH1_Revision','PTFRH1_Fault','PTFRH1_kerry_ScopeIssued','PTFRH1_kerry_ServiceActive','PTFRRM20_Suspended','q307_done','q307_finished','q307_active','q307_2079','q307_main_game_killed','q307_ep1_killed','q101_done','apartment_on','sq028_kerry_friend','sq028_kerry_relationship','mirror_interaction_disabled','PTFRBASE_Suspended')) {
        $key = [uint32]$getHash.Invoke($null, @([WolvenKit.RED4.Save.Fact]::op_Implicit($name)))
        $wanted.Add($key, $name)
        $facts[$name] = $null
    }
    foreach ($entry in $db.Children[0].Value.FactEntries) {
        $key = [uint32]$getHash.Invoke($null, @($entry.FactName))
        if ($wanted.ContainsKey($key)) { $facts[$wanted[$key]] = [uint32]$entry.Value }
    }
    $instances = (One (One $save.Nodes 'SceneSystem').Children 'instances').Value.HeaderBlob
    $hex = [Convert]::ToHexString($instances)
    $sceneKeys = [ordered]@{}
    foreach ($depot in @('towercontinued\housing_h1\native\kerry_services.scene','towercontinued\relationship_mirrors\m20.scene','dlc\dlc6_apart\scenes\dlc6_apart_kerry_villa_interactions.scene','base\quest\side_quests\sq011\scenes\sq011_01_kerry_mansion.scene')) {
        $key = [WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($depot)
        $pattern = [Convert]::ToHexString([BitConverter]::GetBytes([uint64]$key))
        $sceneKeys[$depot] = @([regex]::Matches($hex,$pattern) | Where-Object { $_.Index % 2 -eq 0 }).Count
    }
    # EP1 is root 1 in this save schema. Bind both ArchiveXL inputs and their descendants.
    $paths = @{}
    $index = (One $quest.Children 'customArray').Value.Unknown
    for ($i = 0; $i -lt $index.Count;) {
        $count = $index[$i++]
        if ($count -lt 1 -or $i + $count -gt $index.Count) { throw 'Malformed phase index' }
        $route = [uint16[]]$index[$i..($i+$count-1)]
        $i += $count
        if ($count -lt 2 -or $route[0] -ne 1 -or $route[1] -notin 64078,37504) { continue }
        $key = [uint64]0x01800013
        foreach ($word in $route) {
            $key = (($key -bxor ($word -band 255)) * 16777619) -band 4294967295
            $key = (($key -bxor ($word -shr 8)) * 16777619) -band 4294967295
        }
        $paths.Add([uint32]$key, ($route -join '/'))
    }
    $handlers = @(foreach ($row in (One $quest.Children 'eventManager').Value.Unknown) {
        $phase = [uint32]$row.Unknown2
        $node = [uint32]$row.Unknown3 + (([uint32]$row.Unknown4) -shl 16)
        if ($row.Unknown1 -and $paths.ContainsKey($phase) -and $node -ne 65535) {
            [ordered]@{route=$paths[$phase];node=$node;type_token=('0x{0:X16}' -f $row.Unknown1)}
        }
    })
    [ordered]@{save_sha256=$hash;facts=$facts;phase_paths=@($paths.Values | Sort-Object);registrations=$handlers;scene_instance_key_hits=$sceneKeys;scene_header_bytes=$instances.Length} | ConvertTo-Json -Depth 7
} finally {
    $reader.Dispose()
    $stream.Dispose()
}
