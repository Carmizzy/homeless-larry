param([switch]$Editor, [switch]$SmokeTest, [switch]$AnimationStudio)
$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
$taskGodot = Join-Path $taskRoot '.tools/godot/Godot_v4.7.2-stable_win64.exe'
if (-not (Test-Path -LiteralPath $taskGodot)) {
    $taskArchive = Join-Path $env:USERPROFILE 'Downloads/Godot_v4.7.2-stable_win64.exe.zip'
    if (-not (Test-Path -LiteralPath $taskArchive)) { throw 'Godot 4.7.2 is missing. See README.md.' }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $taskGodot) | Out-Null
    Expand-Archive -LiteralPath $taskArchive -DestinationPath (Split-Path -Parent $taskGodot) -Force
}
New-Item -ItemType Directory -Force -Path (Join-Path $taskRoot 'artifacts') | Out-Null
$taskArgs = @('--path', ('"' + $taskRoot + '"'), '--log-file', ('"' + (Join-Path $taskRoot 'artifacts/play.log') + '"'))
if ($Editor) { $taskArgs += '--editor' }
if ($AnimationStudio) { $taskArgs += 'res://scenes/animation_studio.tscn' }
if ($SmokeTest) { $taskArgs += @('--quit-after', '90', '--position', '-30000,-30000') }
$taskWindowStyle = if ($SmokeTest) { 'Hidden' } else { 'Normal' }
$taskProcess = Start-Process -FilePath $taskGodot -ArgumentList $taskArgs -WindowStyle $taskWindowStyle -PassThru -Wait
exit $taskProcess.ExitCode
