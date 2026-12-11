param([string[]]$Rooms = @('last_stop','tin_row','coinwash','the_cut','cinder_yard','sump_street','market_underpass','mercy_square','deadlight','terminal'), [ValidateSet('explore','map','title','pause')][string]$View = 'explore')
$ErrorActionPreference = 'Stop'
$taskRoot = Split-Path -Parent $PSScriptRoot
$taskGodot = Join-Path $taskRoot '.tools/godot/Godot_v4.7.2-stable_win64.exe'
New-Item -ItemType Directory -Force -Path (Join-Path $taskRoot 'artifacts') | Out-Null
foreach ($taskRoom in $Rooms) {
    $taskSuffix = if ($View -eq 'explore') { '' } else { '-' + $View }
    $taskPath = Join-Path $taskRoot ('artifacts/' + $taskRoom + $taskSuffix + '.png')
    $taskLog = Join-Path $taskRoot ('artifacts/render-' + $taskRoom + '.log')
    $taskArgs = @('--path', ('"' + $taskRoot + '"'), '--resolution', '1280x720', '--position', '-30000,-30000', '--log-file', ('"' + $taskLog + '"'), '--', ('--room=' + $taskRoom), ('"--capture=' + $taskPath + '"'), ('--view=' + $View))
    $taskProcess = Start-Process -FilePath $taskGodot -ArgumentList $taskArgs -WindowStyle Hidden -PassThru
    if (-not $taskProcess.WaitForExit(25000)) { Stop-Process -Id $taskProcess.Id; throw ('Capture timed out: ' + $taskRoom) }
    if ($taskProcess.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $taskPath)) { throw ('Capture failed: ' + $taskRoom) }
    $taskRenderErrors = Get-Content -LiteralPath $taskLog | Where-Object { $_ -match 'SCRIPT ERROR:|ERROR:' -and $_ -notmatch "Can't create shader cache folder" }
    if ($taskRenderErrors) { $taskRenderErrors | Select-Object -First 8 | Write-Output; throw ('Render errors: ' + $taskRoom) }
    Write-Output ('Captured ' + $taskRoom)
}
