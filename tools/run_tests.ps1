# Runs every headless test, a few at a time. Usage: powershell -File tools\run_tests.ps1
param([string]$Godot = "C:\Users\jacki\AppData\Local\Godot\4.8\Godot_v4.8-stable_win64_console.exe", [int]$Parallel = 6)
$root = Split-Path $PSScriptRoot -Parent
$logs = Join-Path $env:TEMP "yougotgame_tests"
New-Item -ItemType Directory -Force $logs | Out-Null
$queue = [System.Collections.Queue]::new()
Get-ChildItem "$PSScriptRoot\*_test.gd" | Where-Object { $_.Name -ne 'shader_test.gd' } | Sort-Object { $_.Name -notmatch 'playthrough|cache|depths' } | ForEach-Object { $queue.Enqueue($_.BaseName) }
$running = @()
$failed = 0
while ($queue.Count -gt 0 -or $running.Count -gt 0) {
    while ($queue.Count -gt 0 -and $running.Count -lt $Parallel) {
        $name = $queue.Dequeue()
        $proc = Start-Process $Godot -ArgumentList "--headless --path `"$root`" -s res://tools/$name.gd" -NoNewWindow -PassThru -RedirectStandardOutput "$logs\$name.out" -RedirectStandardError "$logs\$name.err"
        $null = $proc.Handle
        $running += [pscustomobject]@{ Name = $name; Proc = $proc; Start = Get-Date }
    }
    Start-Sleep -Milliseconds 300
    foreach ($job in @($running)) {
        $late = ((Get-Date) - $job.Start).TotalSeconds -gt 240
        if (-not $job.Proc.HasExited -and -not $late) { continue }
        if ($late -and -not $job.Proc.HasExited) { $job.Proc.Kill() }
        $job.Proc.WaitForExit()
        $text = (Get-Content "$logs\$($job.Name).out", "$logs\$($job.Name).err" -ErrorAction SilentlyContinue) -join "`n"
        if ($job.Proc.ExitCode -eq 0 -and $text -match '_PASS' -and $text -notmatch 'SCRIPT ERROR') {
            Write-Output "PASS  $($job.Name)"
        } else {
            $failed++
            Write-Output "FAIL  $($job.Name)"
            Write-Output $text
        }
        $running = @($running | Where-Object { $_.Name -ne $job.Name })
    }
}
Write-Output "$failed failed"
exit $failed
