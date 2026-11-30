param([ValidateSet('AutoSave-8','AutoSave-10','AutoSave-13')][string]$Slot='AutoSave-8')
$ErrorActionPreference='Stop'
$repo=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$manifest=Get-Content -Raw -LiteralPath (Join-Path $repo 'prealpha/voodoo_entry_20261124_01/installed_manifest.json') | ConvertFrom-Json
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$out=Join-Path $PSScriptRoot "work/$Slot.json"
if (Test-Path -LiteralPath $out) {throw 'Fresh output required'}
$body=Join-Path $manifest.save_root "$Slot/sav.dat"
$data=[IO.File]::ReadAllBytes($body)
$sha=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($data))
$readerType=[WolvenKit.RED4.Save.IO.CyberpunkSaveReader]
if ((Get-FileHash -LiteralPath $readerType.Assembly.Location).Hash -cne 'EF17F40D73F207F0F71F1F41A70A4549A19792D438F680A9BFBB4800D2EE2987') {throw 'Unexpected save reader'}
$stream=[IO.MemoryStream]::new($data,$false)
$reader=$readerType::new($stream)
try {
    $save=$null
    if ($reader.ReadFile([ref]$save).ToString() -cne 'NoError' -or $save.FileHeader.SaveVersion -ne 277) {throw 'Unreadable save'}
    $quest=$save.Nodes | Where-Object Name -ceq questSystem
    $db=$quest.Children | Where-Object Name -ceq FactsDB
    $convert=[WolvenKit.RED4.Save.Fact].GetMethods() | Where-Object {$_.Name -ceq 'op_Implicit' -and $_.ReturnType -eq [uint32]}
    $factKeys=@{}
    foreach ($name in 'PostTowerFreeRoamActive','PTFRP0_DR13','PTFRPA2_Finished','PTFRPA2_Fault','q307_done','q307_finished','q307_2079','q307_active','q307_main_game_killed','q307_ep1_killed','q307_nc_inquirer_accessed','q115_point_of_no_return','q307_debug_reset','q305_johnny_scene_active') {
        $factKeys[[uint32]$convert.Invoke($null,@([WolvenKit.RED4.Save.Fact]::op_Implicit($name)))]=$name
    }
    $facts=[ordered]@{}
    foreach ($f in $db.Children[0].Value.FactEntries) {
        $key=[uint32]$convert.Invoke($null,@($f.FactName))
        if ($factKeys.ContainsKey($key)) {$facts[$factKeys[$key]]=[uint32]$f.Value}
    }
    $paths=[IO.File]::ReadAllLines((Join-Path $PSScriptRoot 'work/journal_paths.txt'))
    $hashes=@{}
    foreach ($p in $paths) {
        $key=[uint32][WolvenKit.Core.Murmur3.Murmur32]::Hash($p,[uint32]0x5EEDBA5E,[Text.Encoding]::UTF8)
        if ($hashes.ContainsKey($key)) { throw 'Query path collision' }
        $hashes[$key]=$p
    }
    $states=[ordered]@{}
    foreach ($e in ($save.Nodes | Where-Object Name -ceq JournalManager).Value.Entries) {
        $raw=[byte[]]$e.UnkownBytes
        if ($raw.Length -ne 15) {throw 'Unknown journal record'}
        $key=[BitConverter]::ToUInt32($raw,0)
        if ($hashes.ContainsKey($key)) {
            $p=$hashes[$key]
            if (!$states.Contains($p)) {$states[$p]=@()}
            $states[$p]+=[BitConverter]::ToUInt32($raw,4)
        }
    }
    if ((Get-FileHash -LiteralPath $body).Hash -cne $sha) {throw 'Save changed during read'}
    [ordered]@{slot=$Slot;sha256=$sha;facts=$facts;journal=$states;queried_paths=$paths.Count;save_writes=0} |
        ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $out -Encoding utf8NoBOM
    "Read $Slot, $($states.Count) saved browser entries."
} finally {$reader.Dispose();$stream.Dispose()}
