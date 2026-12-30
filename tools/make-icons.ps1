# Builds the Pen Fight 3D app icons from icons/source-logo.png (user-provided logo).
# Usage:  powershell -NoProfile -ExecutionPolicy Bypass -File tools/make-icons.ps1
# Output: icons/icon-512.png, icon-192.png, icon-maskable-512.png, apple-touch-icon.png,
#         favicon.ico, splash.png + Android mipmaps under mobile/android/app/src/main/res
Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$icons = Join-Path $root 'icons'
New-Item -ItemType Directory -Force -Path $icons | Out-Null
$logoPath = Join-Path $icons 'source-logo.png'
if (-not (Test-Path $logoPath)) { throw "Missing logo: $logoPath" }

function New-Col([string]$hex, [int]$alpha = 255) {
  $c = [System.Drawing.ColorTranslator]::FromHtml($hex)
  return [System.Drawing.Color]::FromArgb($alpha, $c.R, $c.G, $c.B)
}

function New-LogoBitmap {
  $src = [System.Drawing.Bitmap]::FromFile($logoPath)
  # Crop to the visible artwork (alpha > 8), sampled every 2 px.
  $minX = $src.Width; $minY = $src.Height; $maxX = 0; $maxY = 0
  for ($y = 0; $y -lt $src.Height; $y += 2) {
    for ($x = 0; $x -lt $src.Width; $x += 2) {
      if ($src.GetPixel($x, $y).A -gt 8) {
        if ($x -lt $minX) { $minX = $x }
        if ($x -gt $maxX) { $maxX = $x }
        if ($y -lt $minY) { $minY = $y }
        if ($y -gt $maxY) { $maxY = $y }
      }
    }
  }
  $minX = [Math]::Max(0, $minX - 4); $minY = [Math]::Max(0, $minY - 4)
  $maxX = [Math]::Min($src.Width - 1, $maxX + 4); $maxY = [Math]::Min($src.Height - 1, $maxY + 4)
  $crop = New-Object System.Drawing.Rectangle $minX, $minY, ($maxX - $minX + 1), ($maxY - $minY + 1)
  $out = New-Object System.Drawing.Bitmap $crop.Width, $crop.Height, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($out)
  $g.DrawImage($src, (New-Object System.Drawing.Rectangle 0, 0, $crop.Width, $crop.Height), $crop, [System.Drawing.GraphicsUnit]::Pixel)
  $g.Dispose(); $src.Dispose()
  Write-Host "logo artwork: $($crop.Width)x$($crop.Height) (from $minX,$minY)"
  return $out
}

function Draw-Backdrop($g, [float]$size) {
  $rect = New-Object System.Drawing.RectangleF 0, 0, $size, $size
  $bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush -ArgumentList $rect, (New-Col '#1a4a41'), (New-Col '#050d0c'), 70.0
  $g.FillRectangle($bg, $rect); $bg.Dispose()

  # Neon glows echoing the three pens: blue left, green top, red right.
  function Add-Glow($g, [float]$cx, [float]$cy, [float]$r, [string]$hex, [int]$alpha) {
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $path.AddEllipse($cx - $r, $cy - $r, 2 * $r, 2 * $r)
    $brush = New-Object System.Drawing.Drawing2D.PathGradientBrush $path
    $brush.CenterColor = New-Col $hex $alpha
    $brush.SurroundColors = [System.Drawing.Color[]]@((New-Col $hex 0))
    $g.FillPath($brush, $path); $brush.Dispose(); $path.Dispose()
  }
  Add-Glow $g ($size * 0.16) ($size * 0.38) ($size * 0.52) '#2a7dff' 120
  Add-Glow $g ($size * 0.50) ($size * 0.12) ($size * 0.46) '#2fe55a' 90
  Add-Glow $g ($size * 0.86) ($size * 0.40) ($size * 0.52) '#ff3b30' 120
  Add-Glow $g ($size * 0.50) ($size * 0.55) ($size * 0.50) '#ffd643' 45
}

function Draw-Icon([int]$size, [string]$path, [double]$logoWidth, [switch]$Transparent) {
  $logo = New-LogoBitmap
  $bmp = New-Object System.Drawing.Bitmap $size, $size, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
  if (-not $Transparent) { Draw-Backdrop $g $size }

  $w = $size * $logoWidth
  $h = $w * $logo.Height / $logo.Width
  # Soft dark shadow under the logo for depth
  $shadowBrush = New-Object System.Drawing.SolidBrush (New-Col '#000000' 110)
  $g.FillEllipse($shadowBrush, [float](($size - $w * 0.92) / 2), [float](($size + $h * 0.5) / 2 - $h * 0.10), [float]($w * 0.92), [float]($h * 0.24))
  $shadowBrush.Dispose()

  $dst = New-Object System.Drawing.Rectangle ([int](($size - $w) / 2)), ([int](($size - $h) / 2)), ([int]$w), ([int]$h)
  $attr = New-Object System.Drawing.Imaging.ImageAttributes
  $attr.SetWrapMode([System.Drawing.Drawing2D.WrapMode]::TileFlipXY)
  $g.DrawImage($logo, $dst, 0, 0, $logo.Width, $logo.Height, [System.Drawing.GraphicsUnit]::Pixel, $attr)
  $attr.Dispose(); $g.Dispose(); $logo.Dispose()
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  Write-Output "icon $path ($size px)"
}

