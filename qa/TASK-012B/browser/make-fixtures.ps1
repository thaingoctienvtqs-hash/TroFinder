param(
    [Parameter(Mandatory = $true)][string]$MediaRoot,
    [Parameter(Mandatory = $true)][string]$Cover1,
    [Parameter(Mandatory = $true)][string]$Photo2,
    [Parameter(Mandatory = $true)][string]$Cover3
)
Add-Type -AssemblyName System.Drawing
New-Item -ItemType Directory -Path $MediaRoot -Force | Out-Null

function New-AdminFixturePhoto([string]$Path, [string]$Format, [string]$Heading, [string]$Sub, [System.Drawing.Color]$BgTop, [System.Drawing.Color]$BgBot) {
    $bmp = New-Object System.Drawing.Bitmap 960, 600
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush (
        (New-Object System.Drawing.Point 0, 0),
        (New-Object System.Drawing.Point 960, 600),
        $BgTop, $BgBot
    )
    $g.FillRectangle($brush, 0, 0, 960, 600)
    $cardBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(236, 255, 255, 255))
    $g.FillRectangle($cardBrush, 68, 76, 824, 448)
    $accentBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(37, 99, 235))
    $g.FillRectangle($accentBrush, 68, 76, 824, 14)
    $fontTitle = New-Object System.Drawing.Font ('Segoe UI', 28, [System.Drawing.FontStyle]::Bold)
    $fontSub = New-Object System.Drawing.Font ('Segoe UI', 16, [System.Drawing.FontStyle]::Regular)
    $textBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(15, 23, 42))
    $mutedBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(71, 85, 105))
    $g.DrawString("TroFinder Admin Moderation Asset", $fontSub, $mutedBrush, 108, 140)
    $g.DrawString($Heading, $fontTitle, $textBrush, 108, 196)
    $g.DrawString($Sub, $fontSub, $mutedBrush, 108, 270)
    $g.Dispose()
    $fmt = if ($Format -eq 'jpeg') { [System.Drawing.Imaging.ImageFormat]::Jpeg } else { [System.Drawing.Imaging.ImageFormat]::Png }
    $bmp.Save($Path, $fmt)
    $bmp.Dispose()
}

New-AdminFixturePhoto (Join-Path $MediaRoot $Cover1) 'jpeg' 'Phong Studio Co Gac Lung' 'Anh bia thuc te - 960x600' ([System.Drawing.Color]::FromArgb(219, 234, 254)) ([System.Drawing.Color]::FromArgb(147, 197, 253))
New-AdminFixturePhoto (Join-Path $MediaRoot $Photo2) 'png' 'Khu Vuc Bep & Ve Sinh Rieng' 'Anh album #2 - 960x600' ([System.Drawing.Color]::FromArgb(209, 250, 229)) ([System.Drawing.Color]::FromArgb(110, 231, 183))
New-AdminFixturePhoto (Join-Path $MediaRoot $Cover3) 'jpeg' 'Phong Tro Sinh Vien Lien Chieu' 'Anh bia phong cho duyet' ([System.Drawing.Color]::FromArgb(254, 243, 199)) ([System.Drawing.Color]::FromArgb(252, 211, 77))

Write-Output 'ADMIN_FIXTURE_PHOTOS_OK'
