$ErrorActionPreference = 'SilentlyContinue'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path

$ancestors = New-Object 'System.Collections.Generic.HashSet[int]'
$cur = $PID
while ($cur -and -not $ancestors.Contains($cur)) {
    [void]$ancestors.Add($cur)
    $parent = Get-CimInstance Win32_Process -Filter ("ProcessId=" + $cur) -ErrorAction SilentlyContinue
    if (-not $parent) { break }
    $cur = [int]$parent.ParentProcessId
}

$backendExe = Join-Path $root 'CHARIVA\build\chariva_backend.exe'
$toStop = New-Object 'System.Collections.Generic.HashSet[int]'

Get-ChildItem (Join-Path $root 'CHARIVA\build\*.pid') -ErrorAction SilentlyContinue | ForEach-Object {
    $pidText = (Get-Content $_.FullName -Raw).Trim()
    $procId = 0
    if ([int]::TryParse($pidText, [ref]$procId)) {
        $p = Get-CimInstance Win32_Process -Filter ("ProcessId=" + $procId) -ErrorAction SilentlyContinue
        if ($p -and ($p.Name -eq 'chariva_backend.exe' -or ($p.Name -eq 'node.exe' -and $p.CommandLine -like '*preview.js*'))) {
            [void]$toStop.Add($procId)
        }
    }
    Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue
}

Get-CimInstance Win32_Process -Filter "Name='chariva_backend.exe'" | ForEach-Object {
    if ($_.ExecutablePath -and ([System.IO.Path]::GetFullPath($_.ExecutablePath) -eq $backendExe)) {
        [void]$toStop.Add([int]$_.ProcessId)
    }
}

foreach ($port in @(8080, 8081)) {
    Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue | ForEach-Object {
        $opid = [int]$_.OwningProcess
        if (-not $ancestors.Contains($opid)) {
            $p = Get-CimInstance Win32_Process -Filter ("ProcessId=" + $opid) -ErrorAction SilentlyContinue
            if ($p) {
                if ($p.Name -eq 'chariva_backend.exe') {
                    [void]$toStop.Add($opid)
                } elseif ($p.Name -eq 'node.exe' -and $p.CommandLine -like '*preview.js*') {
                    [void]$toStop.Add($opid)
                }
            }
        }
    }
}

foreach ($procId in $toStop) {
    if (-not $ancestors.Contains($procId)) {
        Write-Output ("Stopping PID " + $procId)
        Stop-Process -Id $procId -Force -ErrorAction SilentlyContinue
    }
}

Start-Sleep -Milliseconds 600
Write-Output "CHARIVA stop complete."
