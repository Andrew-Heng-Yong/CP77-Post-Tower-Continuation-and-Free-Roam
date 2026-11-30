# Read the installed archive set with the packaged bridges substituted at their normal paths.
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$repo=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
[void][Reflection.Assembly]::LoadFrom((Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package/YamlDotNet.dll'))
$game=(Get-Content -Raw -LiteralPath (Join-Path $repo 'prealpha/computer_net_20261125_01/installed_manifest.json') | ConvertFrom-Json).game_root
$work=Join-Path $PSScriptRoot 'work'
$build=Join-Path $work ((Get-Content -Raw -LiteralPath (Join-Path $work 'selected.txt')).Trim())
$out=Join-Path $build 'provider_readback'
if (Test-Path -LiteralPath $out) {throw 'Existing provider readback'}
[void][IO.Directory]::CreateDirectory($out)
$base='archive/pc/mod/'
$ca=$base+'ComputerAnywhere.archive'
$ia=$base+'IdleAnywhere.archive'
$wheel=$base+'#AnywhereLogic.archive'
$dqc=$base+'zDeceptiousQuestCore.archive'
$ptComputer=$base+'PTFR_ComputerAnywhere_Compat.archive'
$ptIdle=$base+'PTFR_IdleAnywhere_Compat.archive'
$ep='ep1\quest\ep1.quest'
$computer='towercontinued\compat\computer_anywhere\h10_entry.questphase'
$idle='towercontinued\compat\idle_anywhere\h10_entry.questphase'
$private='towercontinued\compat\computer_anywhere\tablet.questphase'
$slot='base\quest\deceptious_quests\deceptious_quest_23.questphase'
$slot5='base\quest\deceptious_quests\deceptious_quest_05.questphase'
$expected=@{
    $computer=@{$ptComputer=(Get-FileHash -LiteralPath (Join-Path $build 'review/ComputerAnywhere.questphase')).Hash};
    $idle=@{$ptIdle=(Get-FileHash -LiteralPath (Join-Path $build 'review/IdleAnywhere.questphase')).Hash};
    $private=@{};
    $ep=@{'archive/pc/ep1/ep1_2_gamedata.archive'='A7021A4BF056C48DBDDE4C526E5C6462E7F71B5307861875000B100598048632'};
    $slot=@{$dqc='9153CAF5BD805321C4D1C62D8210BA5B3EF29BCF5AB3D26E42B65F9E1E7762A9';$ca='EE4A3A9B85B354D2522FC3DAF2F7E68979673482E3755F4A6AF5F06741AB71AC'};
    $slot5=@{$dqc='1FBD28057733D76C26B14F922CBDD57F9E128D3DFCF3FFEAFD6CF8DA3434ED67';$ia='5B4119B9A2A4F43F777BB1477803960F5BB5B868999C9435F3CAC2AF533CFBC5'};
    'base\comp_anywhere\comp.streamingsector'=@{$ca='4B477E60D66CD5F99FC7ED6E1B6483653CD653C182564D93DA4AFDB95E4A612E'};
    'base\idleanywhere\idleanywhere.streamingsector'=@{$ia='815AC14C4962754C0620BC3C71A809D2960910E8D1850929161072C1DE4F2262'};
    'base\anywhere_logic\anywhere_sector.streamingsector'=@{$wheel='E37C7674E35AC9905363E615CD9294C48D1BE4E899DB111835A460F0D395B507'};
    'base\journal\deceptiousquestcore.streamingsector'=@{$dqc=(Get-FileHash -LiteralPath (Join-Path $repo 'build/computer_anywhere_compat_20261125_01/deceptiousquestcore.streamingsector')).Hash};
    'base\quest\deceptious_quests\computer_anywhere.scene'=@{$ca='A8ADE79F6C419DA04969641CDA66855EE64B99450A599548D55E86BE49ED1434'};
    'base\quest\deceptious_quests\computer_anywhere_2.scene'=@{$ca='F845D3B14A7B40D4C7CE8F6F5BA9BC073ED7905C2E1E5F2295DACF8DA38CA6F2'};
    'base\quest\deceptious_quests\idle_anywhere.scene'=@{$ia='69238A9040D9FF3626A7102A267E3F91C1EE745053B4C12B7CD0A4C8DFD526E5'};
    'base\quest\deceptious_quests\idle_anywhere_2.scene'=@{$ia='073502AD7417FB8859EB2D50681EC0A9ECCAD356EE9738E8D1020911067F464E'}
}
$svc=[WolvenKit.Common.Services.HashService]::new()
$svc.Load()
function Key([string]$p) {[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($p)}
function Field($node,[string]$name) {
    if ($node -is [YamlDotNet.RepresentationModel.YamlMappingNode]) {
        $key=[YamlDotNet.RepresentationModel.YamlScalarNode]::new($name)
        if ($node.Children.ContainsKey($key)) {return ,$node.Children[$key]}
    }
    return $null
}
$keys=@{}
foreach ($depot in $expected.Keys) {$keys[(Key $depot)]=$depot}
$roots=@('archive/pc','mods','r6/cache/modded') | ForEach-Object {Join-Path $game $_} | Where-Object {Test-Path -LiteralPath $_ -PathType Container}
foreach ($root in $roots) {
    if ((Get-Item -LiteralPath $root -Force).Attributes -band [IO.FileAttributes]::ReparsePoint -or
        @(Get-ChildItem -LiteralPath $root -Recurse -Force -Attributes ReparsePoint).Count) {throw "Linked archive root $root"}
}
if (Test-Path -LiteralPath (Join-Path $game ($base+'modlist.txt'))) {throw 'Review the custom archive order'}
$arcs=@(Get-ChildItem -LiteralPath $roots -Recurse -File -Filter '*.archive' | Sort-Object FullName -Unique)
$matchesFound=@(foreach ($f in $arcs) {
    $owner=[IO.Path]::GetRelativePath($game,$f.FullName).Replace('\','/')
    $src=if ($owner -in $ptComputer,$ptIdle) {Join-Path $build ('payload/'+$owner)} else {$f.FullName}
    $a=$null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($src,$svc,[ref]$a).ToString() -cne 'NoError') {throw "Cannot read $src"}
    foreach ($k in $keys.Keys) {
        if (!$a.Files.ContainsKey($k)) {continue}
        $depot=$keys[$k]; $ms=[IO.MemoryStream]::new()
        try {$a.Files[$k].Extract($ms);$bytes=$ms.ToArray()} finally {$ms.Dispose()}
        $hash=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
        if (!$expected[$depot].ContainsKey($owner) -or $expected[$depot][$owner] -cne $hash) {throw "Unexpected resource $depot at $owner"}
        if ($depot -ceq $ep -or $depot -like '*.streamingsector' -or ($depot -ceq $slot -and $owner -ceq $ca)) {
            $raw=Join-Path $out ([IO.Path]::GetFileName($depot))
            [IO.File]::WriteAllBytes($raw,$bytes)
            $doc=Read-Cr2wFile $raw
            Export-Cr2wJson $doc ($raw+'.json')
            if ($depot -ceq $slot) {
                if ($doc.RootChunk.PhasePrefabs.Count -ne 1 -or $doc.RootChunk.PhasePrefabs[0].PrefabNodeRef.ToString() -cne '#loc_arasaka_tower') {throw 'Different optional computer graph'}
                $doc.RootChunk.PhasePrefabs.RemoveAt(0)
                $filtered=Join-Path $out 'projected_tablet.questphase'
                Write-Cr2wFile $doc $filtered
                Export-Cr2wJson (Read-Cr2wFile $filtered) ($filtered+'.json')
            }
        }
        [ordered]@{depot=$depot;owner=$owner;sha256=$hash}
    }
})
if ($matchesFound.Count -ne (($expected.Values | ForEach-Object {$_.Count} | Measure-Object -Sum).Sum)) {throw 'Missing resource providers'}
$yamls=@(Get-ChildItem -LiteralPath $roots -Recurse -File -Filter '*.xl' | Sort-Object FullName -Unique)
$entries=@(foreach ($f in $yamls) {
    $owner=[IO.Path]::GetRelativePath($game,$f.FullName).Replace('\','/')
    $src=if ($owner -in ($ptComputer+'.xl'),($ptIdle+'.xl')) {Join-Path $build ('payload/'+$owner)} else {$f.FullName}
    $raw=[IO.File]::ReadAllText($src)
    if ($owner -notin ($ptComputer+'.xl'),($ptIdle+'.xl') -and ($raw.Contains($private) -or $raw.Contains($computer) -or $raw.Contains($idle))) {throw "Another registration uses a private path: $owner"}
    $reader=[IO.StringReader]::new($raw)
    $yaml=[YamlDotNet.RepresentationModel.YamlStream]::new()
    try {$yaml.Load($reader)} finally {$reader.Dispose()}
    foreach ($doc in $yaml.Documents) {
        if ($owner -ceq ($ptComputer+'.xl')) {
            $copies=Field (Field $doc.RootNode 'resource') 'copy'
            $aliases=Field $copies $slot
            if ($copies.Children.Count -ne 1 -or $aliases.Children.Count -ne 1 -or $aliases.Children[0].Value -cne $private) {throw 'Unexpected runtime copy'}
        }
        $list=Field (Field $doc.RootNode 'quest') 'phases'
        if ($null -eq $list) {continue}
        foreach ($item in $list.Children) {
            if ((Field $item 'parent').Value -cne $ep) {continue}
            $inputMap=Field $item 'input'
            $ns=Field $inputMap 'node'
            if ($null -eq $ns -or $ns.Children.Count -ne 1 -or $ns.Children[0].Value -cne '1' -or (Field $inputMap 'socket').Value -cne 'Out') {throw "Unsupported input at $owner"}
            [ordered]@{depot=(Field $item 'path').Value;owner=$owner}
        }
    }
})
$proof=[ordered]@{archives=$arcs.Count;xl_files=$yamls.Count;members=$matchesFound;entries=$entries;alias_source=$slot;alias_target=$private}
$proof | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath (Join-Path $out 'inventory.json') -Encoding utf8NoBOM
Write-Output "Read $($arcs.Count) archive indexes and $($yamls.Count) ArchiveXL configurations."
