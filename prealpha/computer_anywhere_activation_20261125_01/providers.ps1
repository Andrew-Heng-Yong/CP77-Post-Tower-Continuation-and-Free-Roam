param([switch]$Installed,[switch]$Capture)
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$repo=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$dll=Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package/YamlDotNet.dll'
[void][Reflection.Assembly]::LoadFrom($dll)
$game=(Get-Content -Raw -LiteralPath (Join-Path $repo 'prealpha/computer_net_20261125_01/installed_manifest.json') | ConvertFrom-Json).game_root
$buildName=(Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'work/selected_build.txt')).Trim()
if ($buildName -notmatch '^build_[0-9]+$') {throw 'Unknown build'}
$build=Join-Path $PSScriptRoot ('work/'+$buildName)
$entry='towercontinued\compat\computer_anywhere\h10_entry.questphase'
$body='towercontinued\compat\computer_anywhere\tablet.questphase'
$archive='archive/pc/mod/PTFR_ComputerAnywhere_Compat.archive'
$xl=$archive+'.xl'
$phase='base\quest\deceptious_quests\deceptious_quest_23.questphase'
$core='archive/pc/mod/zDeceptiousQuestCore.archive'
$comp='archive/pc/mod/ComputerAnywhere.archive'
$wheel='archive/pc/mod/#AnywhereLogic.archive'
$gameData='archive/pc/content/basegame_4_gamedata.archive'
$ep='ep1\quest\ep1.quest'
function Key([string]$path) {[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($path)}
$expected=@{
    $entry=@{}; $body=@{};
    $phase=@{$core='9153CAF5BD805321C4D1C62D8210BA5B3EF29BCF5AB3D26E42B65F9E1E7762A9';$comp='EE4A3A9B85B354D2522FC3DAF2F7E68979673482E3755F4A6AF5F06741AB71AC'};
    'base\quest\deceptious_quests\computer_anywhere.scene'=@{$comp='A8ADE79F6C419DA04969641CDA66855EE64B99450A599548D55E86BE49ED1434'};
    'base\quest\deceptious_quests\computer_anywhere_2.scene'=@{$comp='F845D3B14A7B40D4C7CE8F6F5BA9BC073ED7905C2E1E5F2295DACF8DA38CA6F2'};
    'base\comp_anywhere\comp.streamingsector'=@{$comp='4B477E60D66CD5F99FC7ED6E1B6483653CD653C182564D93DA4AFDB95E4A612E'};
    'base\anywhere_logic\anywhere_sector.streamingsector'=@{$wheel='E37C7674E35AC9905363E615CD9294C48D1BE4E899DB111835A460F0D395B507'};
    'base\quest\cyberpunk2077.questphase'=@{$gameData='78D8AFD0784575216B090F003610CA973BE9D1781BAB948C9E4DC12006D750B2'};
    $ep=@{'archive/pc/ep1/ep1_2_gamedata.archive'='A7021A4BF056C48DBDDE4C526E5C6462E7F71B5307861875000B100598048632'}
}
if ($Installed) {
    foreach ($depot in $entry,$body) {
        $expected[$depot][$archive]=(Get-FileHash -LiteralPath (Join-Path $build ('source/'+$depot))).Hash
    }
}
$keys=@{}
foreach ($depot in $expected.Keys) {$keys[(Key $depot)]=$depot}
$svc=[WolvenKit.Common.Services.HashService]::new(); $svc.Load()
$evidence=Join-Path $build 'world_and_scenes'
if ($Capture) {
    if (Test-Path -LiteralPath $evidence) {throw 'World and scene evidence already exists'}
    [void][IO.Directory]::CreateDirectory($evidence)
}
$dirs=@('archive/pc','mods','r6/cache/modded') | ForEach-Object {Join-Path $game $_} | Where-Object {Test-Path -LiteralPath $_ -PathType Container}
foreach ($dir in $dirs) {
    if ((Get-Item -LiteralPath $dir -Force).Attributes -band [IO.FileAttributes]::ReparsePoint -or
        @(Get-ChildItem -LiteralPath $dir -Recurse -Force -Attributes ReparsePoint).Count) {throw "Linked archive tree: $dir"}
}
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
            $a.Files[$k].Extract($ms); $ms.Position=0; $hash=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($ms))
            if ($Capture -and $depot -match '\.(scene|streamingsector)$') {
                $raw=Join-Path $evidence ([IO.Path]::GetFileName($depot))
                [IO.File]::WriteAllBytes($raw,$ms.ToArray())
                Export-Cr2wJson (Read-Cr2wFile $raw) ($raw+'.json')
            }
        } finally {$ms.Dispose()}
        if (!$expected[$depot].ContainsKey($name) -or $expected[$depot][$name] -cne $hash) {throw "Unexpected provider $depot at $name"}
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
            if ($parent -in $entry,$body -or $path -ceq $body -or ($path -ceq $entry -and $file.FullName -ine $targetXL)) {throw 'Competing private registration'}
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
