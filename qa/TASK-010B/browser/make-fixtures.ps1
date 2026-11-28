param([Parameter(Mandatory = $true)][string]$Dir)
Add-Type -AssemblyName System.Drawing
New-Item -ItemType Directory -Path $Dir -Force | Out-Null

function New-RoomPhoto([string]$Path, [string]$Format, [string]$Title, [System.Drawing.Color]$BgTop, [System.Drawing.Color]$BgBot) {
    $bmp = New-Object System.Drawing.Bitmap 960, 600
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush (
        (New-Object System.Drawing.Point 0, 0),
        (New-Object System.Drawing.Point 960, 600),
        $BgTop, $BgBot
    )
    $g.FillRectangle($brush, 0, 0, 960, 600)
    $cardBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(230, 255, 255, 255))
    $g.FillRectangle($cardBrush, 70, 80, 820, 440)
    $accentBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(37, 99, 235))
    $g.FillRectangle($accentBrush, 70, 80, 820, 16)
    $fontTitle = New-Object System.Drawing.Font ('Segoe UI', 28, [System.Drawing.FontStyle]::Bold)
    $fontSub = New-Object System.Drawing.Font ('Segoe UI', 16, [System.Drawing.FontStyle]::Regular)
    $textBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(15, 23, 42))
    $mutedBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(71, 85, 105))
    $g.DrawString("TroFinder Real Photo Fixture", $fontSub, $mutedBrush, 110, 145)
    $g.DrawString($Title, $fontTitle, $textBrush, 110, 200)
    $g.DrawString("960 x 600 px · Synthetic QA Asset", $fontSub, $mutedBrush, 110, 275)
    $g.Dispose()
    $fmt = if ($Format -eq 'jpeg') { [System.Drawing.Imaging.ImageFormat]::Jpeg } else { [System.Drawing.Imaging.ImageFormat]::Png }
    $bmp.Save($Path, $fmt)
    $bmp.Dispose()
}

New-RoomPhoto (Join-Path $Dir 'room-cover.jpg') 'jpeg' 'Studio Sang Trong - Anh Bia' ([System.Drawing.Color]::FromArgb(219, 234, 254)) ([System.Drawing.Color]::FromArgb(147, 197, 253))
New-RoomPhoto (Join-Path $Dir 'room-kitchen.png') 'png' 'Khong Gian Bep & Gac Lung' ([System.Drawing.Color]::FromArgb(209, 250, 229)) ([System.Drawing.Color]::FromArgb(110, 231, 183))
New-RoomPhoto (Join-Path $Dir 'room-balcony.jpg') 'jpeg' 'Ban Cong Thoang Mat' ([System.Drawing.Color]::FromArgb(254, 243, 199)) ([System.Drawing.Color]::FromArgb(252, 211, 77))

[IO.File]::WriteAllText((Join-Path $Dir 'invalid-notes.txt'), 'not an image file')
$oversizePath = Join-Path $Dir 'oversize.png'
$fs = [IO.File]::OpenWrite($oversizePath)
try {
    $pngSig = [byte[]]@(0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A)
    $fs.Write($pngSig, 0, $pngSig.Length)
    $buf = New-Object byte[] (5 * 1024 * 1024 + 4096)
    $fs.Write($buf, 0, $buf.Length)
} finally {
    $fs.Dispose()
}
Write-Output 'FIXTURES_CREATED_OK'
