$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$res = Join-Path $root 'CHARIVA\android\app\src\main\res'
$brandDir = Join-Path $root 'docs\branding'
New-Item -ItemType Directory -Force -Path $brandDir | Out-Null

$maroonDark = [System.Drawing.Color]::FromArgb(255, 59, 14, 14)
$maroonMid = [System.Drawing.Color]::FromArgb(255, 107, 29, 24)
$maroonDisc = [System.Drawing.Color]::FromArgb(255, 74, 20, 20)
$goldLight = [System.Drawing.Color]::FromArgb(255, 255, 224, 138)
$goldMid = [System.Drawing.Color]::FromArgb(255, 255, 209, 102)
$goldDeep = [System.Drawing.Color]::FromArgb(255, 224, 142, 38)
$amber = [System.Drawing.Color]::FromArgb(255, 217, 130, 30)
$white = [System.Drawing.Color]::White

function New-Pt($x, $y) { return New-Object System.Drawing.PointF ([single]$x, [single]$y) }

function Add-Petal {
    param($path, $bx, $by, $len, $wid, $angDeg)
    $rad = $angDeg * [Math]::PI / 180.0
    $c = [Math]::Cos($rad); $s = [Math]::Sin($rad)
    $tp = {
        param($px, $py)
        return (New-Pt ($bx + $px * $c - $py * $s) ($by + $px * $s + $py * $c))
    }
    $p0 = & $tp 0 0
    $p1 = & $tp (-$wid) (-0.30 * $len)
    $p2 = & $tp (-$wid) (-0.80 * $len)
    $tip = & $tp 0 (-$len)
    $q2 = & $tp $wid (-0.80 * $len)
    $q1 = & $tp $wid (-0.30 * $len)
    $path.AddBezier($p0, $p1, $p2, $tip)
    $path.AddBezier($tip, $q2, $q1, $p0)
    $path.CloseFigure()
}

