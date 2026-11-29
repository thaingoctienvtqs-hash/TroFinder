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
    $cardBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(236, 255, 255, 255))
    $g.FillRectangle($cardBrush, 68, 76, 824, 448)
    $accentBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(37, 99, 235))
    $g.FillRectangle($accentBrush, 68, 76, 824, 14)
    $fontTitle = New-Object System.Drawing.Font ('Segoe UI', 26, [System.Drawing.FontStyle]::Bold)
    $fontSub = New-Object System.Drawing.Font ('Segoe UI', 15, [System.Drawing.FontStyle]::Regular)
    $textBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(15, 23, 42))
    $mutedBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(71, 85, 105))
    $g.DrawString('TroFinder QA Photo Asset', $fontSub, $mutedBrush, 108, 138)
    $g.DrawString($Title, $fontTitle, $textBrush, 108, 194)
    $g.DrawString('960 x 600 px · Da Nang Rental Showcase', $fontSub, $mutedBrush, 108, 266)
    $g.Dispose()
    $fmt = if ($Format -eq 'jpeg') { [System.Drawing.Imaging.ImageFormat]::Jpeg } else { [System.Drawing.Imaging.ImageFormat]::Png }
    $bmp.Save($Path, $fmt)
    $bmp.Dispose()
}

New-RoomPhoto (Join-Path $Dir 'room-1-anh-bia-tong-quan.jpg') 'jpeg' 'Khong Gian Chinh & Anh Sang' ([System.Drawing.Color]::FromArgb(219, 234, 254)) ([System.Drawing.Color]::FromArgb(147, 197, 253))
New-RoomPhoto (Join-Path $Dir 'room-2-gac-lung-sang-sua-ten-tap-tin-rat-dai-de-kiem-tra-cat-chuoi-ellipsis-khong-vo-giao-dien-tren-card.png') 'png' 'Gac Lung & Ke Do Thong Minh' ([System.Drawing.Color]::FromArgb(209, 250, 229)) ([System.Drawing.Color]::FromArgb(110, 231, 183))
New-RoomPhoto (Join-Path $Dir 'room-3-khu-bep-tien-nghi.jpg') 'jpeg' 'Khu Bep Rieng & Tu Lanh' ([System.Drawing.Color]::FromArgb(254, 243, 199)) ([System.Drawing.Color]::FromArgb(252, 211, 77))
New-RoomPhoto (Join-Path $Dir 'room-4-ban-cong-thoang-mat.png') 'png' 'Ban Cong Phoi Do & Cay Xanh' ([System.Drawing.Color]::FromArgb(224, 231, 255)) ([System.Drawing.Color]::FromArgb(165, 180, 252))
New-RoomPhoto (Join-Path $Dir 'room-5-nha-ve-sinh-rieng.jpg') 'jpeg' 'Ve Sinh Rieng & May Nuoc Nong' ([System.Drawing.Color]::FromArgb(252, 231, 243)) ([System.Drawing.Color]::FromArgb(244, 114, 182))
New-RoomPhoto (Join-Path $Dir 'room-6-vuot-gioi-han.jpg') 'jpeg' 'Anh Thu 6 Vuot Gioi Han' ([System.Drawing.Color]::FromArgb(241, 245, 249)) ([System.Drawing.Color]::FromArgb(148, 163, 184))

[IO.File]::WriteAllText((Join-Path $Dir 'invalid-notes.txt'), 'not an image file')
[IO.File]::WriteAllBytes((Join-Path $Dir 'fake-webp.webp'), [byte[]]@(0x52, 0x49, 0x46, 0x46, 0x10, 0x00, 0x00, 0x00, 0x57, 0x45, 0x42, 0x50))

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
Write-Output 'TASK015_FIXTURES_OK'
