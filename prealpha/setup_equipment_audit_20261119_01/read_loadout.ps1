param([Parameter(Mandatory)][string]$SaveFile, [Parameter(Mandatory)][string]$Output)
$ErrorActionPreference = 'Stop'
if (Test-Path -LiteralPath $Output) { throw 'Use a fresh output file.' }
$wk = (Resolve-Path "$PSScriptRoot/../../research/sidejobs_s28/tooling/wolvenkit_9_1_0/package").Path
. "$PSScriptRoot/../../tools/build_phase2a.ps1" -HelpersOnly -WolvenKitRoot $wk
$names = [WolvenKit.Common.Services.HashService]::new()
$names.Load()
function Get-Key($item) {
    '{0:X}/{1}/{2}' -f [uint64]$item.Id, [uint32]$item.RngSeed, [uint16]$item.UniqueCounter
}
function Get-Parts($part) {
    foreach ($child in $part.Children) {
        if ($null -ne $child.ItemInfo) {
            [ordered]@{id=([uint64]$child.ItemInfo.ItemId.Id).ToString('X'); slot=$child.AttachmentSlotTdbId.GetResolvedText()}
        }
        Get-Parts $child
    }
}
$bytes = [IO.File]::ReadAllBytes($SaveFile)
$digest = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
$stream = [IO.MemoryStream]::new($bytes, $false)
try {
    $save = $null
    $reader = [WolvenKit.RED4.Save.IO.CyberpunkSaveReader]::new($stream)
    if ($reader.ReadFile([ref]$save).ToString() -ne 'NoError') { throw 'Save decode failed.' }
    $chunks = ($save.Nodes | Where-Object Name -eq ScriptableSystemsContainer).Value.Content.Chunks
    $equipment = ($chunks | Where-Object { $_ -is [WolvenKit.RED4.Types.EquipmentSystem] }).OwnerData
    $development = ($chunks | Where-Object { $_ -is [WolvenKit.RED4.Types.PlayerDevelopmentSystem] }).PlayerData
    if ($equipment.Count -ne 1 -or $development.Count -ne 1) { throw 'Ambiguous saved owner.' }
    $rows = @(foreach ($area in $equipment[0].Chunk.Equipment.EquipAreas) {
        for ($i = 0; $i -lt $area.EquipSlots.Count; $i++) {
            $id = $area.EquipSlots[$i].ItemID
            if ([uint64]$id.Id -eq 0) { continue }
            [ordered]@{area=$area.AreaType.ToString(); slot=$i; key=Get-Key $id; id=([uint64]$id.Id).ToString('X'); flags=[byte]$id.Flags}
        }
    })
    $perks = @(foreach ($group in $development[0].Chunk.AttributesData) {
        foreach ($perk in $group.UnlockedPerks) {
            if ([int]$perk.CurrLevel -gt 0) { [ordered]@{name=$perk.Type.ToString(); rank=[int]$perk.CurrLevel} }
        }
    })
    $wanted = @{}
    foreach ($row in $rows) { $wanted[$row.key] = $true }
    $inventory = ($save.Nodes | Where-Object Name -eq inventory).Value
    $items = @(foreach ($container in $inventory.SubInventories) {
        foreach ($item in $container.Items) {
            $key = Get-Key $item.ItemInfo.ItemId
            if ($wanted.ContainsKey($key)) {
                $parts = if ($null -ne $item.ItemSlotPart) { Get-Parts $item.ItemSlotPart }
                [ordered]@{key=$key; flags=[byte]$item.ItemInfo.ItemId.Flags; container=$container.InventoryId.ToString()
                    parts=@($parts | Where-Object { $null -ne $_ })}
            }
        }
    })
    if ((Get-FileHash -LiteralPath $SaveFile).Hash -ne $digest) { throw 'Save changed during read.' }
    [ordered]@{save_sha256=$digest; equipped=$rows; perks=$perks; inventory_matches=$items} |
        ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $Output -Encoding utf8NoBOM
    "$(Split-Path -Leaf (Split-Path -Parent $SaveFile)) $($rows.Count) slots, $($perks.Count) perk records"
} finally { $stream.Dispose() }