function Draw-Emblem {
    param($g, $cx, $cy, $R, $mono, $disc, $ring)
    # $R = base radius unit; total emblem extent ~1.0*$R

    if ($disc) {
        $discCol = [System.Drawing.Color]::FromArgb(255, 46, 8, 8)
        $db = New-Object System.Drawing.SolidBrush ($discCol)
        $g.FillEllipse($db, [single]($cx - 0.96 * $R), [single]($cy - 0.96 * $R), [single](1.92 * $R), [single](1.92 * $R))
        $db.Dispose()
    }

    if ($ring) {
        $ringCol = $goldMid; if ($mono) { $ringCol = $white }
        $pen = New-Object System.Drawing.Pen ($ringCol), ([single](0.046 * $R))
        $g.DrawEllipse($pen, [single]($cx - 0.96 * $R), [single]($cy - 0.96 * $R), [single](1.92 * $R), [single](1.92 * $R))
        $thin = New-Object System.Drawing.Pen ($ringCol), ([single](0.022 * $R))
        $g.DrawEllipse($thin, [single]($cx - 0.87 * $R), [single]($cy - 0.87 * $R), [single](1.74 * $R), [single](1.74 * $R))
        $beadBrush = New-Object System.Drawing.SolidBrush ($goldLight)
        if ($mono) { $beadBrush.Color = $white }
        for ($i = 0; $i -lt 24; $i++) {
            $a = $i * 15.0 * [Math]::PI / 180.0
            $bx = $cx + [Math]::Cos($a) * 0.915 * $R
            $by = $cy + [Math]::Sin($a) * 0.915 * $R
            $rDot = 0.016 * $R
            $g.FillEllipse($beadBrush, [single]($bx - $rDot), [single]($by - $rDot), [single](2 * $rDot), [single](2 * $rDot))
        }
        $pen.Dispose(); $thin.Dispose(); $beadBrush.Dispose()
    }

    # Gold gradient brush for arch & lotus
    $grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush((New-Pt ($cx - $R) ($cy - $R)), (New-Pt ($cx + $R) ($cy + $R)), $goldLight, $goldDeep)
    if ($mono) { $grad.Dispose(); $grad = New-Object System.Drawing.SolidBrush ($white) }
    $strokeCol = [System.Drawing.Color]::FromArgb(255, 42, 7, 7); if ($mono) { $strokeCol = $white }
    $petalSepPen = New-Object System.Drawing.Pen ($strokeCol), ([single](0.032 * $R))
    $petalSepPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round

    # Temple mandapa arch (closed silhouette filled with deep sanctum maroon, then gold arch border)
    $arch = New-Object System.Drawing.Drawing2D.GraphicsPath
    $bx0 = $cx - 0.62 * $R; $bx1 = $cx + 0.62 * $R
    $yTop = $cy - 0.80 * $R; $ySh = $cy - 0.05 * $R; $yBot = $cy + 0.56 * $R
    $arch.AddLine([single]$bx0, [single]$yBot, [single]$bx0, [single]$ySh)
    $arch.AddBezier(
        (New-Pt $bx0 $ySh),
        (New-Pt ($cx - 0.64 * $R) ($cy - 0.36 * $R)),
        (New-Pt ($cx - 0.28 * $R) ($cy - 0.70 * $R)),
        (New-Pt $cx $yTop))
    $arch.AddBezier(
        (New-Pt $cx $yTop),
        (New-Pt ($cx + 0.28 * $R) ($cy - 0.70 * $R)),
        (New-Pt ($cx + 0.64 * $R) ($cy - 0.36 * $R)),
        (New-Pt $bx1 $ySh))
    $arch.AddLine([single]$bx1, [single]$ySh, [single]$bx1, [single]$yBot)
    $arch.CloseFigure()
    if (-not $mono) {
        $sanctumBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 58, 12, 12))
        $g.FillPath($sanctumBrush, $arch)
        $sanctumBrush.Dispose()
    }

    # Halo behind lotus inside sanctum (diya glow)
    if (-not $mono) {
        $haloBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 126, 46, 20))
        $g.FillEllipse($haloBrush, [single]($cx - 0.34 * $R), [single]($cy - 0.26 * $R), [single](0.68 * $R), [single](0.68 * $R))
        $haloBrush.Dispose()
    }

    # Kalasha finial above arch apex
    $fin = New-Object System.Drawing.Drawing2D.GraphicsPath
    Add-Petal -path $fin -bx $cx -by ($cy - 0.81 * $R) -len (0.14 * $R) -wid (0.05 * $R) -angDeg 0
    $g.FillPath($grad, $fin); $fin.Dispose()
    $g.FillEllipse($grad, [single]($cx - 0.035 * $R), [single]($cy - 0.87 * $R), [single](0.07 * $R), [single](0.07 * $R))

    # 5-petal sacred lotus with crisp dark outlines (outer -> middle -> center)
    $lbx = $cx; $lby = $cy + 0.44 * $R
    foreach ($spec in @(@(-62, 0.46, 0.16), @(62, 0.46, 0.16), @(-30, 0.58, 0.19), @(30, 0.58, 0.19), @(0, 0.70, 0.23))) {
        $p = New-Object System.Drawing.Drawing2D.GraphicsPath
        Add-Petal -path $p -bx $lbx -by $lby -len ($spec[1] * $R) -wid ($spec[2] * $R) -angDeg $spec[0]
        $g.FillPath($grad, $p)
        if (-not $mono) { $g.DrawPath($petalSepPen, $p) }
        $p.Dispose()
    }

    # Lotus base leaf band (below petal bases)
    $throne = New-Object System.Drawing.Drawing2D.GraphicsPath
    $ty = $cy + 0.45 * $R
    $throne.AddBezier((New-Pt ($cx - 0.44 * $R) $ty), (New-Pt ($cx - 0.22 * $R) ($ty + 0.13 * $R)), (New-Pt ($cx + 0.22 * $R) ($ty + 0.13 * $R)), (New-Pt ($cx + 0.44 * $R) $ty))
    $throne.AddBezier((New-Pt ($cx + 0.44 * $R) $ty), (New-Pt ($cx + 0.22 * $R) ($ty - 0.05 * $R)), (New-Pt ($cx - 0.22 * $R) ($ty - 0.05 * $R)), (New-Pt ($cx - 0.44 * $R) $ty))
    $throne.CloseFigure()
    $throneBrush = New-Object System.Drawing.SolidBrush ($goldDeep); if ($mono) { $throneBrush.Color = $white }
    $g.FillPath($throneBrush, $throne)
    if (-not $mono) { $g.DrawPath($petalSepPen, $throne) }
    $throne.Dispose(); $throneBrush.Dispose()
    $petalSepPen.Dispose()

    # Arch gold border on top of sanctum interior elements (drawn after lotus so frame stays crisp)
    $archPen = New-Object System.Drawing.Pen ($goldMid), ([single](0.068 * $R))
    if ($mono) { $archPen.Color = $white }
    $archPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $archPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $archPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $g.DrawPath($archPen, $arch)
    $arch.Dispose(); $archPen.Dispose()

    # Plinth steps at bottom of arch
    $pBrush = New-Object System.Drawing.SolidBrush ($goldMid); if ($mono) { $pBrush.Color = $white }
    $g.FillRectangle($pBrush, [single]($cx - 0.68 * $R), [single]($cy + 0.56 * $R), [single](1.36 * $R), [single](0.05 * $R))
    $g.FillRectangle($pBrush, [single]($cx - 0.76 * $R), [single]($cy + 0.61 * $R), [single](1.52 * $R), [single](0.05 * $R))
    $pBrush.Dispose()

    # Tilak diamond inside arch apex above lotus
    $dpath = New-Object System.Drawing.Drawing2D.GraphicsPath
    $dy = $cy - 0.50 * $R
    $dpath.AddLines([System.Drawing.PointF[]]@((New-Pt $cx ($dy - 0.055 * $R)), (New-Pt ($cx + 0.045 * $R) $dy), (New-Pt $cx ($dy + 0.055 * $R)), (New-Pt ($cx - 0.045 * $R) $dy)))
    $dpath.CloseFigure()
    $g.FillPath($grad, $dpath); $dpath.Dispose()
    $grad.Dispose()
}

