$ErrorActionPreference = 'Stop'
$ws = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$wk = (Resolve-Path (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')).Path
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$source = Join-Path $PSScriptRoot 'work/source'
$out = Join-Path $PSScriptRoot 'work/private/towercontinued/ui/startup_recap'
[void][IO.Directory]::CreateDirectory($out)
$options = [WolvenKit.RED4.CR2W.JSON.RedJsonSerializerOptions]::new()
foreach ($ext in 'inkanim','inkatlas','inkwidget') {
    $json = [IO.File]::ReadAllText((Join-Path $source "arasaka.$ext.json"))
    $file = [WolvenKit.RED4.CR2W.JSON.RedJsonSerializer]::Deserialize([WolvenKit.Common.Conversion.RedFileDto], $json, $options).Data
    $asset = Join-Path $out "arasaka.$ext"
    Write-Cr2wFile $file $asset
    Export-Cr2wJson (Read-Cr2wFile $asset) (Join-Path $source "readback.$ext.json")
}
$env:PATH = "$wk;$env:PATH"
$settings = [WolvenKit.Common.Model.Arguments.XbmImportArgs]::new()
$settings.TextureGroup = 'TEXG_Generic_UI'
$settings.IsGamma = $true
$settings.IsStreamable = $false
$settings.GenerateMipMaps = $false
$settings.Compression = 'TCM_None'
$img = [WolvenKit.RED4.CR2W.RedImage]::LoadFromFile((Join-Path $source 'arasaka.png'))
$file = [WolvenKit.RED4.Archive.CR2W.CR2WFile]::new()
$file.RootChunk = $img.SaveToXBM($settings, $true)
$asset = Join-Path $out 'arasaka.xbm'
Write-Cr2wFile $file $asset
$reread = (Read-Cr2wFile $asset).RootChunk
if ($reread.Width.ToString() -ne '1024' -or $reread.Height.ToString() -ne '576') { throw 'Incorrect encoded dimensions' }
[WolvenKit.RED4.CR2W.RedImage]::FromXBM($reread).SaveToPNG((Join-Path $source 'readback.png'))
