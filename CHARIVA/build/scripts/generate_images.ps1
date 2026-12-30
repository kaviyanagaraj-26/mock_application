Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$manifest = Get-Content (Join-Path $root "assets\data\characters_manifest.json") -Raw | ConvertFrom-Json
$dest1 = Join-Path $root "images"
$dest2 = Join-Path $root "frontend\assets\images"
New-Item -ItemType Directory -Force -Path $dest1, $dest2 | Out-Null

foreach ($c in $manifest) {
  $hex = [int]$c.colorHex
  $base = [System.Drawing.Color]::FromArgb(255, ($hex -shr 16) -band 255, ($hex -shr 8) -band 255, $hex -band 255)
  $bmp = New-Object System.Drawing.Bitmap 360, 360
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias

  $rect = New-Object System.Drawing.Rectangle 0, 0, 360, 360
  $cream = [System.Drawing.Color]::FromArgb(255, 255, 248, 238)
  $bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush $rect, $base, $cream, 90
  $g.FillRectangle($bgBrush, $rect)

  # Decorative outer border
  $goldPen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(220, 212, 165, 55)), 6
  $g.DrawRectangle($goldPen, 10, 10, 340, 340)

  # Halo rings and lotus petals
  $cx = 180.0; $cy = 152.0
  $ringPen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(110, 212, 165, 55)), 2
  foreach ($r in @(92, 106, 122)) { $g.DrawEllipse($ringPen, $cx - $r, $cy - $r, $r * 2, $r * 2) }
  $petalBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(60, $base.R, $base.G, $base.B))
  for ($i = 0; $i -lt 16; $i++) {
    $state = $g.Save()
    $g.TranslateTransform($cx, $cy)
    $g.RotateTransform($i * 22.5)
    $g.FillEllipse($petalBrush, -14, -128, 28, 46)
    $g.Restore($state)
  }

  # Central medallion
  $medBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(245, 255, 251, 240))
  $g.FillEllipse($medBrush, $cx - 76, $cy - 76, 152, 152)
  $medPen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(220, 180, 120, 30)), 3
  $g.DrawEllipse($medPen, $cx - 76, $cy - 76, 152, 152)

  # Monogram (first letter of first & second words)
  $parts = ($c.name -replace '^(Lord|Goddess|Sant|Bhakta|King)\s+', '').Split(' ')
  $mono = $parts[0].Substring(0, 1).ToUpper()
  if ($parts.Count -gt 1) { $mono += $parts[1].Substring(0, 1).ToLower() }
  $monoFont = New-Object System.Drawing.Font "Georgia", 56, ([System.Drawing.FontStyle]::Bold)
  $darkBrush = New-Object System.Drawing.SolidBrush $base
  $sf = New-Object System.Drawing.StringFormat
  $sf.Alignment = [System.Drawing.StringAlignment]::Center
  $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
  $boxMono = New-Object System.Drawing.RectangleF (0, 70, 360, 164)
  $g.DrawString($mono, $monoFont, $darkBrush, $boxMono, $sf)

  # Bottom banner
  $bannerBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(235, 70, 22, 22))
  $g.FillRectangle($bannerBrush, 0, 272, 360, 88)
  $nameFont = New-Object System.Drawing.Font "Georgia", 18, ([System.Drawing.FontStyle]::Bold)
  $whiteBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 255, 224, 138))
  $subFont = New-Object System.Drawing.Font "Segoe UI", 11, ([System.Drawing.FontStyle]::Regular)
  $subBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(235, 255, 245, 230))
  $g.DrawString($c.name, $nameFont, $whiteBrush, (New-Object System.Drawing.RectangleF (14, 276, 332, 40)), $sf)
  $originShort = ($c.origin -split '\(')[0].Trim()
  $g.DrawString($originShort, $subFont, $subBrush, (New-Object System.Drawing.RectangleF (14, 314, 332, 36)), $sf)

  $fname = "char_$($c.id).png"
  $bmp.Save((Join-Path $dest1 $fname), [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Save((Join-Path $dest2 $fname), [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
}
"Generated " + $manifest.Count + " PNG portraits"
