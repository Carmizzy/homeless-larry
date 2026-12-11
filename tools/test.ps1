$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
$taskGodot = Join-Path $taskRoot '.tools/godot/Godot_v4.7.2-stable_win64_console.exe'
if (-not (Test-Path -LiteralPath $taskGodot)) { throw 'Local Godot binary is missing. See README.md.' }
$taskOutput = & $taskGodot --headless --path $taskRoot --log-file (Join-Path $taskRoot 'artifacts/tests.log') --script res://tests/test_city.gd 2>&1
$taskExitCode = $LASTEXITCODE
$taskOutput | Set-Content -LiteralPath (Join-Path $taskRoot 'artifacts/test-console.log')
$taskErrors = $taskOutput | Select-String -Pattern 'SCRIPT ERROR:|^ERROR:|^FAIL:'
if ($taskExitCode -ne 0 -or $taskErrors) {
    $taskErrors | Select-Object -First 12 | ForEach-Object { Write-Output $_.Line }
    $taskOutput | Select-Object -Last 2 | Write-Output
    exit 1
}
$taskOutput | Select-Object -Last 4 | Write-Output
exit 0
