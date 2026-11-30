# Inspect slot 05, both H10 waits and the original owner on the matching retained and in-ending saves.
$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$work = Join-Path $PSScriptRoot 'work'
[void][IO.Directory]::CreateDirectory($work)
$out = Join-Path $work 'saved.json'
if (Test-Path -LiteralPath $out) {throw 'Evidence already exists'}
$manifest = Get-Content -Raw -LiteralPath (Join-Path $repo 'prealpha/computer_net_20261125_01/installed_manifest.json') | ConvertFrom-Json
$facts = @('PostTowerFreeRoamActive','PTFRP0_DR13','PTFRPA2_Finished','PTFRPA2_Fault','q307_done','q307_finished','q307_2079','q307_main_game_killed','q307_ep1_killed','q307_active','q307_debug_reset','q115_point_of_no_return','PTFRH1_Ready','PTFRH1_Fault','PTFRH1_h10_Entitled','PTFRH1_h10_AccessApplied','apartment_on','interior_manager_on','q305_johnny_scene_active','deceptious_quest_05','can_do_idle','idle_anywhere_reset','PTFR_IdleAnywhere_H10Claim','deceptious_quest_23','can_do_comp','PTFR_ComputerAnywhere_H10Claim')
$readerType = [WolvenKit.RED4.Save.IO.CyberpunkSaveReader]
if ((Get-FileHash -LiteralPath $readerType.Assembly.Location).Hash -cne 'EF17F40D73F207F0F71F1F41A70A4549A19792D438F680A9BFBB4800D2EE2987') {throw 'Unknown reader'}
$convert = [WolvenKit.RED4.Save.Fact].GetMethods() | Where-Object {$_.Name -ceq 'op_Implicit' -and $_.ReturnType -eq [uint32]}
$factNames = @{}
foreach ($name in $facts) {
    $factNames[[uint32]$convert.Invoke($null,@([WolvenKit.RED4.Save.Fact]::op_Implicit($name)))] = $name
}
$journalKey = [uint32][WolvenKit.Core.Murmur3.Murmur32]::Hash('ep1/quests/main_quest/q307_before_tomorrow',[uint32]0x5EEDBA5E,[Text.Encoding]::UTF8)
$records = @(foreach ($slot in 'AutoSave-8','AutoSave-13') {
    $file = Join-Path $manifest.save_root "$slot/sav.dat"
    $bytes = [IO.File]::ReadAllBytes($file)
    $hash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
    $expected = Get-Content -Raw -LiteralPath (Join-Path $repo "prealpha/computer_net_20261125_01/work/$slot.json") | ConvertFrom-Json
    if ($hash -cne $expected.sha256) {throw "Fixture changed: $slot"}
    $stream = [IO.MemoryStream]::new($bytes,$false)
    $reader = $readerType::new($stream)
    try {
        $save = $null
        if ($reader.ReadFile([ref]$save).ToString() -cne 'NoError' -or $save.FileHeader.SaveVersion -ne 277) {throw 'Unsupported save'}
        $q = $save.Nodes | Where-Object Name -ceq 'questSystem'
        $db = $q.Children | Where-Object Name -ceq 'FactsDB'
        $index = $q.Children | Where-Object Name -ceq 'customArray'
        $ev = $q.Children | Where-Object Name -ceq 'eventManager'
        $values = [ordered]@{}
        foreach ($table in $db.Children) {
            foreach ($f in $table.Value.FactEntries) {
                $key = [uint32]$convert.Invoke($null,@($f.FactName))
                if ($factNames.ContainsKey($key)) {
                    $n = $factNames[$key]
                    if ($values.Contains($n)) {throw "Ambiguous $n"}
                    $values[$n] = [BitConverter]::ToInt32([BitConverter]::GetBytes([uint32]$f.Value),0)
                }
            }
        }
        $journal = @(foreach ($j in ($save.Nodes | Where-Object Name -ceq JournalManager).Value.Entries) {
            $b = [byte[]]$j.UnkownBytes
            if ($b.Length -ne 15) {throw 'Unknown journal record'}
            if ([BitConverter]::ToUInt32($b,0) -eq $journalKey) {[BitConverter]::ToUInt32($b,4)}
        })
        $bin = [IO.BinaryReader]::new([IO.MemoryStream]::new($bytes,$false))
        $settings = $null
        $raw = [WolvenKit.RED4.Save.Compression]::Decompress($bin,[ref]$settings)
        try {
            $raw.Position = [long]$db.Offset + $db.Size
            if ($index.Offset - $raw.Position -ne 17) {throw 'Unexpected root layout'}
            $gap = [byte[]]::new(17)
            $raw.ReadExactly($gap)
            $names = @('base\quest\cyberpunk2077.quest','ep1\quest\ep1.quest')
            if ($gap[0] -ne 2) {throw 'Unexpected quest roots'}
            for ($i=0; $i -lt 2; $i++) {
                if ([BitConverter]::ToUInt64($gap,1+8*$i) -ne [WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($names[$i])) {throw 'Unexpected root identity'}
            }
        } finally {$raw.Dispose(); $bin.Dispose()}
        $routes = @{}
        $words = $index.Value.Unknown
        for ($i=0; $i -lt $words.Count;) {
            $length = $words[$i++]
            if ($length -lt 1 -or $i+$length -gt $words.Count) {throw 'Invalid phase index'}
            $seq = [uint16[]]$words[$i..($i+$length-1)]; $i += $length
            $label = $seq -join '/'
            if ($label -notmatch '^0/2/82/3/17/154/2(/13(/103(/999(/5(/|$)|$)|$)|$)|$)') {continue}
            $h = [uint64]0x811C9DC5L
            foreach ($word in $seq) {
                $h = (($h -bxor ($word -band 255))*16777619) -band 4294967295
                $h = (($h -bxor ($word -shr 8))*16777619) -band 4294967295
            }
            if ($routes.ContainsKey([uint32]$h) -and $routes[[uint32]$h] -cne $label) {throw 'Phase hash collision'}
            $routes[[uint32]$h] = $label
        }
        $registered = @(foreach ($reg in $ev.Value.Unknown) {
            if ($reg.Unknown1 -and $routes.ContainsKey([uint32]$reg.Unknown2)) {
                [ordered]@{context=$routes[[uint32]$reg.Unknown2]; node=([uint32]$reg.Unknown3+(([uint32]$reg.Unknown4) -shl 16))}
            }
        })
        if ((Get-FileHash -LiteralPath $file).Hash -cne $hash) {throw 'Save changed while reading'}
        [ordered]@{slot=$slot;sha256=$hash;facts=$values;journal=$journal;cached_contexts=@($routes.Values | Sort-Object);registrations=$registered}
    } finally {$reader.Dispose(); $stream.Dispose()}
})
$records | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $out -Encoding utf8NoBOM
foreach ($row in $records) {Write-Output ($row.slot+' '+($row.facts | ConvertTo-Json -Compress)+' journal '+($row.journal -join ','))}
