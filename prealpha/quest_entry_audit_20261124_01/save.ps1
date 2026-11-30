# Project the journal roots and named saved facts. All writes go to this audit.
$ErrorActionPreference='Stop'
$repo=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$manifest=Get-Content -Raw (Join-Path $repo 'prealpha/kerry_front_door_20261124_01/installed_manifest.json') | ConvertFrom-Json
$policy=Get-Content -Raw (Join-Path $repo 'research/gig_restoration/lore_whitelists_v6_3_prophet_exclusion.json') | ConvertFrom-Json
$path=Join-Path $manifest.save_root 'AutoSave-10/sav.dat'
$out=Join-Path $PSScriptRoot 'save.json'
if (Test-Path -LiteralPath $out) { throw 'Existing snapshot' }
$w=Join-Path $PSScriptRoot 'work'; [void][IO.Directory]::CreateDirectory($w)
$bytes=[IO.File]::ReadAllBytes($path)
$hash=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
$readerType=[WolvenKit.RED4.Save.IO.CyberpunkSaveReader]
$readerHash=(Get-FileHash -LiteralPath $readerType.Assembly.Location).Hash
if ($readerHash -cne 'EF17F40D73F207F0F71F1F41A70A4549A19792D438F680A9BFBB4800D2EE2987') {throw 'Save reader changed'}
$stream=[IO.MemoryStream]::new($bytes,$false)
$reader=$readerType::new($stream)
try {
    $save=$null
    if ($reader.ReadFile([ref]$save).ToString() -cne 'NoError' -or $save.FileHeader.SaveVersion -ne 277) {throw 'Unreadable save'}
    $quest=($save.Nodes | Where-Object Name -ceq 'questSystem')
    $db=($quest.Children | Where-Object Name -ceq 'FactsDB')
    $fn=[WolvenKit.RED4.Save.Fact].GetMethods() | Where-Object {$_.Name -ceq 'op_Implicit' -and $_.ReturnType -eq [uint32]}
    $facts=@{}
    foreach ($f in $db.Children[0].Value.FactEntries) {
        $key=[string][uint32]$fn.Invoke($null,@($f.FactName))
        if ($facts.ContainsKey($key)) {throw 'Duplicate fact'}
        $facts[$key]=[BitConverter]::ToInt32([BitConverter]::GetBytes([uint32]$f.Value),0)
    }
    $map=@{}
    foreach ($entry in ($save.Nodes | Where-Object Name -ceq 'JournalManager').Value.Entries) {
        $raw=[byte[]]$entry.UnkownBytes
        if ($raw.Length -ne 15) { throw 'Unknown journal framing' }
        $key=[string][BitConverter]::ToUInt32($raw,0)
        $map[$key]=@($map[$key] | Where-Object { $null -ne $_ })+@([BitConverter]::ToUInt32($raw,4))
    }
    $rows=@(foreach ($r in $policy.decision_registry) {
        $key=[string][WolvenKit.Core.Murmur3.Murmur32]::Hash([string]$r.journal_path,[uint32]0x5EEDBA5E,[Text.Encoding]::UTF8)
        [ordered]@{id=$r.id;journal_path=$r.journal_path;decision=$r.decision;serialized_states=$map[$key]}
    })
    $names=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'work/fact_names.txt')
    $named=[ordered]@{}
    foreach ($n in $names) {
        $key=[string][uint32]$fn.Invoke($null,@([WolvenKit.RED4.Save.Fact]::op_Implicit($n)))
        if ($facts.ContainsKey($key)) {$named[$n]=$facts[$key]}
    }
    $words=($quest.Children | Where-Object Name -ceq 'customArray').Value.Unknown
    $routes=@{}
    for ($at=0; $at -lt $words.Count;) {
        $len=[int]$words[$at++]; if ($len -lt 1 -or $len -gt $words.Count-$at) { throw 'Invalid path length' }
        $a=[uint16[]]$words[$at..($at+$len-1)]; $at += $len
        $num=if ($a[0] -eq 0) {[uint64]2166136261} elseif ($a[0] -eq 1) {[uint64]0x01800013} else {throw 'Unknown root'}
        foreach ($word in $a) {
            $num=(($num -bxor ($word -band 255))*16777619) -band 4294967295
            $num=(($num -bxor ($word -shr 8))*16777619) -band 4294967295
        }
        if ($routes.ContainsKey([uint32]$num)) {throw 'Saved path collision'}
        $routes[[uint32]$num]=$a -join '/'
    }
    $handlers=@(foreach ($e in ($quest.Children | Where-Object Name -ceq 'eventManager').Value.Unknown) {
        $node=[uint32]$e.Unknown3 + (([uint32]$e.Unknown4) -shl 16)
        if ($e.Unknown1 -and $node -ne 65535 -and $routes.ContainsKey([uint32]$e.Unknown2)) {
            [ordered]@{route=$routes[[uint32]$e.Unknown2];node=$node;type=[string]$e.Unknown1}
        }
    })
    if ((Get-FileHash -LiteralPath $path).Hash -cne $hash) {throw 'Save changed'}
    [ordered]@{sha256=$hash;fact_values=$facts;journal_values=$map;handlers=$handlers} | ConvertTo-Json -Compress -Depth 7 | Set-Content -LiteralPath (Join-Path $w 'stores.json') -Encoding utf8NoBOM
    [ordered]@{slot='AutoSave-10';sha256=$hash;reader_sha256=$readerHash;roots=$rows;facts=$named;query_sha256=(Get-FileHash (Join-Path $w 'fact_names.txt')).Hash;absent='Not serialized in the queried table';handler_count=$handlers.Count;save_writes=0} | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $out -Encoding utf8NoBOM
    "Saved $($rows.Count) journal projections and $($named.Count) named facts."
} finally {$reader.Dispose();$stream.Dispose()}
