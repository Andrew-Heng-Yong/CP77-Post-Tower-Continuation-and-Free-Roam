$ErrorActionPreference='Stop'
$repo=(Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$game=(Get-Content -Raw (Join-Path $repo 'prealpha/kerry_front_door_20261124_01/installed_manifest.json') | ConvertFrom-Json).game_root
$out=Join-Path $PSScriptRoot 'work/stock02'
if(Test-Path $out){throw 'Fresh capture required'}
[void][IO.Directory]::CreateDirectory($out)
$wanted=@{}
foreach($d in (Get-Content -Raw (Join-Path $PSScriptRoot 'stock_inputs.json') | ConvertFrom-Json)){
    $wanted[[WolvenKit.Common.FNV1A.FNV1A64HashAlgorithm]::HashString($d)]=$d
}
$service=[WolvenKit.Common.Services.HashService]::new();$service.Load()
$roots=@('archive/pc','mods','r6/cache/modded') | ForEach-Object {Join-Path $game $_} | Where-Object {Test-Path $_}
$files=@(Get-ChildItem -LiteralPath $roots -Recurse -Filter '*.archive' -File | Sort-Object FullName -Unique)
$rows=@(foreach($file in $files){
    $a=$null
    if (([WolvenKit.RED4.Archive.IO.ArchiveReader]::new()).ReadArchive($file.FullName,$service,[ref]$a).ToString() -cne 'NoError'){throw "Unreadable $file"}
    foreach($pair in $wanted.GetEnumerator()){
        if(!$a.Files.ContainsKey($pair.Key)){continue}
        $dest=Join-Path $out ($file.BaseName+'/'+$pair.Value)
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dest))
        $stream=[IO.File]::Open($dest,'CreateNew','Write')
        try {$a.Files[$pair.Key].Extract($stream)} finally {$stream.Dispose()}
        if ($pair.Value.EndsWith('.journal')){
            $s=[IO.File]::OpenRead($dest)
            try {
                $reader=[WolvenKit.RED4.Archive.IO.CR2WReader]::new($s)
                $reader.add_ParsingError([WolvenKit.RED4.Types.ParsingErrorEventHandler]{param($e) return ($e -is [WolvenKit.RED4.Types.InvalidDefaultValueEventArgs])})
                $decoded=$null
                if ($reader.ReadFile([ref]$decoded,$true).ToString() -cne 'NoError'){throw 'Journal decode failed'}
                Export-Cr2wJson $decoded ($dest+'.json')
            } finally {$s.Dispose()}
        } else {Export-Cr2wJson (Read-Cr2wFile $dest) ($dest+'.json')}
        [ordered]@{depot=$pair.Value;provider=[IO.Path]::GetRelativePath($game,$file.FullName).Replace('\','/');file=[IO.Path]::GetRelativePath($PSScriptRoot,$dest);sha256=(Get-FileHash $dest).Hash;export_sha256=(Get-FileHash ($dest+'.json')).Hash}
    }
})
$rows | ConvertTo-Json -Depth 4 | Set-Content (Join-Path $PSScriptRoot 'stock_providers.json') -Encoding utf8NoBOM
"Examined $($files.Count) archives for $($wanted.Count) targeted assets, obtaining $($rows.Count) providers."
