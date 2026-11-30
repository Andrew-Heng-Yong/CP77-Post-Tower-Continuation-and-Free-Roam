$ErrorActionPreference = 'Stop'
$ws = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$path = Join-Path $PSScriptRoot 'work/capture/report/attch/sav.dat'
$bytes = [IO.File]::ReadAllBytes($path)
$digest = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
if ($digest -cne '8EAF1BB67126EED34D518A520DB1654482E10BE2BD78D7ECD58F8FE14DB9A33E') { throw 'Wrong save fixture' }
$readerType = [WolvenKit.RED4.Save.IO.CyberpunkSaveReader]
if ((Get-FileHash -LiteralPath $readerType.Assembly.Location).Hash -cne 'EF17F40D73F207F0F71F1F41A70A4549A19792D438F680A9BFBB4800D2EE2987') { throw 'Save reader changed' }
function One($list,$name) {
    $hits = @($list | Where-Object Name -ceq $name)
    if ($hits.Count -ne 1) { throw "Ambiguous $name" }
    $hits[0]
}
$stream = [IO.MemoryStream]::new($bytes,$false)
$reader = $readerType::new($stream)
try {
    $save = $null
    if ($reader.ReadFile([ref]$save).ToString() -cne 'NoError' -or $save.FileHeader.SaveVersion -ne 277) { throw 'Save read failed' }
    $quest = One $save.Nodes 'questSystem'
    $factKeys = @{}
    $facts = [ordered]@{}
    $hashMethod = [WolvenKit.RED4.Save.Fact].GetMethods() | Where-Object { $_.Name -eq 'op_Implicit' -and $_.ReturnType -eq [uint32] }
    foreach ($name in 'PostTowerFreeRoamActive','PTFRH1_Ready','PTFRH1_Revision','PTFRH1_Fault','PTFRH1_kerry_ScopeIssued','PTFRH1_kerry_ServiceActive','PTFRRM20_Suspended','q307_done','q307_finished','q307_ep1_killed','q307_main_game_killed','q101_done','sq028_kerry_friend','sq028_kerry_relationship') {
        $factKeys.Add([uint32]$hashMethod.Invoke($null,@([WolvenKit.RED4.Save.Fact]::op_Implicit($name))),$name)
        $facts[$name] = $null
    }
    foreach ($f in (One $quest.Children 'FactsDB').Children[0].Value.FactEntries) {
        $k = [uint32]$hashMethod.Invoke($null,@($f.FactName))
        if ($factKeys.ContainsKey($k)) { $facts[$factKeys[$k]] = [int]$f.Value }
    }
    $catalog = (One $quest.Children 'customArray').Value.Unknown
    $routes = @{}
    for ($i=0; $i -lt $catalog.Count;) {
        $len = $catalog[$i++]
        if ($len -lt 1 -or $len+$i -gt $catalog.Count) { throw 'Bad saved path' }
        $route = [uint16[]]$catalog[$i..($i+$len-1)]
        $i += $len
        $label = $route -join '/'
        if ($label -notmatch '^(1/(64078|37504)(/|$)|0/2/82/3/(17/154/2/13/94/11/2|22/4/15/68)(/|$))') { continue }
        $h = if ($route[0] -eq 1) { [uint64]0x01800013 } else { [uint64]2166136261 }
        foreach ($word in $route) {
            $h = (($h -bxor ($word -band 255))*16777619) -band 4294967295
            $h = (($h -bxor ($word -shr 8))*16777619) -band 4294967295
        }
        $routes.Add([uint32]$h,$label)
    }
    $events = @(foreach ($e in (One $quest.Children 'eventManager').Value.Unknown) {
        $key = [uint32]$e.Unknown2
        $node = [uint32]$e.Unknown3 + (([uint32]$e.Unknown4) -shl 16)
        if ($e.Unknown1 -and $node -ne 65535 -and $routes.ContainsKey($key)) { [ordered]@{route=$routes[$key];node=$node} }
    })
    $scenes = [Convert]::ToHexString((One (One $save.Nodes 'SceneSystem').Children 'instances').Value.HeaderBlob)
    $activeKeys = [ordered]@{}
    foreach ($resource in 'towercontinued\housing_h1\native\kerry_services.scene','towercontinued\relationship_mirrors\m20.scene','dlc\dlc6_apart\scenes\dlc6_apart_kerry_villa_interactions.scene') {
        $id = [WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($resource)
        $needle = [Convert]::ToHexString([BitConverter]::GetBytes([uint64]$id))
        $activeKeys[$resource] = @([regex]::Matches($scenes,$needle) | Where-Object { ($_.Index % 2) -eq 0 }).Count
    }
    [ordered]@{sha256=$digest;facts=$facts;routes=@($routes.Values|Sort-Object);handlers=$events;scene_header_keys=$activeKeys} | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $PSScriptRoot 'work/save.json') -Encoding utf8NoBOM
} finally { $reader.Dispose(); $stream.Dispose() }
