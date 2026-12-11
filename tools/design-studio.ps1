$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
$taskGodot = Join-Path $taskRoot '.tools/godot/Godot_v4.7.2-stable_win64.exe'
if (-not (Test-Path -LiteralPath $taskGodot)) { throw 'Local Godot binary missing. See README.md.' }
$taskArguments = @('--path', ('"' + $taskRoot + '"'), 'res://scenes/larry_design_studio.tscn', '--log-file', ('"' + (Join-Path $taskRoot 'artifacts/design-studio.log') + '"'))
Start-Process -FilePath $taskGodot -ArgumentList $taskArguments -WindowStyle Normal
