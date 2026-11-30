# Read the saved MQ040 owner, first journal records and private scene from pinned saves.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ws = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$readerType = [WolvenKit.RED4.Save.IO.CyberpunkSaveReader]
if ((Get-FileHash $readerType.Assembly.Location).Hash -cne 'EF17F40D73F207F0F71F1F41A70A4549A19792D438F680A9BFBB4800D2EE2987') {throw 'Save reader drift'}
$base = Get-Content -LiteralPath (Join-Path $ws 'prealpha/ncart_paradise_install_20261118_01/installed_manifest.json') -Raw | ConvertFrom-Json
$pins = [ordered]@{
    'ManualSave-31'='2E0F3C99AF3E98601CFC6363BBC068635D0C50ABB32F8E81B2A57B056B02F43D'
    'ManualSave-32'='B5698BC909DD2CDDF34BA39E0DDE26E4480DD1769F9B4EE626717D8DBD2A622F'
    'AutoSave-12'='F12C7A89AA5D306425F22FC11AC67709D6E9BC84A2E1AB45BFB67F8DB8421AED'
    'AutoSave-13'='120102C7B9A22C5D28814A02EA0338888939DDDE21680237195382F7BA28312A'
    'AutoSave-2'='057899E162D9661489E07172906E4B37DAD2AE20CE6C88B518E5D7ECBE1A6563'
    'AutoSave-0'='E92D3861B316A94C8E436774CD6CF70EF9BE7875AB6FB43B920F683C056F8618'
    'AutoSave-1'='31464A87111FB1AC96D23EF32E5781A2C1C844A1843283915C5FE95C059D75CB'
}
$out = Join-Path $PSScriptRoot 'work/save_fixtures.json'
if (Test-Path -LiteralPath $out) {throw 'Fresh fixture output required'}
$cast = [WolvenKit.RED4.Save.Fact].GetMethods() | Where-Object {$_.Name -ceq 'op_Implicit' -and $_.ReturnType -eq [uint32]} | Select-Object -First 1
$facts = @{}
$tag = 'PTFRS29_mq040_biosculpt_'
foreach ($name in @('PostTowerFreeRoamActive','mq040_active','mq040_done','mq040_gangers_scene_done','mq040_mission_info') + @('Issued','Entered','Fault','Finished' | ForEach-Object {$tag+$_})) {
    $id = [uint32]$cast.Invoke($null,[object[]]@([WolvenKit.RED4.Save.Fact]::op_Implicit([string]$name)))
    $facts.Add($id,$name)
}
$root = 'quests/minor_quest/mq040_biosculpt'
$journal = @{}
foreach ($path in @($root,($root+'/mq040_biosculpt/01_bar_encounter'),($root+'/mq040_biosculpt/01a_intervene_decide'),'points_of_interest/minor_quests/mq040_biosculpt')) {
    $key = [WolvenKit.Core.Murmur3.Murmur32]::Hash($path,[uint32]0x5EEDBA5E,[Text.Encoding]::UTF8)
    $journal.Add($key,$path)
}
$sceneKey = [Convert]::ToHexString([BitConverter]::GetBytes([uint64]12303628860000932547))
$result = @(foreach ($slot in $pins.Keys) {
    $path = Join-Path $base.save_root "$slot/sav.dat"
    $bytes = [IO.File]::ReadAllBytes($path)
    $digest = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
    if ($digest -cne $pins[$slot]) {throw "Fixture rotated: $slot"}
    $stream = [IO.MemoryStream]::new($bytes,$false)
    $reader = $readerType::new($stream)
    try {
        $save = $null
        if ($reader.ReadFile([ref]$save).ToString() -cne 'NoError' -or $save.FileHeader.SaveVersion -ne 277) {throw 'Unexpected save schema'}
        $q = @($save.Nodes | Where-Object Name -ceq 'questSystem')[0]
        $f = @{}; $j = @{}
        $db = @($q.Children | Where-Object Name -ceq 'FactsDB')[0]
        foreach ($v in $db.Children[0].Value.FactEntries) {
            $id = [uint32]$cast.Invoke($null,[object[]]@($v.FactName))
            if ($facts.ContainsKey($id)) {$f[$facts[$id]] = [uint32]$v.Value}
        }
        foreach ($v in @($save.Nodes | Where-Object Name -ceq 'JournalManager')[0].Value.Entries) {
            $b = $v.UnkownBytes
            if ($b.Length -ne 15) {throw 'Journal record width changed'}
            $id = [BitConverter]::ToUInt32($b,0)
            if ($journal.ContainsKey($id)) {$j[$journal[$id]] = [BitConverter]::ToUInt32($b,4)}
        }
        $paths = @{}
        $index = @($q.Children | Where-Object Name -ceq 'customArray')[0].Value.Unknown
        for ($i=0; $i -lt $index.Count;) {
            $len = $index[$i++]
            if ($len -lt 1 -or $i+$len -gt $index.Count) {throw 'Invalid native phase index'}
            $route = [uint16[]]$index[$i..($i+$len-1)]
            $i += $len
            if ($route[0] -ne 1 -or $len -lt 2 -or $route[1] -ne 57875) {continue}
            $key = [uint64]0x01800013
            foreach ($word in $route) {
                $key = (($key -bxor ($word -band 255))*16777619) -band 4294967295
                $key = (($key -bxor ($word -shr 8))*16777619) -band 4294967295
            }
            $paths.Add([uint32]$key,($route -join '/'))
        }
        $handlers = @(foreach ($v in @($q.Children | Where-Object Name -ceq 'eventManager')[0].Value.Unknown) {
            if ($v.Unknown1 -and $v.Unknown3 -ne 65535 -and $paths.ContainsKey([uint32]$v.Unknown2)) {
                $paths[[uint32]$v.Unknown2]+':'+$v.Unknown3
            }
        })
        $sys = @($save.Nodes | Where-Object Name -ceq 'SceneSystem')[0]
        $instance = @($sys.Children | Where-Object Name -ceq 'instances')[0].Value.HeaderBlob
        $sceneCount = [regex]::Matches([Convert]::ToHexString($instance),$sceneKey).Count
        if ((Get-FileHash -LiteralPath $path).Hash -cne $digest) {throw "Save changed during read: $slot"}
        @{slot=$slot;sha256=$digest;facts=$f;journal=$j;handlers=$handlers;private_bar_scene_records=$sceneCount}
    } finally {$reader.Dispose();$stream.Dispose()}
})
[void][IO.Directory]::CreateDirectory((Split-Path $out -Parent))
@{saves=$result;save_writes=0} | ConvertTo-Json -Depth 7 | Set-Content -LiteralPath $out -Encoding utf8NoBOM
Write-Output "Read $($result.Count) pinned saves."
