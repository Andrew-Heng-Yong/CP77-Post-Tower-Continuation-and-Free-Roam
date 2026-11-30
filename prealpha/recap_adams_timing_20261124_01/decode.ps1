param([ValidatePattern('^pcm_[0-9]+$')][string]$Output = 'pcm_01')
$ErrorActionPreference = 'Stop'
$ws = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$wk = (Resolve-Path (Join-Path $ws 'research/sidejobs_s28/tooling/wolvenkit_9_1_0/package')).Path
. (Join-Path $ws 'tools/build_phase2a.ps1') -HelpersOnly -WolvenKitRoot $wk
$env:PATH = "$wk;$env:PATH"
[void][Reflection.Assembly]::LoadFrom((Join-Path $wk 'NVorbis.dll'))
$inputRoot = Join-Path $PSScriptRoot 'work/inputs'
$out = Join-Path $PSScriptRoot "work/$Output"
if (Test-Path -LiteralPath $out) { throw 'Use a fresh decode output' }
[void][IO.Directory]::CreateDirectory($out)
$rows = foreach ($file in Get-ChildItem -LiteralPath $inputRoot -Filter '*.wem' -File) {
    [byte[]]$ogg = @()
    $wem = [IO.File]::ReadAllBytes($file.FullName)
    if (![WolvenKit.Core.Wwise.Wem]::TryConvert($wem,[ref]$ogg)) { throw "Invalid Wwise Vorbis file $file" }
    $reader = [NVorbis.VorbisReader]::new([IO.MemoryStream]::new($ogg), $true)
    try {
        $pcm = [single[]]::new(32768)
        $buffer = [byte[]]::new(4 * $pcm.Length)
        $stream = [IO.File]::Open((Join-Path $out ($file.BaseName + '.f32')), 'CreateNew', 'Write')
        try {
            $samples = 0
            while (($n = $reader.ReadSamples($pcm,0,$pcm.Length)) -gt 0) {
                [Buffer]::BlockCopy($pcm,0,$buffer,0,4*$n)
                $stream.Write($buffer,0,4*$n)
                $samples += $n
            }
        } finally { $stream.Dispose() }
        [pscustomobject]@{
            file = $file.Name; sha256 = (Get-FileHash -LiteralPath $file.FullName).Hash
            rate = $reader.SampleRate; channels = $reader.Channels; decoded_frames = $samples / $reader.Channels
        }
    } finally { $reader.Dispose() }
}
if (@($rows).Count -ne 9) { throw 'Expected nine recordings' }
[IO.File]::WriteAllText((Join-Path $out 'decoded.json'), ($rows | ConvertTo-Json))
$rows | Format-Table file,rate,channels,decoded_frames