function Save-Resized($srcBmp, $size, $destPath, $bgBrush) {
    $dst = New-Object System.Drawing.Bitmap ($size, $size)
    $g = [System.Drawing.Graphics]::FromImage($dst)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    if ($bgBrush) { $g.FillRectangle($bgBrush, 0, 0, $size, $size) } else { $g.Clear([System.Drawing.Color]::Transparent) }
    $g.DrawImage($srcBmp, 0, 0, $size, $size)
    $g.Dispose()
    $dir = Split-Path -Parent $destPath
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
    $dst.Save($destPath, [System.Drawing.Imaging.ImageFormat]::Png)
    $dst.Dispose()
}

# 1. Master 2048 legacy icon (full maroon heritage background + ringed emblem)
$M = 2048
$master = New-Object System.Drawing.Bitmap ($M, $M)
$gm = [System.Drawing.Graphics]::FromImage($master)
$gm.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$gm.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$gm.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
$bgRect = New-Object System.Drawing.Rectangle (0, 0, $M, $M)
$bgGrad = New-Object System.Drawing.Drawing2D.LinearGradientBrush((New-Pt 0 0), (New-Pt $M $M), $maroonMid, $maroonDark)
$gm.FillRectangle($bgGrad, $bgRect)
Draw-Emblem -g $gm -cx ($M / 2) -cy ($M / 2) -R ([single]($M * 0.44)) -mono $false -disc $false -ring $true
$gm.Dispose()
$masterPath = Join-Path $brandDir 'chariva_icon.png'
$master.Save($masterPath, [System.Drawing.Imaging.ImageFormat]::Png)

# 2. Legacy launcher icons
$densities = @{ 'mdpi' = 48; 'hdpi' = 72; 'xhdpi' = 96; 'xxhdpi' = 144; 'xxxhdpi' = 192 }
foreach ($k in $densities.Keys) {
    Save-Resized -srcBmp $master -size $densities[$k] -destPath (Join-Path $res "mipmap-$k\ic_launcher.png") -bgBrush $bgGrad
}
$bgGrad.Dispose()

# 3. Splash medallion (transparent outside medallion circle) for launch screen
$S = 1200
$splash = New-Object System.Drawing.Bitmap ($S, $S)
$gs = [System.Drawing.Graphics]::FromImage($splash)
$gs.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$gs.Clear([System.Drawing.Color]::Transparent)
Draw-Emblem -g $gs -cx ($S / 2) -cy ($S / 2) -R ([single]($S * 0.48)) -mono $false -disc $true -ring $true
$gs.Dispose()
$splashNodpiDir = Join-Path $res 'drawable-nodpi'
New-Item -ItemType Directory -Force -Path $splashNodpiDir | Out-Null
Save-Resized -srcBmp $splash -size 512 -destPath (Join-Path $splashNodpiDir 'chariva_splash.png') -bgBrush $null

