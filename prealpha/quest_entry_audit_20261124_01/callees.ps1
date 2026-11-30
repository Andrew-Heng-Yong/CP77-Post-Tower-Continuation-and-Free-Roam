# Read the root input sockets directly from each archive supplying an external child.
param([switch]$EarnedRewards)
$ErrorActionPreference='Stop'
$repo=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$game=(Get-Content -Raw (Join-Path $repo 'prealpha/kerry_front_door_20261124_01/installed_manifest.json') | ConvertFrom-Json).game_root
$outputName=if($EarnedRewards){'reward_providers.json'}else{'callee_inputs.json'}
$out=Join-Path $PSScriptRoot $outputName
if (Test-Path -LiteralPath $out) {throw 'Existing callee output'}
$index=Get-Content -Raw (Join-Path $PSScriptRoot 'graph_index.json') | ConvertFrom-Json
$keys=@{}
if ($EarnedRewards) {
    foreach ($n in @('base\open_world\street_stories\street_stories_new_fixer_loop.questphase','ep1\openworld\fixers\mr_hands\phases\mr_hands_fixers_loop.questphase','base\open_world\street_stories\street_stories.questphase','ep1\openworld\street_stories\ep1_street_stories.questphase','base\open_world\vendors\vehicles_metaquest\phases\vehicles_metaquest_new.questphase')) {
        $keys[[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($n)]=$n
    }
} else { foreach ($r in $index.registrations) {foreach ($call in $r.outside_decoded_set) {
    $n=[string]$call[0]
    if ($n.EndsWith('.questphase')) {$keys[[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($n)]=$n}
}} }
$roots=@('archive/pc','mods','r6/cache/modded') | ForEach-Object {Join-Path $game $_} | Where-Object {Test-Path $_ -PathType Container}
$archives=@(Get-ChildItem -LiteralPath $roots -Recurse -File -Filter '*.archive' | Sort-Object FullName -Unique)
$hs=[WolvenKit.Common.Services.HashService]::new();$hs.Load()
$rows=@(foreach ($file in $archives) {
    $a=$null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($file.FullName,$hs,[ref]$a).ToString() -cne 'NoError') {throw "Invalid archive $file"}
    foreach ($k in $keys.Keys) {
        if (!$a.Files.ContainsKey($k)) {continue}
        $ms=[IO.MemoryStream]::new()
        try {
            $a.Files[$k].Extract($ms);$ms.Position=0;$digest=[Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($ms))
            $ms.Position=0;$cr=$null;$err=$null;$names=@()
            try {
                if (([WolvenKit.RED4.Archive.IO.CR2WReader]::new($ms)).ReadFile([ref]$cr,$true).ToString() -cne 'NoError') {throw 'CR2W read failed'}
                $nodes=$cr.RootChunk.Graph.Chunk.Nodes
                if (!$nodes.Count) {throw 'Empty/unreadable phase graph'}
                $names=@(foreach ($h in $nodes) { if ($h.Chunk.GetType().Name -ceq 'questInputNodeDefinition') {$h.Chunk.SocketName.ToString()} })
            } catch {$err=$_.Exception.Message}
            [ordered]@{depot=$keys[$k];provider=[IO.Path]::GetRelativePath($game,$file.FullName).Replace('\','/');sha256=$digest;inputs=$names;error=$err}
        } finally {$ms.Dispose()}
    }
})
[ordered]@{archives=$archives.Count;requested=$keys.Count;rows=$rows} | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $out -Encoding utf8NoBOM
"Read $($rows.Count) provider records for $($keys.Count) called phases."
