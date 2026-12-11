param([string]$Python = (Join-Path $env:USERPROFILE '.cache/codex-runtimes/codex-primary-runtime/dependencies/python/python.exe'))
$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
$taskGodot = Join-Path $taskRoot '.tools/godot/Godot_v4.7.2-stable_win64.exe'
$taskLog = Join-Path $taskRoot 'artifacts/action-capture.log'
if (-not (Test-Path -LiteralPath $taskGodot)) { throw 'Local Godot binary missing. Run Play Rustwater.cmd first.' }
if (-not (Test-Path -LiteralPath $Python)) { throw 'Python/Pillow runtime missing. Pass -Python with its executable path.' }
New-Item -ItemType Directory -Force -Path (Join-Path $taskRoot 'artifacts') | Out-Null
$taskArgs = @('--path', ('"' + $taskRoot + '"'), '--script', 'res://tools/capture_actions.gd', '--resolution', '1280x720', '--position', '-30000,-30000', '--log-file', ('"' + $taskLog + '"'))
$taskProcess = Start-Process -FilePath $taskGodot -ArgumentList $taskArgs -WindowStyle Hidden -PassThru
if (-not $taskProcess.WaitForExit(180000)) { Stop-Process -Id $taskProcess.Id; throw 'Action capture timed out' }
$taskErrors = Get-Content -LiteralPath $taskLog | Where-Object { $_ -match 'SCRIPT ERROR:|ERROR:' -and $_ -notmatch "Can't create shader cache folder" }
if ($taskProcess.ExitCode -ne 0 -or $taskErrors) { throw ('Native capture failed: ' + ($taskErrors -join [Environment]::NewLine)) }
& $Python (Join-Path $taskRoot 'tools/verify_action_capture.py')
if ($LASTEXITCODE -ne 0) { throw 'Native capture checks failed' }
& $Python (Join-Path $taskRoot 'tools/review_actions.py')
if ($LASTEXITCODE -ne 0) { throw 'Review packaging failed' }
Write-Output ('Animation gallery: ' + (Join-Path $taskRoot 'artifacts/larry-actions/index.html'))