# 4. Adaptive icon foreground & monochrome (108dp grid; keep all art inside 0.333*size half-width safe radius)
$fgSizes = @{ 'mdpi' = 108; 'hdpi' = 162; 'xhdpi' = 216; 'xxhdpi' = 324; 'xxxhdpi' = 432 }
foreach ($k in $fgSizes.Keys) {
    $sz = $fgSizes[$k]
    $fg = New-Object System.Drawing.Bitmap ($sz, $sz)
    $gf = [System.Drawing.Graphics]::FromImage($fg)
    $gf.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $gf.Clear([System.Drawing.Color]::Transparent)
    # R=0.285*sz -> outer ring at 0.285*0.96=0.274*sz (safe zone half-width = 0.333*sz)
    Draw-Emblem -g $gf -cx ($sz / 2) -cy ($sz / 2) -R ([single]($sz * 0.285)) -mono $false -disc $true -ring $true
    $gf.Dispose()
    $fg.Save((Join-Path $res "mipmap-$k\ic_launcher_foreground.png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $fg.Dispose()

    $mo = New-Object System.Drawing.Bitmap ($sz, $sz)
    $gmo = [System.Drawing.Graphics]::FromImage($mo)
    $gmo.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $gmo.Clear([System.Drawing.Color]::Transparent)
    Draw-Emblem -g $gmo -cx ($sz / 2) -cy ($sz / 2) -R ([single]($sz * 0.285)) -mono $true -disc $false -ring $false
    $gmo.Dispose()
    $mo.Save((Join-Path $res "mipmap-$k\ic_launcher_monochrome.png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $mo.Dispose()
}
$master.Dispose()
$splash.Dispose()

# 5. Adaptive icon XMLs and background drawable
$anydpi = Join-Path $res 'mipmap-anydpi-v26'
New-Item -ItemType Directory -Force -Path $anydpi | Out-Null
$adaptiveXml = @'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
'@
[System.IO.File]::WriteAllText((Join-Path $anydpi 'ic_launcher.xml'), $adaptiveXml, (New-Object System.Text.UTF8Encoding($false)))

$anydpi33 = Join-Path $res 'mipmap-anydpi-v33'
New-Item -ItemType Directory -Force -Path $anydpi33 | Out-Null
$adaptive33Xml = @'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
'@
[System.IO.File]::WriteAllText((Join-Path $anydpi33 'ic_launcher.xml'), $adaptive33Xml, (New-Object System.Text.UTF8Encoding($false)))

$bgDrawable = @'
<?xml version="1.0" encoding="utf-8"?>
<gradient xmlns:android="http://schemas.android.com/apk/res/android"
    android:type="linear"
    android:angle="135"
    android:startColor="#7A1F1F"
    android:centerColor="#5C1715"
    android:endColor="#380B0B" />
'@
[System.IO.File]::WriteAllText((Join-Path $res 'drawable\ic_launcher_background.xml'), $bgDrawable, (New-Object System.Text.UTF8Encoding($false)))

# 6. Splash backgrounds (pre-Android 12 and v21) with maroon heritage background + centered emblem
$launchXml = @'
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@drawable/ic_launcher_background" />
    <item>
        <bitmap
            android:gravity="center"
            android:src="@drawable/chariva_splash" />
    </item>
</layer-list>
'@
[System.IO.File]::WriteAllText((Join-Path $res 'drawable\launch_background.xml'), $launchXml, (New-Object System.Text.UTF8Encoding($false)))
[System.IO.File]::WriteAllText((Join-Path $res 'drawable-v21\launch_background.xml'), $launchXml, (New-Object System.Text.UTF8Encoding($false)))

# Base and night styles: maroon launch background + maroon NormalTheme for seamless handoff to WelcomePage
$baseStyles = @'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="LaunchTheme" parent="@android:style/Theme.Black.NoTitleBar">
        <item name="android:windowBackground">@drawable/launch_background</item>
    </style>
    <style name="NormalTheme" parent="@android:style/Theme.Black.NoTitleBar">
        <item name="android:windowBackground">#4A1414</item>
    </style>
</resources>
'@
[System.IO.File]::WriteAllText((Join-Path $res 'values\styles.xml'), $baseStyles, (New-Object System.Text.UTF8Encoding($false)))
[System.IO.File]::WriteAllText((Join-Path $res 'values-night\styles.xml'), $baseStyles, (New-Object System.Text.UTF8Encoding($false)))

# Android 12+ (API 31+) native splash screen attributes
foreach ($q in @('values-v31', 'values-night-v31')) {
    $d = Join-Path $res $q
    New-Item -ItemType Directory -Force -Path $d | Out-Null
    $st = @'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="LaunchTheme" parent="@android:style/Theme.Black.NoTitleBar">
        <item name="android:windowBackground">@drawable/launch_background</item>
        <item name="android:windowSplashScreenBackground">#4A1414</item>
        <item name="android:windowSplashScreenAnimatedIcon">@drawable/chariva_splash</item>
    </style>
    <style name="NormalTheme" parent="@android:style/Theme.Black.NoTitleBar">
        <item name="android:windowBackground">#4A1414</item>
    </style>
</resources>
'@
    [System.IO.File]::WriteAllText((Join-Path $d 'styles.xml'), $st, (New-Object System.Text.UTF8Encoding($false)))
}

Write-Output "Generated heritage icon assets."
Get-ChildItem $brandDir
Get-ChildItem "$res\mipmap-xxxhdpi"
