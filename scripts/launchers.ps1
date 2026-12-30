param(
    [Parameter(Mandatory = $true)][ValidateSet('Backend', 'Frontend')][string]$Action,
    [int]$Port = 0
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$buildDir = Join-Path $root 'CHARIVA\build'

if ($Action -eq 'Backend') {
    if ($Port -le 0) { $Port = 8081 }
    $healthUrl = "http://127.0.0.1:$Port/api/health"
    $code = (& curl.exe --noproxy '*' --max-time 2 -s -o NUL -w '%{http_code}' $healthUrl 2>$null)
    if ($code -eq '200') {
        Write-Output "[CHARIVA] Backend already running and healthy on http://localhost:$Port"
        exit 0
    }

    $exe = Join-Path $buildDir 'chariva_backend.exe'
    if (-not (Test-Path $exe)) {
        Write-Output "[CHARIVA] Building C++ backend..."
        & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $root 'CHARIVA\backend\build_backend.ps1')
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path $exe)) {
            Write-Output "[CHARIVA] Backend build failed."
            exit 1
        }
    }

    $db = Join-Path $root 'CHARIVA\database\chariva.db'
    Write-Output "[CHARIVA] Starting backend on port $Port..."
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $exe
    $psi.Arguments = "$Port `"$db`""
    $psi.WorkingDirectory = $root
    $psi.UseShellExecute = $true
    $psi.WindowStyle = [System.Diagnostics.ProcessWindowStyle]::Hidden
    $proc = [System.Diagnostics.Process]::Start($psi)
    [System.IO.File]::WriteAllText((Join-Path $buildDir "backend-$Port.pid"), "$($proc.Id)")

    for ($i = 0; $i -lt 30; $i++) {
        Start-Sleep -Milliseconds 800
        $code = (& curl.exe --noproxy '*' --max-time 2 -s -o NUL -w '%{http_code}' $healthUrl 2>$null)
        if ($code -eq '200') {
            Write-Output "[CHARIVA] Backend ready at http://localhost:$Port - health OK"
            exit 0
        }
    }
    Write-Output "[CHARIVA] Backend did not become healthy on port $Port."
    exit 1
}

if ($Action -eq 'Frontend') {
    if ($Port -le 0) { $Port = 8080 }
    $url = "http://127.0.0.1:$Port/"
    $code = (& curl.exe --noproxy '*' --max-time 2 -s -o NUL -w '%{http_code}' $url 2>$null)
    if ($code -eq '200') {
        Write-Output "[CHARIVA] Frontend preview already running at http://localhost:$Port/"
        exit 0
    }

    $indexHtml = Join-Path $buildDir 'web\index.html'
    if (-not (Test-Path $indexHtml)) {
        Write-Output "[CHARIVA] Building Flutter web release..."
        Push-Location (Join-Path $root 'CHARIVA\frontend')
        try {
            & flutter build web --release --no-wasm-dry-run --output=(Join-Path $buildDir 'web')
            if ($LASTEXITCODE -ne 0) { Write-Output "[CHARIVA] Web build failed."; exit 1 }
        } finally {
            Pop-Location
        }
    }

    Write-Output "[CHARIVA] Starting web preview server on port $Port..."
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = 'node.exe'
    $psi.Arguments = "`"$(Join-Path $root 'preview.js')`" $Port"
    $psi.WorkingDirectory = $root
    $psi.UseShellExecute = $true
    $psi.WindowStyle = [System.Diagnostics.ProcessWindowStyle]::Hidden
    $proc = [System.Diagnostics.Process]::Start($psi)
    [System.IO.File]::WriteAllText((Join-Path $buildDir "frontend-$Port.pid"), "$($proc.Id)")

    for ($i = 0; $i -lt 25; $i++) {
        Start-Sleep -Milliseconds 800
        $code = (& curl.exe --noproxy '*' --max-time 2 -s -o NUL -w '%{http_code}' $url 2>$null)
        if ($code -eq '200') {
            Write-Output "[CHARIVA] Frontend ready at http://localhost:$Port/"
            exit 0
        }
    }
    Write-Output "[CHARIVA] Frontend preview did not start on port $Port."
    exit 1
}
