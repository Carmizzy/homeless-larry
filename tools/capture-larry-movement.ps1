param([string]$Only = '')
$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
$taskGodot = Join-Path $taskRoot '.tools/godot/Godot_v4.7.2-stable_win64.exe'
$taskLog = Join-Path $taskRoot ('artifacts/movement-capture' + $(if ($Only) { '-' + $Only } else { '' }) + '.log')
$taskArguments = @('--path', ('"' + $taskRoot + '"'), '--script', 'res://tools/capture_larry_movement.gd', '--resolution', '1280x720', '--position', '-30000,-30000', '--log-file', ('"' + $taskLog + '"'))
if ($Only) { $taskArguments += @('--', ('--only=' + $Only)) }
$taskProcess = Start-Process -FilePath $taskGodot -ArgumentList $taskArguments -WindowStyle Hidden -PassThru
if (-not $taskProcess.WaitForExit(180000)) { Stop-Process -Id $taskProcess.Id; throw '3D movement capture timed out' }
$taskErrors = Get-Content -LiteralPath $taskLog | Where-Object { $_ -match 'SCRIPT ERROR:|ERROR:' -and $_ -notmatch "Can't create shader cache folder" }
if ($taskProcess.ExitCode -ne 0 -or $taskErrors) { throw ('3D movement capture failed: ' + ($taskErrors -join [Environment]::NewLine)) }
Get-Content -LiteralPath $taskLog | Where-Object { $_ -match '^3D MOVEMENT CAPTURE:' }