# --- App icons ---------------------------------------------------------------
Draw-Icon 1024 (Join-Path $icons 'icon.png') 0.92
Draw-Icon 512 (Join-Path $icons 'icon-512.png') 0.92
Draw-Icon 192 (Join-Path $icons 'icon-192.png') 0.92
# Maskable: artwork kept inside the central 80% safe zone.
Draw-Icon 512 (Join-Path $icons 'icon-maskable-512.png') 0.80
# iOS applies its own mask; opaque square, logo a bit smaller.
Draw-Icon 180 (Join-Path $icons 'apple-touch-icon.png') 0.84
# Android launcher mipmaps generated at 1024 then scaled by Gradle; keep 1024 master.
Copy-Item (Join-Path $icons 'icon.png') (Join-Path $icons 'icon-1024.png') -Force

# --- Splash (2732x2732, Capacitor default) ------------------------------------
$splash = Join-Path $icons 'splash.png'
$logo = New-LogoBitmap
$sSize = 2732
$bmp = New-Object System.Drawing.Bitmap $sSize, $sSize, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
Draw-Backdrop $g $sSize
$w = $sSize * 0.62
$h = $w * $logo.Height / $logo.Width
$dst = New-Object System.Drawing.Rectangle ([int](($sSize - $w) / 2)), ([int](($sSize - $h) / 2)), ([int]$w), ([int]$h)
$attr = New-Object System.Drawing.Imaging.ImageAttributes
$attr.SetWrapMode([System.Drawing.Drawing2D.WrapMode]::TileFlipXY)
$g.DrawImage($logo, $dst, 0, 0, $logo.Width, $logo.Height, [System.Drawing.GraphicsUnit]::Pixel, $attr)
$attr.Dispose(); $g.Dispose(); $logo.Dispose()
$bmp.Save($splash, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
Write-Output "splash $splash"

# --- Windows .ico (PNG-compressed entries: 256, 128, 64, 48, 32, 16) ---------
$icoSizes = @(256, 128, 64, 48, 32, 16)
$entries = @()
foreach ($s in $icoSizes) {
  $tmp = Join-Path $env:TEMP ("penfight-ico-$s.png")
  Draw-Icon $s $tmp 0.94
  $entries += [pscustomobject]@{ Size = $s; Bytes = [System.IO.File]::ReadAllBytes($tmp) }
  Remove-Item $tmp -Force
}
$icoPath = Join-Path $icons 'favicon.ico'
$fs = [System.IO.File]::Create($icoPath)
$bw = New-Object System.IO.BinaryWriter $fs
$bw.Write([uint16]0); $bw.Write([uint16]1); $bw.Write([uint16]$entries.Count)
$offset = 6 + 16 * $entries.Count
foreach ($e in $entries) {
  $dim = 0
  if ($e.Size -lt 256) { $dim = $e.Size }
  $bw.Write([byte]$dim)
  $bw.Write([byte]$dim)
  $bw.Write([byte]0); $bw.Write([byte]0)
  $bw.Write([uint16]1); $bw.Write([uint16]32)
  $bw.Write([uint32]$e.Bytes.Length); $bw.Write([uint32]$offset)
  $offset += $e.Bytes.Length
}
foreach ($e in $entries) { $bw.Write($e.Bytes) }
$bw.Flush(); $bw.Dispose(); $fs.Dispose()
Write-Output "ico $icoPath ($($entries.Count) sizes)"

# --- Android mipmaps (if the Capacitor project exists) ------------------------
$res = Join-Path $root 'mobile\android\app\src\main\res'
if (Test-Path $res) {
  $dens = @{ 'mdpi' = 48; 'hdpi' = 72; 'xhdpi' = 96; 'xxhdpi' = 144; 'xxxhdpi' = 192 }
  foreach ($d in $dens.Keys) {
    $dir = Join-Path $res "mipmap-$d"
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $tmp = Join-Path $env:TEMP "penfight-mip-$d.png"
    Draw-Icon $dens[$d] $tmp 0.92
    Copy-Item $tmp (Join-Path $dir 'ic_launcher.png') -Force
    Draw-Icon $dens[$d] $tmp 0.80
    Copy-Item $tmp (Join-Path $dir 'ic_launcher_round.png') -Force
    Draw-Icon $dens[$d] $tmp 0.80
    Copy-Item $tmp (Join-Path $dir 'ic_launcher_foreground.png') -Force
    Remove-Item $tmp -Force
  }
  Write-Output "android mipmaps updated in $res"
}
