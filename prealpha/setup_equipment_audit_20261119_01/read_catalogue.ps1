param([Parameter(Mandatory)][string]$Database, [Parameter(Mandatory)][string]$Output)
$ErrorActionPreference = 'Stop'
if (Test-Path -LiteralPath $Output) { throw 'Use a fresh output file.' }
$wk = (Resolve-Path "$PSScriptRoot/../../research/sidejobs_s28/tooling/wolvenkit_9_1_0/package").Path
. "$PSScriptRoot/../../tools/build_phase2a.ps1" -HelpersOnly -WolvenKitRoot $wk
$names = [WolvenKit.Common.Services.HashService]::new()
$names.Load()
Add-Type @'
public static class EquipmentAuditFlat {
    public static ulong Append(ulong id, string suffix) {
        uint crc = (uint)id ^ 0xffffffffu;
        foreach (byte c in System.Text.Encoding.ASCII.GetBytes(suffix)) {
            crc ^= c;
            for (int i = 0; i < 8; i++) crc = (crc >> 1) ^ ((crc & 1) == 0 ? 0u : 0xedb88320u);
        }
        return (((id >> 32) + (ulong)suffix.Length) << 32) | (crc ^ 0xffffffffu);
    }
}
'@
function Get-Ids($values) {
    foreach ($id in $values) {
        if ($null -ne $id) { ([uint64]$id).ToString('X') }
    }
}
function Resolve-Id($id) {
    if ($null -eq $id -or [uint64]$id -eq 0) { return '' }
    $resolved = $id.GetResolvedText()
    if ($resolved) { return $resolved }
    return '0x' + ([uint64]$id).ToString('X')
}
function Read-ListedParts([uint64]$key) {
    if (!$partLists.ContainsKey($key)) {
        $parts = @(Get-Ids $db.Flats.GetValue([EquipmentAuditFlat]::Append($key, '.itemPartPreset'))
            foreach ($entry in $db.Flats.GetValue([EquipmentAuditFlat]::Append($key, '.itemPartList'))) {
                Get-Ids $db.Flats.GetValue([EquipmentAuditFlat]::Append([uint64]$entry, '.item'))
            })
        $partLists[$key] = @{
            slot=@(Get-Ids $db.Flats.GetValue([EquipmentAuditFlat]::Append($key, '.slot')))
            parts=$parts
        }
    }
    $partLists[$key]
}
function Read-BlueprintSlots([uint64]$key) {
    if ($key -eq 0) { return }
    if (!$blueprints.ContainsKey($key)) {
        $root = $db.Flats.GetValue([EquipmentAuditFlat]::Append($key, '.rootElement'))
        $todo = [Collections.Generic.Stack[uint64]]::new()
        $seen = [Collections.Generic.HashSet[uint64]]::new()
        if ($null -ne $root) { $todo.Push([uint64]$root) }
        $blueprints[$key] = @(while ($todo.Count) {
            $node = $todo.Pop()
            if (!$seen.Add($node)) { continue }
            if ($node -ne [uint64]$root) {
                Get-Ids $db.Flats.GetValue([EquipmentAuditFlat]::Append($node, '.slot'))
            }
            foreach ($child in $db.Flats.GetValue([EquipmentAuditFlat]::Append($node, '.childElements'))) {
                $todo.Push([uint64]$child)
            }
        })
    }
    $blueprints[$key]
}
$before = (Get-FileHash -LiteralPath $Database).Hash
$stream = [IO.File]::OpenRead($Database)
try {
    $db = $null
    $read = [WolvenKit.RED4.TweakDB.TweakDBReader]::new($stream).ReadFile([ref]$db)
    if ($read.ToString() -ne 'NoError') { throw "TweakDB read failed: $read" }
} finally { $stream.Dispose() }
$writer = [IO.StreamWriter]::new($Output, $false)
$partLists = @{}
$blueprints = @{}
try {
    foreach ($record in $db.Records) {
        $kind = $record.Item2
        if (![WolvenKit.RED4.Types.gamedataItem_Record].IsAssignableFrom($kind)) { continue }
        $id = [uint64]$record.Item1
        $area = $db.Flats.GetValue([EquipmentAuditFlat]::Append($id, '.equipArea'))
        $packages = $db.Flats.GetValue([EquipmentAuditFlat]::Append($id, '.OnEquip'))
        $slots = $db.Flats.GetValue([EquipmentAuditFlat]::Append($id, '.placementSlots'))
        $tags = $db.Flats.GetValue([EquipmentAuditFlat]::Append($id, '.tags'))
        $itemType = $db.Flats.GetValue([EquipmentAuditFlat]::Append($id, '.itemType'))
        $cyberwareType = $db.Flats.GetValue([EquipmentAuditFlat]::Append($id, '.cyberwareType'))
        $display = $db.Flats.GetValue([EquipmentAuditFlat]::Append($id, '.displayName'))
        $lists = @(foreach ($list in @('.slotPartList', '.slotPartListPreset')) {
            foreach ($entry in $db.Flats.GetValue([EquipmentAuditFlat]::Append($id, $list))) { Read-ListedParts ([uint64]$entry) }
        })
        $accepts = @(Get-Ids $db.Flats.GetValue([EquipmentAuditFlat]::Append($id, '.attachmentSlots'))
            Read-BlueprintSlots ([uint64]$db.Flats.GetValue([EquipmentAuditFlat]::Append($id, '.blueprint')))
            foreach ($list in $lists) { $list.slot })
        $parts = @(foreach ($list in $lists) { $list.parts })
        $row = [ordered]@{id=$id.ToString('X'); name=Resolve-Id $record.Item1; area=Resolve-Id $area
            type=Resolve-Id $itemType; cyberType=[string]$cyberwareType; class=$kind.Name
            onEquip=@(Get-Ids $packages); placement=@(Get-Ids $slots); accepts=@($accepts | Sort-Object -Unique)
            linkedParts=@($parts | Where-Object { $_ -and $_ -ne '0' } | Sort-Object -Unique)
            displayKey=[string]$display.Key; unequipBlocked=('UnequipBlocked' -in @($tags | ForEach-Object { [string]$_ }))}
        $writer.WriteLine((ConvertTo-Json -InputObject $row -Compress))
    }
} finally { $writer.Dispose() }
if ((Get-FileHash -LiteralPath $Database).Hash -ne $before) { throw 'Database changed during read.' }
"$(Split-Path -Leaf $Database) $before"
