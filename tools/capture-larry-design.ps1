param([string[]]$Views = @('front','three-quarter','side','back'))
$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
$taskGodot = Join-Path $taskRoot '.tools/godot/Godot_v4.7.2-stable_win64.exe'
$taskOutput = Join-Path $taskRoot 'artifacts/larry-scruffy-charm'
New-Item -ItemType Directory -Force -Path $taskOutput | Out-Null
$taskAngles = @{ 'front' = 0; 'three-quarter' = 35; 'side' = 90; 'back' = 180 }
foreach ($taskView in $Views) {
    if (-not $taskAngles.ContainsKey($taskView)) { throw ('Unknown view: ' + $taskView) }
    $taskImage = Join-Path $taskOutput ($taskView + '.png')
    $taskLog = Join-Path $taskOutput ($taskView + '.log')
    $taskArguments = @('--path', ('"' + $taskRoot + '"'), 'res://scenes/larry_design_studio.tscn', '--resolution', '1280x720', '--position', '-30000,-30000', '--log-file', ('"' + $taskLog + '"'), '--', ('--yaw=' + $taskAngles[$taskView]), ('"--capture=' + $taskImage + '"'))
    $taskProcess = Start-Process -FilePath $taskGodot -ArgumentList $taskArguments -WindowStyle Hidden -PassThru
    if (-not $taskProcess.WaitForExit(25000)) { Stop-Process -Id $taskProcess.Id; throw ('Design capture timed out: ' + $taskView) }
    $taskErrors = Get-Content -LiteralPath $taskLog | Where-Object { $_ -match 'SCRIPT ERROR:|ERROR:' -and $_ -notmatch "Can't create shader cache folder" }
    if ($taskProcess.ExitCode -ne 0 -or $taskErrors -or -not (Test-Path -LiteralPath $taskImage)) { throw ('Design capture failed: ' + ($taskErrors -join [Environment]::NewLine)) }
    Write-Output ('Captured Larry 3D: ' + $taskView)
}
