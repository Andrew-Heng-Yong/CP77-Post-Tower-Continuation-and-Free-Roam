Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
$ws=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$rt=[WolvenKit.RED4.Save.IO.CyberpunkSaveReader]
if((Get-FileHash $rt.Assembly.Location).Hash -cne 'EF17F40D73F207F0F71F1F41A70A4549A19792D438F680A9BFBB4800D2EE2987'){throw 'Unexpected save reader'}
$diag=Join-Path $ws 'diagnostics/nomad_camp_20261123_01'
$fixtures=Get-Content -Raw -LiteralPath (Join-Path $diag 'saved_01.json')|ConvertFrom-Json
$names='PostTowerFreeRoamActive','PTFRPA2_Finished','PTFRPA2_Fault','q307_done','q307_finished','q307_2079','q307_main_game_killed','q307_ep1_killed','q307_active','q307_debug_reset','q115_point_of_no_return','PTFRNomadCamp_Issued','sq027_done','sq027_camp_moved','nomad_camp_02_active_default','nomad_camp_01_active_default','sq027_camp_abandoned','nomad_camp_01_active_combat','bls_ina_se1_gunsmith_01_default_on','bls_ina_se1_ripperdoc_01_default_on'
$method=[WolvenKit.RED4.Save.Fact].GetMethods() | Where-Object {$_.Name -ceq 'op_Implicit' -and $_.ReturnType -eq [uint32]}
$keys=@{}
foreach($n in $names){$keys.Add([uint32]$method.Invoke($null,@([WolvenKit.RED4.Save.Fact]::op_Implicit($n))),$n)}
$journalPath='ep1/quests/main_quest/q307_before_tomorrow'
$jkey=[WolvenKit.Core.Murmur3.Murmur32]::Hash($journalPath,[uint32]0x5EEDBA5E,[Text.Encoding]::UTF8)
$saveRoot=(Get-Content -LiteralPath (Join-Path $ws 'prealpha/tower_startup_recap_20261119_01/installed_manifest.json') -Raw|ConvertFrom-Json).save_root
$out=Join-Path $PSScriptRoot 'work/save_checks.json'
if(Test-Path -LiteralPath $out){throw 'Occupied save evidence'}
function One($values,$name){$matches=@($values|Where-Object Name -ceq $name);if($matches.Count -ne 1){throw "Expected one $name"};$matches[0]}
$result=@(foreach($s in $fixtures){
    $path=Join-Path $saveRoot ($s.slot+'/sav.dat')
    $bytes=[IO.File]::ReadAllBytes($path)
    if([Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes)) -cne $s.sha256){throw "Fixture changed: $($s.slot)"}
    $stream=[IO.MemoryStream]::new($bytes,$false);$r=$rt::new($stream)
    try{
        $save=$null
        if($r.ReadFile([ref]$save).ToString() -cne 'NoError' -or $save.FileHeader.SaveVersion -ne 277){throw 'Unexpected save schema'}
        $q=One $save.Nodes 'questSystem'
        $values=[ordered]@{}
        foreach($n in $names){$values[$n]=@()}
        foreach($table in (One $q.Children 'FactsDB').Children){
            foreach($v in $table.Value.FactEntries){
                $i=[uint32]$method.Invoke($null,@($v.FactName))
                if($keys.ContainsKey($i)){$values[$keys[$i]]+=@([uint32]$v.Value)}
            }
        }
        $journal=@(foreach($v in (One $save.Nodes 'JournalManager').Value.Entries){
            $b=$v.UnkownBytes
            if($b.Length -ne 15){throw 'Unknown journal schema'}
            if([BitConverter]::ToUInt32($b,0) -eq $jkey){[BitConverter]::ToUInt32($b,4)}
        })
        $index=(One $q.Children 'customArray').Value.Unknown;$contexts=0
        for($i=0;$i -lt $index.Count;){
            $len=$index[$i++]
            if($len -lt 1 -or $i+$len -gt $index.Count){throw 'Invalid saved graph index'}
            if($len -ge 2 -and $index[$i] -eq 1 -and $index[$i+1] -eq 4842){$contexts++}
            $i+=$len
        }
        if((Get-FileHash -LiteralPath $path).Hash -cne $s.sha256){throw 'Save changed during read'}
        [ordered]@{slot=$s.slot;sha256=$s.sha256;facts=$values;tower_journal=$journal;existing_private_contexts=$contexts}
    }finally{$r.Dispose();$stream.Dispose()}
})
ConvertTo-Json -InputObject $result -Depth 6|Set-Content -LiteralPath $out -Encoding utf8NoBOM
foreach($r in $result){"$($r.slot): Tower journal $($r.tower_journal -join ','), private contexts $($r.existing_private_contexts)"}
