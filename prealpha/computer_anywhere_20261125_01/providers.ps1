# Inspect the downloaded archive members, their streaming registrations and existing providers.
$ErrorActionPreference='Stop'
$repo=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$game=(Get-Content -Raw -LiteralPath (Join-Path $repo 'prealpha/computer_net_20261125_01/installed_manifest.json') | ConvertFrom-Json).game_root
$work=Join-Path $PSScriptRoot 'work'
$payload=Join-Path $work 'payload/archive/pc/mod'
$out=Join-Path $work 'provider_scan.json'
if (Test-Path -LiteralPath $out) { throw 'Existing scan' }
$service=[WolvenKit.Common.Services.HashService]::new()
$service.Load()
function OpenArchive($p) {
    $a=$null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($p,$service,[ref]$a).ToString() -cne 'NoError') {throw "Could not open $p"}
    return $a
}
function Key($p) { [WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($p) }
function MemberHash($f) {
    $ms=[IO.MemoryStream]::new()
    try {$f.Extract($ms);$ms.Position=0;[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($ms))} finally {$ms.Dispose()}
}
$blocks=[ordered]@{'ComputerAnywhere.archive'='base\comp_anywhere\comp.streamingblock';'#AnywhereLogic.archive'='base\anywhere_logic\anywhere_sector.streamingblock'}
$search=[Collections.Generic.HashSet[uint64]]::new()
$packed=@(foreach ($name in $blocks.Keys) {
    $raw=Join-Path $payload $name
    $a=OpenArchive $raw
    $xl=((Get-Content -Raw -LiteralPath ($raw+'.xl')).Replace("`r",'')).Trim()
    if ($xl -cne ("streaming:`n  blocks:`n    - "+$blocks[$name]) -or !$a.Files.ContainsKey((Key $blocks[$name]))) {throw "Unresolved streaming block for $name"}
    foreach ($pair in $a.Files.GetEnumerator()) {
        [void]$search.Add($pair.Key)
        [ordered]@{archive=$name;key=$pair.Key.ToString();name=$pair.Value.Name;sha256=(MemberHash $pair.Value)}
    }
})
$references=@('base\anywhere_logic\anywhere_logic.inkatlas','base\quest\deceptious_quests\invisible_entity.ent','base\journal\deceptiousquestcore.streamingblock')
foreach ($reference in $references) {[void]$search.Add((Key $reference))}
$roots=@('archive/pc','mods','r6/cache/modded') | ForEach-Object {Join-Path $game $_} | Where-Object {Test-Path -LiteralPath $_ -PathType Container}
$installed=@(Get-ChildItem -LiteralPath $roots -Filter '*.archive' -File -Recurse | Sort-Object FullName -Unique)
$existing=@(foreach ($f in $installed) {
    $a=OpenArchive $f.FullName
    foreach ($key in $search) {
        if ($a.Files.ContainsKey($key)) {
            [ordered]@{archive=[IO.Path]::GetRelativePath($game,$f.FullName).Replace('\','/');key=$key.ToString();name=$a.Files[$key].Name;sha256=(MemberHash $a.Files[$key])}
        }
    }
})
$refs=@(foreach ($ref in $references) {[ordered]@{depot=$ref;key=(Key $ref).ToString()}})
$slot=Key 'base\quest\deceptious_quests\deceptious_quest_23.questphase'
$slotOwners=[ordered]@{core=(Join-Path $game 'archive/pc/mod/zDeceptiousQuestCore.archive');computer=(Join-Path $payload 'ComputerAnywhere.archive')}
foreach ($entry in $slotOwners.GetEnumerator()) {
    $arc=OpenArchive $entry.Value
    $path=Join-Path $work ($entry.Key+'_slot.questphase')
    $stream=[IO.File]::Open($path,'CreateNew','Write')
    try {$arc.Files[$slot].Extract($stream)} finally {$stream.Dispose()}
    Export-Cr2wJson (Read-Cr2wFile $path) ($path+'.json')
}
[ordered]@{installed_archives=$installed.Count;streaming_blocks=$blocks;packed=$packed;existing=$existing;refs=$refs} |
    ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $out -Encoding utf8NoBOM
"Read $($packed.Count) packed resources. Matched $($existing.Count) existing provider rows."
