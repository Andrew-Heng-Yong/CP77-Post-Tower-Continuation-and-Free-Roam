param([switch]$Installed)
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$repo=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
[void][Reflection.Assembly]::LoadFrom((Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package/YamlDotNet.dll'))
$game=(Get-Content -Raw -LiteralPath (Join-Path $repo 'prealpha/computer_net_20261125_01/installed_manifest.json') | ConvertFrom-Json).game_root
$buildName=(Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'work/selected_h10.txt')).Trim()
if ($buildName -notmatch '^h10_[0-9]+$') {throw 'Unexpected build'}
$build=Join-Path $PSScriptRoot ('work/'+$buildName)
$entry='towercontinued\compat\idle_anywhere\h10_entry.questphase'
$archive='archive/pc/mod/PTFR_IdleAnywhere_Compat.archive'
$xl=$archive+'.xl'
$phase='base\quest\deceptious_quests\deceptious_quest_05.questphase'
$core='archive/pc/mod/zDeceptiousQuestCore.archive'
$idle='archive/pc/mod/IdleAnywhere.archive'
$wheel='archive/pc/mod/#AnywhereLogic.archive'
$expansion='archive/pc/ep1/ep1_2_gamedata.archive'
$ep='ep1\quest\ep1.quest'
function Key([string]$path) {[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($path)}
$expected=@{
    $entry=@{};
    $phase=@{$core='1FBD28057733D76C26B14F922CBDD57F9E128D3DFCF3FFEAFD6CF8DA3434ED67';$idle='5B4119B9A2A4F43F777BB1477803960F5BB5B868999C9435F3CAC2AF533CFBC5'};
    'base\quest\deceptious_quests\idle_anywhere.scene'=@{$idle='69238A9040D9FF3626A7102A267E3F91C1EE745053B4C12B7CD0A4C8DFD526E5'};
    'base\quest\deceptious_quests\idle_anywhere_2.scene'=@{$idle='073502AD7417FB8859EB2D50681EC0A9ECCAD356EE9738E8D1020911067F464E'};
    'base\idleanywhere\idleanywhere.streamingsector'=@{$idle='815AC14C4962754C0620BC3C71A809D2960910E8D1850929161072C1DE4F2262'};
    'base\anywhere_logic\anywhere_sector.streamingsector'=@{$wheel='E37C7674E35AC9905363E615CD9294C48D1BE4E899DB111835A460F0D395B507'};
    'base\quest\minor_quests\mq000\mq000.questphase'=@{$core='E3F89E2A5A8217DCBE27D808A62CE4473E0FF667D4EE91379DFC5057BAF7CC44'; 'archive/pc/content/basegame_4_gamedata.archive'='37F9722F331032B7D625D80C15EFF84F195593D13A8693A7E81501BD8442878E'};
    'base\quest\cyberpunk2077.questphase'=@{'archive/pc/content/basegame_4_gamedata.archive'='78D8AFD0784575216B090F003610CA973BE9D1781BAB948C9E4DC12006D750B2'};
    $ep=@{$expansion='A7021A4BF056C48DBDDE4C526E5C6462E7F71B5307861875000B100598048632'};
}
if ($Installed) {$expected[$entry][$archive]=(Get-FileHash -LiteralPath (Join-Path $build ('source/'+$entry))).Hash}
$keys=@{}
foreach ($depot in $expected.Keys) {$keys[(Key $depot)]=$depot}
$svc=[WolvenKit.Common.Services.HashService]::new()
$svc.Load()
$dirs=@('archive/pc','mods','r6/cache/modded') | ForEach-Object {Join-Path $game $_} | Where-Object {Test-Path -LiteralPath $_ -PathType Container}
foreach ($dir in $dirs) {
    if ((Get-Item -LiteralPath $dir -Force).Attributes -band [IO.FileAttributes]::ReparsePoint -or
        @(Get-ChildItem -LiteralPath $dir -Recurse -Force -Attributes ReparsePoint).Count) {throw "Linked archive tree: $dir"}
}
# A custom archive list can change which author phase wins over Quest Core's empty slot.
if (Test-Path -LiteralPath (Join-Path $game 'archive/pc/mod/modlist.txt')) {throw 'Recheck archive priority with the custom modlist'}
$arcs=@(Get-ChildItem -LiteralPath $dirs -Recurse -File -Filter '*.archive' | Sort-Object FullName -Unique)
$matchesFound=0
foreach ($f in $arcs) {
    $name=[IO.Path]::GetRelativePath($game,$f.FullName).Replace('\','/')
    $a=$null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($f.FullName,$svc,[ref]$a).ToString() -cne 'NoError') {throw $name}
    foreach ($k in $keys.Keys) {
        if (!$a.Files.ContainsKey($k)) {continue}
        $depot=$keys[$k]; $ms=[IO.MemoryStream]::new()
        try {
            $a.Files[$k].Extract($ms); $ms.Position=0
            $digest=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($ms))
        } finally {$ms.Dispose()}
        if (!$expected[$depot].ContainsKey($name) -or $expected[$depot][$name] -cne $digest) {throw "Unexpected provider $depot at $name ($digest)"}
        $matchesFound++
    }
}
if ($matchesFound -ne (($expected.Values | ForEach-Object {$_.Count} | Measure-Object -Sum).Sum)) {throw 'Missing provider'}
function Field($node,[string]$fieldName) {
    if ($node -is [YamlDotNet.RepresentationModel.YamlMappingNode]) {
        $key=[YamlDotNet.RepresentationModel.YamlScalarNode]::new($fieldName)
        if ($node.Children.ContainsKey($key)) {return ,$node.Children[$key]}
    }
    return $null
}
function PhaseId([string]$depot) {
    $crc=65535
    foreach ($b in [Text.Encoding]::UTF8.GetBytes($depot+':1')) {
        $crc=$crc -bxor ([int]$b -shl 8)
        for ($i=0;$i -lt 8;$i++) {
            $crc=if ($crc -band 32768) {(($crc -shl 1) -bxor 4129) -band 65535} else {($crc -shl 1) -band 65535}
        }
    }
    return $crc
}
$ids=@{}
$native=Get-Content -Raw -LiteralPath (Join-Path $build 'review/expansion.quest.json') | ConvertFrom-Json
foreach ($node in $native.Data.RootChunk.graph.Data.nodes) {$ids[[int]$node.Data.id]='native'}
$nativeCount=$ids.Count
$yamls=@(Get-ChildItem -LiteralPath $dirs -Recurse -File -Filter '*.xl' | Sort-Object FullName -Unique)
$liveXL=Join-Path $game $xl
$targetXL=if ($Installed) {$liveXL} else {Join-Path $build ('payload/'+$xl)}
if (!$Installed) {
    if (Test-Path -LiteralPath $liveXL) {throw 'Registration path already occupied'}
    $yamls+=Get-Item -LiteralPath $targetXL
}
$registered=0
foreach ($file in $yamls) {
    $yaml=[YamlDotNet.RepresentationModel.YamlStream]::new()
    $reader=[IO.StreamReader]::new($file.FullName)
    try {$yaml.Load($reader)} finally {$reader.Dispose()}
    foreach ($doc in $yaml.Documents) {
        $list=Field (Field $doc.RootNode 'quest') 'phases'
        if ($null -eq $list) {continue}
        foreach ($item in $list.Children) {
            $parent=(Field $item 'parent').Value; $path=(Field $item 'path').Value
            if ($parent -in $entry,$phase -or ($path -ceq $entry -and $file.FullName -ine $targetXL)) {throw 'Competing private registration'}
            if ($parent -cne $ep) {continue}
            $inputMap=Field $item 'input'; $nodes=Field $inputMap 'node'
            if ($null -eq $nodes -or $nodes.Children.Count -ne 1 -or $nodes.Children[0].Value -cne '1' -or (Field $inputMap 'socket').Value -cne 'Out') {throw "Unsupported EP1 input: $path"}
            $id=PhaseId $path
            if ($ids.ContainsKey($id)) {throw "Duplicate phase node $id for $path and $($ids[$id])"}
            $ids[$id]=$path
            if ($path -ceq $entry) {
                if ($item.Children.Count -ne 3) {throw 'Extra registration properties'}
                $registered++
            }
        }
    }
}
if ($registered -ne 1) {throw 'Expected one bridge registration'}
[ordered]@{archives=$arcs.Count;member_matches=$matchesFound;xl_files_including_patch=$yamls.Count;native_ids=$nativeCount;ep1_registrations=$ids.Count-$nativeCount;bridge_id=(PhaseId $entry)} | ConvertTo-Json -Compress
