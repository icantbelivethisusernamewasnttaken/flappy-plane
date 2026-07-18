Add-Type -AssemblyName System.Drawing

function New-Icon {
  param(
    [int]$Size,
    [double]$SafeZoneRatio,  # fraction of size the artwork is drawn within (1.0 = full bleed, 0.6 = maskable-safe)
    [string]$OutPath
  )

  $bmp = New-Object System.Drawing.Bitmap $Size, $Size
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.Clear([System.Drawing.Color]::Transparent)

  $navy = [System.Drawing.Color]::FromArgb(255, 10, 16, 33)
  $navy2 = [System.Drawing.Color]::FromArgb(255, 20, 32, 66)
  $amber = [System.Drawing.Color]::FromArgb(255, 255, 178, 56)
  $white = [System.Drawing.Color]::FromArgb(255, 233, 235, 238)
  $bellyShade = [System.Drawing.Color]::FromArgb(255, 195, 200, 207)

  # background: rounded square with a subtle vertical gradient
  $bgRect = New-Object System.Drawing.Rectangle 0, 0, $Size, $Size
  $bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($bgRect, $navy2, $navy, 90)
  $radius = [int]($Size * 0.22)
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = $radius * 2
  $path.AddArc(0, 0, $d, $d, 180, 90)
  $path.AddArc($Size - $d, 0, $d, $d, 270, 90)
  $path.AddArc($Size - $d, $Size - $d, $d, $d, 0, 90)
  $path.AddArc(0, $Size - $d, $d, $d, 90, 90)
  $path.CloseFigure()
  $g.FillPath($bgBrush, $path)

  # amber radar sweep dot, upper area, for brand accent
  $dotR = $Size * 0.028
  $dotX = $Size * 0.755
  $dotY = $Size * 0.235
  $amberBrush = New-Object System.Drawing.SolidBrush($amber)
  $g.FillEllipse($amberBrush, [float]($dotX - $dotR), [float]($dotY - $dotR), [float]($dotR * 2), [float]($dotR * 2))

  # --- plane silhouette, centered within the safe zone ---
  $cx = $Size / 2.0
  $cy = $Size / 2.0
  $s = ($Size * $SafeZoneRatio) / 64.0   # local unit scale (design drawn on a ~64-unit grid)

  function P([double]$ux, [double]$uy) {
    New-Object System.Drawing.PointF ([float]($cx + $ux * $s)), ([float]($cy + $uy * $s))
  }

  # fuselage (pointing right, slight upward tilt)
  $fuselage = @(
    (P 30 0), (P 22 -9), (P -26 -7), (P -32 0), (P -26 7), (P 22 9)
  )
  $whiteBrush = New-Object System.Drawing.SolidBrush($white)
  $g.FillPolygon($whiteBrush, $fuselage)

  # belly shade
  $belly = @( (P -24 5), (P 0 9), (P 26 2), (P 24 7), (P -24 8) )
  $bellyBrush = New-Object System.Drawing.SolidBrush($bellyShade)
  $g.FillPolygon($bellyBrush, $belly)

  # tail fin
  $navyBrush = New-Object System.Drawing.SolidBrush($navy)
  $tail = @( (P -24 -1), (P -36 -19), (P -27 -19), (P -16 -2) )
  $g.FillPolygon($navyBrush, $tail)

  # wing
  $wing = @( (P -2 6), (P -20 22), (P -6 22), (P 8 7) )
  $wingBrush = New-Object System.Drawing.SolidBrush($bellyShade)
  $g.FillPolygon($wingBrush, $wing)

  # cockpit stripe
  $pen = New-Object System.Drawing.Pen($navy, [float](1.8 * $s))
  $g.DrawLine($pen, (P -26 -1.5), (P 26 -1.5))

  $g.Dispose()
  $bmp.Save($OutPath, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
}

$dir = Split-Path -Parent $MyInvocation.MyCommand.Path

New-Icon -Size 192 -SafeZoneRatio 0.92 -OutPath (Join-Path $dir "icon-192.png")
New-Icon -Size 512 -SafeZoneRatio 0.92 -OutPath (Join-Path $dir "icon-512.png")
New-Icon -Size 512 -SafeZoneRatio 0.62 -OutPath (Join-Path $dir "icon-512-maskable.png")
New-Icon -Size 180 -SafeZoneRatio 0.90 -OutPath (Join-Path $dir "apple-touch-icon.png")

Write-Output "Icons generated in $dir"
