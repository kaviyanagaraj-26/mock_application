$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Push-Location "$root\frontend"
flutter pub get
flutter build web --release --output="$root\build\web"
Pop-Location
g++ -std=c++17 -O2 "$root\backend\main.cpp" -o "$root\build\chariva_backend.exe"
