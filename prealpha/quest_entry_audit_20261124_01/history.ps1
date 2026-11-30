$ErrorActionPreference='Stop'
$repo=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
. (Join-Path $repo 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot (Join-Path $repo 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')
$m=Get-Content -Raw (Join-Path $repo 'prealpha/kerry_front_door_20261124_01/installed_manifest.json') | ConvertFrom-Json
$file=Join-Path $m.save_root 'AutoSave-10/sav.dat'
$hash=(Get-FileHash -LiteralPath $file).Hash
if ($hash -cne (Get-Content -Raw (Join-Path $PSScriptRoot 'save.json') | ConvertFrom-Json).sha256) {throw 'Save differs'}
$out=Join-Path $PSScriptRoot 'work/history'
if (Test-Path -LiteralPath $out) {throw 'Existing history capture'}
[void][IO.Directory]::CreateDirectory($out)
$ms=[IO.MemoryStream]::new([IO.File]::ReadAllBytes($file),$false)
try {
    $save=$null
    if (([WolvenKit.RED4.Save.IO.CyberpunkSaveReader]::new($ms)).ReadFile([ref]$save).ToString() -cne 'NoError') {throw 'Save reader failed'}
    foreach ($c in ($save.Nodes | Where-Object Name -ceq 'ScriptableSystemsContainer').Value.Content.Chunks) {
        if ($c -isnot [WolvenKit.RED4.Types.IDynamicClass]) {continue}
        $name=$c.ClassName.ToString()
        if ($name -notmatch '^PTFR\.(HistorySnapshotHS1\.(SnapshotStateHS1|CaptureArchiveHS3)|SideJobsS29\..*S30)$') {continue}
        $data=[WolvenKit.RED4.CR2W.JSON.RedJsonSerializer]::Serialize($c,[WolvenKit.RED4.CR2W.JSON.RedJsonSerializerOptions]::new())
        [IO.File]::WriteAllText((Join-Path $out ($name+'.json')),$data)
    }
} finally {$ms.Dispose()}
if ((Get-FileHash -LiteralPath $file).Hash -cne $hash) {throw 'Save changed'}
Get-ChildItem -LiteralPath $out | Select-Object Name,Length
