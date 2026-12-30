$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$out = Join-Path $root "build"
New-Item -ItemType Directory -Force -Path $out | Out-Null
g++ -std=c++17 -O2 -pthread "$root\backend\main.cpp" -o "$out\chariva_backend.exe" -Wl,-Bstatic -lsqlite3 -Wl,-Bdynamic -lws2_32
if ($LASTEXITCODE -ne 0) { throw "Backend build failed" }
Write-Host "Built $out\chariva_backend.exe"

