# PAMANA Map 01A Clean Rebuild — Asset Slicer, Terrain Foundation Cleaner & Organizer
# Source (READ-ONLY): C:\Users\ADMIN\Documents\Pamana Game Assets\1st A Map Assets
# Terrain Foundation (READ-ONLY): uploaded media_1795663784239_6aeca442.jpg (1024x900)
# Target Project: C:\Users\ADMIN\.gemini\antigravity\scratch\PAMANA_Godot4_v2\art\map01a
# NOTE: Zero legacy character sprites included (new character sprite sheets arrive later).

Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = "Stop"

Add-Type -TypeDefinition @"
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Text;
using System.Runtime.InteropServices;

public static class Map01AEnhancer {
    public static void EnhanceTerrain(Bitmap bmp) {
        int w = bmp.Width, h = bmp.Height;
        var bd = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
        int stride = Math.Abs(bd.Stride);
        byte[] src = new byte[stride * h];
        byte[] tmp = new byte[stride * h];
        byte[] dst = new byte[stride * h];
        Marshal.Copy(bd.Scan0, src, 0, src.Length);
        Array.Copy(src, tmp, src.Length);
        Array.Copy(src, dst, src.Length);
        for (int y = 0; y < h; y++) {
            int row = y * stride;
            for (int x = 2; x < w - 2; x++) {
                int o = row + x * 4;
                if (src[o + 3] < 245) continue;
                for (int c = 0; c < 3; c++)
                    tmp[o + c] = (byte)((src[o - 8 + c] + src[o - 4 + c] + src[o + c] + src[o + 4 + c] + src[o + 8 + c]) / 5);
            }
        }
        int s2 = stride * 2;
        for (int y = 2; y < h - 2; y++) {
            int row = y * stride;
            for (int x = 2; x < w - 2; x++) {
                int o = row + x * 4;
                if (src[o + 3] < 250) continue;
                if (src[o - s2 + 3] < 250 || src[o + s2 + 3] < 250 || src[o - 8 + 3] < 250 || src[o + 8 + 3] < 250) continue;
                for (int c = 0; c < 3; c++) {
                    int bl = (tmp[o - s2 + c] + tmp[o - stride + c] + tmp[o + c] + tmp[o + stride + c] + tmp[o + s2 + c]) / 5;
                    int val = (int)Math.Round(src[o + c] + 0.95 * (src[o + c] - bl));
                    if (val < 0) val = 0; else if (val > 255) val = 255;
                    dst[o + c] = (byte)val;
                }
            }
        }
        Marshal.Copy(dst, 0, bd.Scan0, dst.Length);
        bmp.UnlockBits(bd);
    }

    public static void DrawSignLabel(string pngPath, float xFrac, float yFrac, float wFrac, float hFrac, string text, float ptSize) {
        byte[] bytes = System.IO.File.ReadAllBytes(pngPath);
        using (var ms = new System.IO.MemoryStream(bytes))
        using (var orig = new Bitmap(ms))
        using (var dst = new Bitmap(orig.Width, orig.Height, PixelFormat.Format32bppArgb)) {
            using (var g = Graphics.FromImage(dst)) {
                g.DrawImage(orig, 0, 0, orig.Width, orig.Height);
                g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
                g.SmoothingMode = SmoothingMode.HighQuality;
                var rect = new RectangleF(orig.Width * xFrac, orig.Height * yFrac, orig.Width * wFrac, orig.Height * hFrac);
                var sf = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center };
                using (var font = new Font("Segoe UI", ptSize, FontStyle.Bold, GraphicsUnit.Pixel))
                using (var shadow = new SolidBrush(Color.FromArgb(140, 255, 224, 165)))
                using (var ink = new SolidBrush(Color.FromArgb(255, 48, 22, 8))) {
                    g.DrawString(text, font, shadow, new RectangleF(rect.X + 0.8f, rect.Y + 0.8f, rect.Width, rect.Height), sf);
                    g.DrawString(text, font, ink, rect, sf);
                }
            }
            dst.Save(pngPath, ImageFormat.Png);
        }
    }
}
"@ -ReferencedAssemblies System.Drawing

$srcRoot = "C:\Users\ADMIN\Documents\Pamana Game Assets\1st A Map Assets"
$genTerrainSrc = "C:\Users\ADMIN\.gemini\antigravity\brain\0b9e59f0-6267-4b6c-88c8-9dfbba8541c1\map01a_terrain_gen_1795692757395.jpg"
$refTerrainSrc = "C:\Users\ADMIN\.gemini\antigravity\brain\29da8c95-25ca-4a46-9a8d-335436e2456f\.user_uploaded\media_1795663784239_6aeca442.jpg"
$terrainSrc = if (Test-Path $genTerrainSrc) { $genTerrainSrc } else { $refTerrainSrc }
$projRoot = "C:\Users\ADMIN\.gemini\antigravity\scratch\PAMANA_Godot4_v2"
$outRoot = Join-Path $projRoot "art\map01a"
$toolsDir = Join-Path $projRoot "tools"

foreach ($d in @(
    "01_terrain", "01_terrain\scatter",
    "02_roads",
    "03_structures",
    "04_soil_plots",
    "05_crops", "05_crops\icons",
    "06_fences_gates",
    "07_vegetation",
    "08_well_water",
    "09_props",
    "10_interior",
    "11_tools_items",
    "12_animals",
    "14_vfx"
)) {
    $full = Join-Path $outRoot $d
    if (-not (Test-Path $full)) { New-Item -ItemType Directory -Path $full -Force | Out-Null }
}
if (-not (Test-Path $toolsDir)) { New-Item -ItemType Directory -Path $toolsDir -Force | Out-Null }

$script:bitmapCache = @{}

function Get-Sheet([string]$relPath) {
    $full = Join-Path $srcRoot $relPath
    if (-not $script:bitmapCache.ContainsKey($full)) {
        if (-not (Test-Path $full)) { throw "Missing source file: $full" }
        $raw = [System.Drawing.Bitmap]::new($full)
        $bmp = New-Object System.Drawing.Bitmap($raw.Width, $raw.Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.DrawImage($raw, 0, 0, $raw.Width, $raw.Height)
        $g.Dispose(); $raw.Dispose()
        $script:bitmapCache[$full] = $bmp
    }
    return $script:bitmapCache[$full]
}

function Get-PixelData([System.Drawing.Bitmap]$bmp) {
    $rect = [System.Drawing.Rectangle]::new(0, 0, $bmp.Width, $bmp.Height)
    $data = $bmp.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadOnly, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $stride = $data.Stride
    $bytes = New-Object byte[] ($stride * $bmp.Height)
    [System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $bytes, 0, $bytes.Length)
    $bmp.UnlockBits($data)
    return @{ Bytes = $bytes; Stride = $stride; W = $bmp.Width; H = $bmp.Height }
}

function Find-RowBands([System.Drawing.Bitmap]$bmp, [int]$alphaThresh = 36, [int]$minGap = 4, [int]$minHeight = 8) {
    $pd = Get-PixelData $bmp
    $w = $pd.W; $h = $pd.H; $stride = $pd.Stride; $bytes = $pd.Bytes
    $rows = New-Object System.Collections.Generic.List[object]
    $inRun = $false; $rStart = 0; $gap = 0; $lastOn = 0
    for ($y = 0; $y -lt $h; $y++) {
        $base = $y * $stride; $on = $false
        for ($x = 0; $x -lt $w; $x++) {
            if ($bytes[$base + $x * 4 + 3] -ge $alphaThresh) { $on = $true; break }
        }
        if ($on) { if (-not $inRun) { $inRun = $true; $rStart = $y }; $lastOn = $y; $gap = 0 }
        elseif ($inRun) { $gap++; if ($gap -gt $minGap) { if (($lastOn - $rStart + 1) -ge $minHeight) { $rows.Add(@($rStart, $lastOn)) }; $inRun = $false } }
    }
    if ($inRun -and (($lastOn - $rStart + 1) -ge $minHeight)) { $rows.Add(@($rStart, $lastOn)) }
    return ,$rows.ToArray()
}

function Find-ColRuns([System.Drawing.Bitmap]$bmp, [int]$y0, [int]$y1, [int]$alphaThresh = 36, [int]$minGap = 6, [int]$minWidth = 6) {
    $pd = Get-PixelData $bmp
    $w = $pd.W; $stride = $pd.Stride; $bytes = $pd.Bytes
    $y0 = [Math]::Max(0, $y0); $y1 = [Math]::Min($pd.H - 1, $y1)
    $cols = New-Object System.Collections.Generic.List[object]
    $inRun = $false; $cStart = 0; $gap = 0; $lastOn = 0
    for ($x = 0; $x -lt $w; $x++) {
        $on = $false
        for ($y = $y0; $y -le $y1; $y++) {
            if ($bytes[$y * $stride + $x * 4 + 3] -ge $alphaThresh) { $on = $true; break }
        }
        if ($on) { if (-not $inRun) { $inRun = $true; $cStart = $x }; $lastOn = $x; $gap = 0 }
        elseif ($inRun) { $gap++; if ($gap -gt $minGap) { if (($lastOn - $cStart + 1) -ge $minWidth) { $cols.Add(@($cStart, $lastOn)) }; $inRun = $false } }
    }
    if ($inRun -and (($lastOn - $cStart + 1) -ge $minWidth)) { $cols.Add(@($cStart, $lastOn)) }
    return ,$cols.ToArray()
}

function Get-TightBox([System.Drawing.Bitmap]$bmp, [int]$x0, [int]$y0, [int]$x1, [int]$y1, [int]$alphaThresh = 32) {
    $pd = Get-PixelData $bmp
    $x0 = [Math]::Max(0, $x0); $y0 = [Math]::Max(0, $y0)
    $x1 = [Math]::Min($pd.W - 1, $x1); $y1 = [Math]::Min($pd.H - 1, $y1)
    $stride = $pd.Stride; $bytes = $pd.Bytes
    $minX = $x1; $minY = $y1; $maxX = $x0; $maxY = $y0; $found = $false
    for ($y = $y0; $y -le $y1; $y++) {
        $base = $y * $stride
        for ($x = $x0; $x -le $x1; $x++) {
            if ($bytes[$base + $x * 4 + 3] -ge $alphaThresh) {
                $found = $true
                if ($x -lt $minX) { $minX = $x }
                if ($x -gt $maxX) { $maxX = $x }
                if ($y -lt $minY) { $minY = $y }
                if ($y -gt $maxY) { $maxY = $y }
            }
        }
    }
    if (-not $found) { return [System.Drawing.Rectangle]::new($x0, $y0, [Math]::Max(1, $x1 - $x0 + 1), [Math]::Max(1, $y1 - $y0 + 1)) }
    return [System.Drawing.Rectangle]::new($minX, $minY, $maxX - $minX + 1, $maxY - $minY + 1)
}

function Resize-Clean([System.Drawing.Bitmap]$src, [System.Drawing.Rectangle]$srcRect, [int]$outW, [int]$outH, [bool]$keepAspect = $true, [string]$align = "center", [bool]$binarizeAlpha = $true, [bool]$forceOpaque = $false) {
    $dst = New-Object System.Drawing.Bitmap($outW, $outH, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($dst)
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
    $ia = New-Object System.Drawing.Imaging.ImageAttributes
    $ia.SetWrapMode([System.Drawing.Drawing2D.WrapMode]::TileFlipXY)

    if ($keepAspect) {
        $scale = [Math]::Min($outW / [double]$srcRect.Width, $outH / [double]$srcRect.Height)
        $dw = [Math]::Max(1, [int][Math]::Round($srcRect.Width * $scale))
        $dh = [Math]::Max(1, [int][Math]::Round($srcRect.Height * $scale))
        $dx = [int][Math]::Floor(($outW - $dw) / 2.0)
        $dy = if ($align -eq "bottom") { $outH - $dh } else { [int][Math]::Floor(($outH - $dh) / 2.0) }
        $destRect = [System.Drawing.Rectangle]::new($dx, $dy, $dw, $dh)
    } else {
        $destRect = [System.Drawing.Rectangle]::new(0, 0, $outW, $outH)
    }
    $g.DrawImage($src, $destRect, $srcRect.X, $srcRect.Y, $srcRect.Width, $srcRect.Height, [System.Drawing.GraphicsUnit]::Pixel, $ia)
    $ia.Dispose(); $g.Dispose()

    if ($binarizeAlpha -or $forceOpaque) {
        $rect = [System.Drawing.Rectangle]::new(0, 0, $outW, $outH)
        $data = $dst.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadWrite, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $len = $data.Stride * $outH
        $buf = New-Object byte[] $len
        [System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $buf, 0, $len)
        for ($i = 0; $i -lt $len; $i += 4) {
            if ($forceOpaque) { $buf[$i + 3] = 255 }
            else {
                $a = $buf[$i + 3]
                if ($a -lt 96) { $buf[$i] = 0; $buf[$i+1] = 0; $buf[$i+2] = 0; $buf[$i+3] = 0 }
                elseif ($a -lt 160) { $buf[$i + 3] = 210 }
                else { $buf[$i + 3] = 255 }
            }
        }
        [System.Runtime.InteropServices.Marshal]::Copy($buf, 0, $data.Scan0, $len)
        $dst.UnlockBits($data)
    }
    return $dst
}

function Save-SpriteFitWidth([System.Drawing.Bitmap]$src, [int]$x0, [int]$y0, [int]$x1, [int]$y1, [int]$targetW, [string]$relOut, [int]$maxH = 0) {
    $box = Get-TightBox $src $x0 $y0 $x1 $y1 32
    $scale = $targetW / [double]$box.Width
    $targetH = [Math]::Max(8, [int][Math]::Round($box.Height * $scale))
    if ($maxH -gt 0 -and $targetH -gt $maxH) {
        $scale = $maxH / [double]$box.Height
        $targetH = $maxH
        $targetW = [Math]::Max(8, [int][Math]::Round($box.Width * $scale))
    }
    $out = Resize-Clean $src $box $targetW $targetH $false "center" $true $false
    $out.Save((Join-Path $outRoot $relOut), [System.Drawing.Imaging.ImageFormat]::Png)
    $out.Dispose()
}

function Save-SpriteFixedBox([System.Drawing.Bitmap]$src, [int]$x0, [int]$y0, [int]$x1, [int]$y1, [int]$outW, [int]$outH, [string]$relOut, [string]$align = "bottom", [bool]$tight = $true) {
    $box = if ($tight) { Get-TightBox $src $x0 $y0 $x1 $y1 32 } else { [System.Drawing.Rectangle]::new($x0, $y0, $x1 - $x0 + 1, $y1 - $y0 + 1) }
    $out = Resize-Clean $src $box $outW $outH $true $align $true $false
    $out.Save((Join-Path $outRoot $relOut), [System.Drawing.Imaging.ImageFormat]::Png)
    $out.Dispose()
}

function Copy-InsetTileToAtlas([System.Drawing.Bitmap]$atlas, [int]$col, [int]$row, [System.Drawing.Bitmap]$src, [System.Drawing.Rectangle]$box, [int]$insetX = 4, [int]$insetY = 4) {
    $ix = [Math]::Min($insetX, [int]($box.Width / 4))
    $iy = [Math]::Min($insetY, [int]($box.Height / 4))
    $crop = [System.Drawing.Rectangle]::new($box.X + $ix, $box.Y + $iy, [Math]::Max(8, $box.Width - 2 * $ix), [Math]::Max(8, $box.Height - 2 * $iy))
    $tile = Resize-Clean $src $crop 32 32 $false "center" $false $true
    $g = [System.Drawing.Graphics]::FromImage($atlas)
    $g.DrawImage($tile, $col * 32, $row * 32, 32, 32)
    $g.Dispose(); $tile.Dispose()
}

Write-Host "[0/13] Preparing User Terrain Foundation PNG (1024x900) with outer black flood-keying..."
$rawT = [System.Drawing.Bitmap]::new($terrainSrc)
$tw = $rawT.Width; $th = $rawT.Height
$tBmp = New-Object System.Drawing.Bitmap($tw, $th, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$gt = [System.Drawing.Graphics]::FromImage($tBmp)
$gt.DrawImage($rawT, 0, 0, $tw, $th)
$gt.Dispose(); $rawT.Dispose()

$tRect = [System.Drawing.Rectangle]::new(0, 0, $tw, $th)
$tData = $tBmp.LockBits($tRect, [System.Drawing.Imaging.ImageLockMode]::ReadWrite, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$tStride = $tData.Stride
$tBuf = New-Object byte[] ($tStride * $th)
[System.Runtime.InteropServices.Marshal]::Copy($tData.Scan0, $tBuf, 0, $tBuf.Length)

# BFS flood-fill from outer border removing ONLY contiguous near-black void pixels
$visited = New-Object bool[] ($tw * $th)
$q = New-Object System.Collections.Generic.Queue[int]
for ($x = 0; $x -lt $tw; $x++) {
    foreach ($y in @(0, ($th - 1))) {
        $idx = $y * $tw + $x; $o = $y * $tStride + $x * 4
        if ($tBuf[$o] -le 24 -and $tBuf[$o+1] -le 24 -and $tBuf[$o+2] -le 24) { $visited[$idx] = $true; $q.Enqueue($idx) }
    }
}
for ($y = 0; $y -lt $th; $y++) {
    foreach ($x in @(0, ($tw - 1))) {
        $idx = $y * $tw + $x; $o = $y * $tStride + $x * 4
        if (-not $visited[$idx] -and $tBuf[$o] -le 24 -and $tBuf[$o+1] -le 24 -and $tBuf[$o+2] -le 24) { $visited[$idx] = $true; $q.Enqueue($idx) }
    }
}
while ($q.Count -gt 0) {
    $cur = $q.Dequeue()
    $cx = $cur % $tw; $cy = [int][Math]::Floor($cur / $tw)
    $o = $cy * $tStride + $cx * 4
    $tBuf[$o] = 0; $tBuf[$o+1] = 0; $tBuf[$o+2] = 0; $tBuf[$o+3] = 0
    if ($cx -gt 0) { $n = $cur - 1; if (-not $visited[$n]) { $no = $o - 4; if ($tBuf[$no] -le 28 -and $tBuf[$no+1] -le 28 -and $tBuf[$no+2] -le 28) { $visited[$n] = $true; $q.Enqueue($n) } } }
    if ($cx -lt ($tw - 1)) { $n = $cur + 1; if (-not $visited[$n]) { $no = $o + 4; if ($tBuf[$no] -le 28 -and $tBuf[$no+1] -le 28 -and $tBuf[$no+2] -le 28) { $visited[$n] = $true; $q.Enqueue($n) } } }
    if ($cy -gt 0) { $n = $cur - $tw; if (-not $visited[$n]) { $no = $o - $tStride; if ($tBuf[$no] -le 28 -and $tBuf[$no+1] -le 28 -and $tBuf[$no+2] -le 28) { $visited[$n] = $true; $q.Enqueue($n) } } }
    if ($cy -lt ($th - 1)) { $n = $cur + $tw; if (-not $visited[$n]) { $no = $o + $tStride; if ($tBuf[$no] -le 28 -and $tBuf[$no+1] -le 28 -and $tBuf[$no+2] -le 28) { $visited[$n] = $true; $q.Enqueue($n) } } }
}
for ($y = 1; $y -lt ($th - 1); $y++) {
    for ($x = 1; $x -lt ($tw - 1); $x++) {
        $o = $y * $tStride + $x * 4
        if ($tBuf[$o+3] -gt 0) {
            $maxC = [Math]::Max($tBuf[$o], [Math]::Max($tBuf[$o+1], $tBuf[$o+2]))
            if ($maxC -le 48) {
                $nearTrans = ($tBuf[$o-4+3] -eq 0) -or ($tBuf[$o+4+3] -eq 0) -or ($tBuf[$o-$tStride+3] -eq 0) -or ($tBuf[$o+$tStride+3] -eq 0)
                if ($nearTrans) { $tBuf[$o+3] = 0 }
            }
        }
    }
}
[System.Runtime.InteropServices.Marshal]::Copy($tBuf, 0, $tData.Scan0, $tBuf.Length)
$tBmp.UnlockBits($tData)

$isMinX = $tw; $isMinY = $th; $isMaxX = -1; $isMaxY = -1
for ($y = 0; $y -lt $th; $y++) {
    $rOff = $y * $tStride
    for ($x = 0; $x -lt $tw; $x++) {
        if ($tBuf[$rOff + $x * 4 + 3] -gt 20) {
            if ($x -lt $isMinX) { $isMinX = $x }; if ($x -gt $isMaxX) { $isMaxX = $x }
            if ($y -lt $isMinY) { $isMinY = $y }; if ($y -gt $isMaxY) { $isMaxY = $y }
        }
    }
}
$srcRect = if ($isMaxX -gt $isMinX -and $isMaxY -gt $isMinY) {
    [System.Drawing.Rectangle]::new($isMinX, $isMinY, $isMaxX - $isMinX + 1, $isMaxY - $isMinY + 1)
} else {
    [System.Drawing.Rectangle]::new(0, 0, $tw, $th)
}
$dstRect = if ($terrainSrc -eq $genTerrainSrc) {
    [System.Drawing.Rectangle]::new(8, 10, 2034, 1778)
} else {
    [System.Drawing.Rectangle]::new(0, 0, 2048, 1800)
}

$up1 = New-Object System.Drawing.Bitmap(2048, 1800, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g1 = [System.Drawing.Graphics]::FromImage($up1)
$g1.Clear([System.Drawing.Color]::Transparent)
$g1.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g1.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
$g1.DrawImage($tBmp, $dstRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)
$g1.Dispose(); $tBmp.Dispose()
[Map01AEnhancer]::EnhanceTerrain($up1)
$up1.Save((Join-Path $outRoot "01_terrain\map01a_terrain_foundation.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$up1.Dispose()

Write-Host "[1/13] Slicing Category 01 & 02 — Seamless Backdrop Grass & Scatter..."
$s01Base = Get-Sheet "Category 01 — Complete Ground & Terrain Collection\360baef5-668a-4b2c-9a31-329fbdd91b01.png"
$r01Base = Find-RowBands $s01Base 36 6 20
$c01R0 = Find-ColRuns $s01Base $r01Base[0][0] $r01Base[0][1] 36 6 20
$boxShade = Get-TightBox $s01Base $c01R0[2][0] $r01Base[0][0] $c01R0[2][1] $r01Base[0][1] 36
$cropShade = [System.Drawing.Rectangle]::new($boxShade.X + 28, $boxShade.Y + 28, $boxShade.Width - 56, $boxShade.Height - 56)
$qShade = Resize-Clean $s01Base $cropShade 64 64 $false "center" $false $true
# Build 128x128 mirror-seamless canopy tile so outer grass repeats with zero grid seams
$shadeTile = New-Object System.Drawing.Bitmap(128, 128, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$gs = [System.Drawing.Graphics]::FromImage($shadeTile)
$gs.DrawImage($qShade, 0, 0, 64, 64)
$qFlipX = $qShade.Clone(); $qFlipX.RotateFlip([System.Drawing.RotateFlipType]::RotateNoneFlipX)
$gs.DrawImage($qFlipX, 64, 0, 64, 64)
$qFlipY = $qShade.Clone(); $qFlipY.RotateFlip([System.Drawing.RotateFlipType]::RotateNoneFlipY)
$gs.DrawImage($qFlipY, 0, 64, 64, 64)
$qFlipXY = $qShade.Clone(); $qFlipXY.RotateFlip([System.Drawing.RotateFlipType]::RotateNoneFlipXY)
$gs.DrawImage($qFlipXY, 64, 64, 64, 64)
$gs.Dispose(); $qShade.Dispose(); $qFlipX.Dispose(); $qFlipY.Dispose(); $qFlipXY.Dispose()
$shadeTile.Save((Join-Path $outRoot "01_terrain\outer_canopy_grass.png"), [System.Drawing.Imaging.ImageFormat]::Png); $shadeTile.Dispose()

$boxLush = Get-TightBox $s01Base $c01R0[0][0] $r01Base[0][0] $c01R0[0][1] $r01Base[0][1] 36
$cropLush = [System.Drawing.Rectangle]::new($boxLush.X + 26, $boxLush.Y + 26, $boxLush.Width - 52, $boxLush.Height - 52)
$lushTile = Resize-Clean $s01Base $cropLush 64 64 $false "center" $false $true
$lushTile.Save((Join-Path $outRoot "01_terrain\outer_lush_grass.png"), [System.Drawing.Imaging.ImageFormat]::Png); $lushTile.Dispose()

$s01Scat = Get-Sheet "Category 01 — Complete Ground & Terrain Collection\60b6e0d2-fbb1-499c-b029-56693256f893.png"
Save-SpriteFitWidth $s01Scat 38   14  116 164 28 "01_terrain\scatter\pebbles_1.png"
Save-SpriteFitWidth $s01Scat 275  14  390 164 34 "01_terrain\scatter\pebbles_2.png"
Save-SpriteFitWidth $s01Scat 570  14  715 164 46 "01_terrain\scatter\rock_moss_1.png"
Save-SpriteFitWidth $s01Scat 1195 14  1430 164 64 "01_terrain\scatter\boulder_flowers.png"
Save-SpriteFitWidth $s01Scat 175 270 285 385 32 "01_terrain\scatter\flowers_white.png"
Save-SpriteFitWidth $s01Scat 470 270 632 385 38 "01_terrain\scatter\flowers_pink.png"
Save-SpriteFitWidth $s01Scat 1295 270 1435 385 38 "01_terrain\scatter\flowers_yellow.png"
Save-SpriteFitWidth $s01Scat 485 398 575 485 26 "01_terrain\scatter\tuft_1.png"
Save-SpriteFitWidth $s01Scat 870 398 960 485 30 "01_terrain\scatter\tuft_2.png"
Save-SpriteFitWidth $s01Scat 30  612 232 712 52 "01_terrain\scatter\moss_tuft_1.png"
Save-SpriteFitWidth $s01Scat 32  726 232 818 52 "01_terrain\scatter\dirt_patch_1.png"
Save-SpriteFitWidth $s01Scat 580 726 718 818 46 "01_terrain\scatter\mud_patch.png"

$s02Scat = Get-Sheet "Category 02 — Roads & Pathways\19cb5134-4c15-4871-bc82-7b336547e198.png"
$r02Scat = Find-RowBands $s02Scat 45 2 10
$c2R4 = Find-ColRuns $s02Scat $r02Scat[4][0] $r02Scat[4][1] 45 10 8
$c2R5 = Find-ColRuns $s02Scat $r02Scat[5][0] $r02Scat[5][1] 45 10 8
$c2R6 = Find-ColRuns $s02Scat $r02Scat[6][0] $r02Scat[6][1] 45 10 8
$c2R9 = Find-ColRuns $s02Scat $r02Scat[9][0] $r02Scat[9][1] 45 10 8
Save-SpriteFitWidth $s02Scat $c2R4[3][0] $r02Scat[4][0] $c2R4[3][1] $r02Scat[4][1] 38 "02_roads\roadside_flowers_pink.png"
Save-SpriteFitWidth $s02Scat $c2R5[2][0] $r02Scat[5][0] $c2R5[2][1] $r02Scat[5][1] 34 "02_roads\roadside_flowers_white.png"
Save-SpriteFitWidth $s02Scat $c2R6[3][0] $r02Scat[6][0] $c2R6[3][1] $r02Scat[6][1] 38 "02_roads\roadside_flowers_yellow.png"
Save-SpriteFitWidth $s02Scat $c2R9[0][0] $r02Scat[9][0] $c2R9[0][1] $r02Scat[9][1] 62 "02_roads\roadside_cluster_1.png"
Save-SpriteFitWidth $s02Scat $c2R9[2][0] $r02Scat[9][0] $c2R9[2][1] $r02Scat[9][1] 66 "02_roads\roadside_cluster_2.png"

Write-Host "[2/13] Slicing Category 03 — Elias's Farmhouse & Structures (Full Native Scale for 1024x900)..."
$s03 = Get-Sheet "Category 03 — Elias's Farmhouse & Structures\f8d019ea-8627-421a-b460-466c39e6ba76.png"
$r03 = Find-RowBands $s03 36 6 20
$c03R0 = Find-ColRuns $s03 $r03[0][0] $r03[0][1] 36 6 20
$c03R1 = Find-ColRuns $s03 $r03[1][0] $r03[1][1] 36 6 20
Save-SpriteFitWidth $s03 $c03R0[0][0] $r03[0][0] $c03R0[0][1] $r03[0][1] 368 "03_structures\elias_house_stage0_damaged.png"
Save-SpriteFitWidth $s03 $c03R0[1][0] $r03[0][0] $c03R0[1][1] $r03[0][1] 368 "03_structures\elias_house_stage1_repaired.png"
Save-SpriteFitWidth $s03 $c03R0[2][0] $r03[0][0] $c03R0[2][1] $r03[0][1] 368 "03_structures\elias_house_stage2_restored.png"
Save-SpriteFitWidth $s03 $c03R1[0][0] $r03[1][0] $c03R1[0][1] $r03[1][1] 164 "03_structures\toolshed_damaged.png"
Save-SpriteFitWidth $s03 $c03R1[1][0] $r03[1][0] $c03R1[1][1] $r03[1][1] 164 "03_structures\toolshed_repaired.png"
Save-SpriteFitWidth $s03 $c03R1[2][0] $r03[1][0] $c03R1[2][1] $r03[1][1] 112 "03_structures\firewood_leanto.png"
$s03Alt = Get-Sheet "Category 03 — Elias's Farmhouse & Structures\df2ac376-9797-417d-89fa-2e9cbe169e1a.png"
$r03Alt = Find-RowBands $s03Alt 36 6 20
$c03AR1 = Find-ColRuns $s03Alt $r03Alt[1][0] $r03Alt[1][1] 36 6 20
Save-SpriteFitWidth $s03Alt $c03AR1[3][0] $r03Alt[1][0] $c03AR1[3][1] $r03Alt[1][1] 118 "03_structures\storage_canopy.png"
Save-SpriteFitWidth $s03 $c03R1[3][0] $r03[1][0] $c03R1[3][1] $r03[1][1] 96 "03_structures\timber_frame.png"
Save-SpriteFitWidth $s03 755 905 875 1005 56 "03_structures\workbench.png"
Save-SpriteFitWidth $s03 1140 905 1245 1005 46 "03_structures\chopping_block.png"
Save-SpriteFitWidth $s03 1365 895 1520 1005 78 "03_structures\clothesline.png"

Write-Host "[3/13] Slicing Category 04 — Soil Overlays & Bamboo Plot Borders..."
$s04Soil = Get-Sheet "Category 04 — Complete Farming Soil & Plot Tilesets\2b563fc9-597f-4e6d-ba6b-cb37d6017d37.png"
$r04Soil = Find-RowBands $s04Soil 36 6 20
$c04R0 = Find-ColRuns $s04Soil $r04Soil[0][0] $r04Soil[0][1] 36 6 20
$soilDry = Resize-Clean $s04Soil (Get-TightBox $s04Soil ($c04R0[7][0] + 6) ($r04Soil[0][0] + 6) ($c04R0[7][0] + 122) ($r04Soil[0][1] - 6) 36) 40 36 $false "center" $false $true
$soilDry.Save((Join-Path $outRoot "04_soil_plots\soil_tilled_dry.png"), [System.Drawing.Imaging.ImageFormat]::Png); $soilDry.Dispose()
$soilWet = Resize-Clean $s04Soil (Get-TightBox $s04Soil ($c04R0[9][0] + 6) ($r04Soil[0][0] + 6) ($c04R0[9][1] - 6) ($r04Soil[0][1] - 6) 36) 40 36 $false "center" $false $true
$soilWet.Save((Join-Path $outRoot "04_soil_plots\soil_tilled_watered.png"), [System.Drawing.Imaging.ImageFormat]::Png); $soilWet.Dispose()
Save-SpriteFitWidth $s04Soil 245 832 415 888 52 "04_soil_plots\border_h.png"
Save-SpriteFitWidth $s04Soil 24  827 110 912 28 "04_soil_plots\border_corner_tl.png"
Save-SpriteFitWidth $s04Soil 144 827 232 912 28 "04_soil_plots\border_corner_tr.png"
Save-SpriteFitWidth $s04Soil 24  918 110 1005 28 "04_soil_plots\border_corner_bl.png"
Save-SpriteFitWidth $s04Soil 144 918 232 1005 28 "04_soil_plots\border_corner_br.png"
Save-SpriteFitWidth $s04Soil 252 915 292 1005 14 "04_soil_plots\border_v.png"

Write-Host "[4/13] Slicing Category 05 — All 5 Story Mode Crops..."
$s05TE = Get-Sheet "Category 05 — Complete Story Mode Crop Sprite Sheets\290f0b87-7cca-45a9-a1d1-199ac899c188.png"
$r05TE = Find-RowBands $s05TE 36 8 20
Save-SpriteFixedBox $s05TE 276 $r05TE[0][0] 386  $r05TE[0][1] 48 56 "05_crops\tomato_0.png" "bottom"
Save-SpriteFixedBox $s05TE 418 $r05TE[0][0] 527  $r05TE[0][1] 48 56 "05_crops\tomato_1.png" "bottom"
Save-SpriteFixedBox $s05TE 702 $r05TE[0][0] 845  $r05TE[0][1] 48 56 "05_crops\tomato_2.png" "bottom"
Save-SpriteFixedBox $s05TE 860 $r05TE[0][0] 1006 $r05TE[0][1] 48 56 "05_crops\tomato_3.png" "bottom"
Save-SpriteFixedBox $s05TE 275 $r05TE[1][0] 386  $r05TE[1][1] 48 56 "05_crops\eggplant_0.png" "bottom"
Save-SpriteFixedBox $s05TE 408 $r05TE[1][0] 526  $r05TE[1][1] 48 56 "05_crops\eggplant_1.png" "bottom"
Save-SpriteFixedBox $s05TE 695 $r05TE[1][0] 845  $r05TE[1][1] 48 56 "05_crops\eggplant_2.png" "bottom"
Save-SpriteFixedBox $s05TE 855 $r05TE[1][0] 1012 $r05TE[1][1] 48 56 "05_crops\eggplant_3.png" "bottom"

$s05P = Get-Sheet "Category 05 — Complete Story Mode Crop Sprite Sheets\71fd5048-32e4-454a-857c-a33e4b356371.png"
$r05P = Find-RowBands $s05P 36 8 20
$cP0 = Find-ColRuns $s05P $r05P[0][0] $r05P[0][1] 36 8 20
$cP1 = Find-ColRuns $s05P $r05P[1][0] $r05P[1][1] 36 8 20
Save-SpriteFixedBox $s05P $cP0[2][0] $r05P[0][0] $cP0[2][1] $r05P[0][1] 48 48 "05_crops\pechay_0.png" "bottom"
Save-SpriteFixedBox $s05P $cP0[3][0] $r05P[0][0] $cP0[3][1] $r05P[0][1] 48 48 "05_crops\pechay_1.png" "bottom"
Save-SpriteFixedBox $s05P $cP1[1][0] $r05P[1][0] $cP1[1][1] $r05P[1][1] 48 48 "05_crops\pechay_2.png" "bottom"
Save-SpriteFixedBox $s05P $cP1[2][0] $r05P[1][0] $cP1[2][1] $r05P[1][1] 48 48 "05_crops\pechay_3.png" "bottom"

$s05CR = Get-Sheet "Category 05 — Complete Story Mode Crop Sprite Sheets\851201a0-b7ba-442c-b6f8-4b6924f3c3f5.png"
$r05CR = Find-RowBands $s05CR 36 8 20
$cC0 = Find-ColRuns $s05CR $r05CR[0][0] $r05CR[0][1] 36 8 20
Save-SpriteFixedBox $s05CR $cC0[2][0] $r05CR[0][0] $cC0[2][1] $r05CR[0][1] 48 64 "05_crops\corn_0.png" "bottom"
Save-SpriteFixedBox $s05CR $cC0[3][0] $r05CR[0][0] $cC0[3][1] $r05CR[0][1] 48 64 "05_crops\corn_1.png" "bottom"
Save-SpriteFixedBox $s05CR $cC0[5][0] $r05CR[0][0] $cC0[5][1] $r05CR[0][1] 48 64 "05_crops\corn_2.png" "bottom"
Save-SpriteFixedBox $s05CR $cC0[6][0] $r05CR[0][0] $cC0[6][1] $r05CR[0][1] 48 64 "05_crops\corn_3.png" "bottom"
Save-SpriteFixedBox $s05CR 299 $r05CR[1][0] 408  $r05CR[1][1] 48 64 "05_crops\rice_0.png" "bottom"
Save-SpriteFixedBox $s05CR 435 $r05CR[1][0] 535  $r05CR[1][1] 48 64 "05_crops\rice_1.png" "bottom"
Save-SpriteFixedBox $s05CR 717 $r05CR[1][0] 875  $r05CR[1][1] 48 64 "05_crops\rice_2.png" "bottom"
Save-SpriteFixedBox $s05CR 892 $r05CR[1][0] 1072 $r05CR[1][1] 48 64 "05_crops\rice_3.png" "bottom"

$s05Ic = Get-Sheet "Category 05 — Complete Story Mode Crop Sprite Sheets\97f13c6a-73ed-44ce-b79c-1e73b5904055.png"
$r05Ic = Find-RowBands $s05Ic 36 8 20
$cIc0 = Find-ColRuns $s05Ic $r05Ic[0][0] $r05Ic[0][1] 36 8 20
$cIc2 = Find-ColRuns $s05Ic $r05Ic[2][0] $r05Ic[2][1] 36 8 20
$cropNames = @("pechay", "tomato", "eggplant", "corn", "rice")
for ($i = 0; $i -lt 5; $i++) {
    Save-SpriteFixedBox $s05Ic $cIc0[$i][0] $r05Ic[0][0] $cIc0[$i][1] $r05Ic[0][1] 32 32 "05_crops\icons\seed_$($cropNames[$i]).png" "center"
    Save-SpriteFixedBox $s05Ic $cIc2[$i][0] $r05Ic[2][0] $cIc2[$i][1] $r05Ic[2][1] 32 32 "05_crops\icons\produce_$($cropNames[$i]).png" "center"
}

Write-Host "[5/13] Slicing Category 06 — Fences, Gates & Boundaries..."
$s06A = Get-Sheet "Category 06 — Fences, Gates & Farm Boundaries\13ba3499-7eec-4548-a69f-db444cb6991f.png"
$r06A = Find-RowBands $s06A 36 6 16
$c6AR0 = Find-ColRuns $s06A $r06A[0][0] $r06A[0][1] 36 6 20
$c6AR1 = Find-ColRuns $s06A $r06A[1][0] $r06A[1][1] 36 6 20
$c6AR3 = Find-ColRuns $s06A $r06A[3][0] $r06A[3][1] 36 6 20
$c6AR4 = Find-ColRuns $s06A $r06A[4][0] $r06A[4][1] 36 6 20
Save-SpriteFitWidth $s06A $c6AR0[0][0] $r06A[0][0] $c6AR0[0][1] $r06A[0][1] 72 "06_fences_gates\fence_bamboo_h.png"
Save-SpriteFitWidth $s06A $c6AR0[5][0] $r06A[0][0] $c6AR0[5][1] $r06A[0][1] 18 "06_fences_gates\fence_bamboo_post.png"
Save-SpriteFitWidth $s06A $c6AR0[8][0] $r06A[0][0] $c6AR0[8][1] $r06A[0][1] 62 "06_fences_gates\fence_bamboo_vine.png"
Save-SpriteFitWidth $s06A $c6AR0[9][0] $r06A[0][0] $c6AR0[9][1] $r06A[0][1] 62 "06_fences_gates\fence_bamboo_flower.png"
Save-SpriteFitWidth $s06A $c6AR1[0][0] $r06A[1][0] $c6AR1[0][1] $r06A[1][1] 72 "06_fences_gates\fence_wood_h.png"
Save-SpriteFitWidth $s06A $c6AR3[0][0] $r06A[3][0] $c6AR3[0][1] $r06A[3][1] 112 "06_fences_gates\gate_south_closed.png"
Save-SpriteFitWidth $s06A $c6AR3[1][0] $r06A[3][0] $c6AR3[1][1] $r06A[3][1] 46 "06_fences_gates\gate_south_open_left.png"
Save-SpriteFitWidth $s06A $c6AR3[2][0] $r06A[3][0] $c6AR3[2][1] $r06A[3][1] 46 "06_fences_gates\gate_south_open_right.png"
Save-SpriteFitWidth $s06A $c6AR3[3][0] $r06A[3][0] $c6AR3[3][1] $r06A[3][1] 112 "06_fences_gates\gate_south_locked.png"
Save-SpriteFitWidth $s06A $c6AR4[0][0] $r06A[4][0] $c6AR4[0][1] $r06A[4][1] 196 "06_fences_gates\arch_north_sign.png"
[Map01AEnhancer]::DrawSignLabel((Join-Path $outRoot "06_fences_gates\arch_north_sign.png"), 0.35, 0.21, 0.30, 0.12, "ELIAS FARM", 9)
Save-SpriteFitWidth $s06A $c6AR4[1][0] $r06A[4][0] $c6AR4[1][1] $r06A[4][1] 40 "06_fences_gates\lantern_post_vine.png"
Save-SpriteFitWidth $s06A 1220 $r06A[4][0] 1445 ($r06A[4][0] + 130) 64 "06_fences_gates\stone_wall.png"

$s06B = Get-Sheet "Category 06 — Fences, Gates & Farm Boundaries\fdb0eecf-77c8-433c-b29c-9bc4a4111be4.png"
$r06B = Find-RowBands $s06B 36 6 16
$c6BR2 = Find-ColRuns $s06B $r06B[2][0] $r06B[2][1] 36 6 20
$c6BR4 = Find-ColRuns $s06B $r06B[4][0] $r06B[4][1] 36 6 20
$c6BR5 = Find-ColRuns $s06B $r06B[5][0] $r06B[5][1] 36 6 20
Save-SpriteFitWidth $s06B $c6BR2[0][0] $r06B[2][0] $c6BR2[0][1] $r06B[2][1] 74 "06_fences_gates\fence_damaged.png"
Save-SpriteFitWidth $s06B $c6BR2[3][0] $r06B[2][0] $c6BR2[3][1] $r06B[2][1] 74 "06_fences_gates\fence_repaired.png"
Save-SpriteFitWidth $s06B $c6BR4[1][0] $r06B[4][0] $c6BR4[1][1] $r06B[4][1] 104 "06_fences_gates\arch_flower.png"
Save-SpriteFitWidth $s06B $c6BR4[3][0] $r06B[4][0] $c6BR4[3][1] $r06B[4][1] 104 "06_fences_gates\arch_lantern.png"
Save-SpriteFitWidth $s06B $c6BR5[0][0] $r06B[5][0] $c6BR5[0][1] $r06B[5][1] 76 "06_fences_gates\signpost_dir.png"
[Map01AEnhancer]::DrawSignLabel((Join-Path $outRoot "06_fences_gates\signpost_dir.png"), 0.08, 0.13, 0.72, 0.21, "MAP 02 ->", 9)
[Map01AEnhancer]::DrawSignLabel((Join-Path $outRoot "06_fences_gates\signpost_dir.png"), 0.16, 0.45, 0.72, 0.21, "<- FARM", 9)
Save-SpriteFitWidth $s06B $c6BR5[2][0] $r06B[5][0] $c6BR5[2][1] $r06B[5][1] 48 "06_fences_gates\noticeboard_farm.png"
Save-SpriteFitWidth $s06B $c6BR5[3][0] $r06B[5][0] $c6BR5[3][1] $r06B[5][1] 36 "06_fences_gates\lantern_post.png"

Write-Host "[6/13] Slicing Category 07 — Trees, Palms, Boulders & Tropical Flora..."
$s07T = Get-Sheet "Category 07 — Complete Trees & Tropical Vegetation Collection\0696cb15-665d-4156-8ee6-512c9cc3a5c4.png"
$r07T = Find-RowBands $s07T 36 6 20
$c7R0 = Find-ColRuns $s07T $r07T[0][0] $r07T[0][1] 36 6 20
$c7R1 = Find-ColRuns $s07T $r07T[1][0] $r07T[1][1] 36 6 20
$c7R2 = Find-ColRuns $s07T $r07T[2][0] $r07T[2][1] 36 6 20
$c7R3 = Find-ColRuns $s07T $r07T[3][0] $r07T[3][1] 36 6 20
Save-SpriteFitWidth $s07T $c7R0[0][0] $r07T[0][0] $c7R0[0][1] $r07T[0][1] 136 "07_vegetation\tree_narra_1.png"
Save-SpriteFitWidth $s07T $c7R0[1][0] $r07T[0][0] $c7R0[1][1] $r07T[0][1] 134 "07_vegetation\tree_mango.png"
Save-SpriteFitWidth $s07T $c7R0[2][0] $r07T[0][0] $c7R0[2][1] $r07T[0][1] 122 "07_vegetation\tree_citrus.png"
Save-SpriteFitWidth $s07T $c7R0[3][0] $r07T[0][0] $c7R0[3][1] $r07T[0][1] 132 "07_vegetation\tree_narra_2.png"
Save-SpriteFitWidth $s07T $c7R1[2][0] $r07T[1][0] $c7R1[2][1] $r07T[1][1] 122 "07_vegetation\palm_green.png"
Save-SpriteFitWidth $s07T $c7R1[3][0] $r07T[1][0] $c7R1[3][1] $r07T[1][1] 122 "07_vegetation\palm_brown.png"
Save-SpriteFitWidth $s07T $c7R1[4][0] $r07T[1][0] $c7R1[4][1] $r07T[1][1] 122 "07_vegetation\palm_curved.png"
Save-SpriteFitWidth $s07T $c7R2[0][0] $r07T[2][0] $c7R2[0][1] $r07T[2][1] 104 "07_vegetation\banana_fruiting.png"
Save-SpriteFitWidth $s07T $c7R2[1][0] $r07T[2][0] $c7R2[1][1] $r07T[2][1] 96  "07_vegetation\banana_leafy.png"
Save-SpriteFitWidth $s07T $c7R2[2][0] $r07T[2][0] $c7R2[2][1] $r07T[2][1] 76  "07_vegetation\banana_young.png"
Save-SpriteFitWidth $s07T $c7R2[3][0] $r07T[2][0] $c7R2[3][1] $r07T[2][1] 158 "07_vegetation\tree_pink_blossom_1.png"
Save-SpriteFitWidth $s07T $c7R2[4][0] $r07T[2][0] $c7R2[4][1] $r07T[2][1] 152 "07_vegetation\tree_pink_blossom_2.png"
Save-SpriteFitWidth $s07T $c7R3[1][0] $r07T[3][0] $c7R3[1][1] $r07T[3][1] 64  "07_vegetation\sapling_1.png"

$s07R = Get-Sheet "Category 07 — Complete Trees & Tropical Vegetation Collection\1d12aca6-7a19-4980-a89b-818dec479955.png"
$r07R = Find-RowBands $s07R 36 6 20
$c7RR1 = Find-ColRuns $s07R $r07R[1][0] $r07R[1][1] 36 8 20
$c7RR2 = Find-ColRuns $s07R $r07R[2][0] $r07R[2][1] 36 8 20
$c7RR3 = Find-ColRuns $s07R $r07R[3][0] $r07R[3][1] 36 8 20
Save-SpriteFitWidth $s07R $c7RR1[0][0] $r07R[1][0] $c7RR1[0][1] $r07R[1][1] 58 "07_vegetation\boulder_mossy_1.png"
Save-SpriteFitWidth $s07R $c7RR1[1][0] $r07R[1][0] $c7RR1[1][1] $r07R[1][1] 58 "07_vegetation\boulder_mossy_2.png"
Save-SpriteFitWidth $s07R $c7RR2[2][0] $r07R[2][0] $c7RR2[2][1] $r07R[2][1] 78 "07_vegetation\boulder_cluster.png"
Save-SpriteFitWidth $s07R $c7RR3[0][0] $r07R[3][0] $c7RR3[0][1] $r07R[3][1] 60 "07_vegetation\rock_flowers_pink.png"
Save-SpriteFitWidth $s07R $c7RR3[4][0] $r07R[3][0] $c7RR3[4][1] $r07R[3][1] 58 "07_vegetation\rock_fern.png"

$s07B = Get-Sheet "Category 07 — Complete Trees & Tropical Vegetation Collection\c9abc70a-fa0a-44d0-9a34-26b04da84ad6.png"
$r07B = Find-RowBands $s07B 36 6 20
$c7BR0 = Find-ColRuns $s07B $r07B[0][0] $r07B[0][1] 36 8 20
$c7BR1 = Find-ColRuns $s07B $r07B[1][0] $r07B[1][1] 36 8 20
$c7BR2 = Find-ColRuns $s07B $r07B[2][0] $r07B[2][1] 36 8 20
$c7BR3 = Find-ColRuns $s07B $r07B[3][0] $r07B[3][1] 36 8 20
$c7BR5 = Find-ColRuns $s07B $r07B[5][0] $r07B[5][1] 36 8 20
Save-SpriteFitWidth $s07B $c7BR0[3][0] $r07B[0][0] $c7BR0[3][1] $r07B[0][1] 62 "07_vegetation\bush_hibiscus.png"
Save-SpriteFitWidth $s07B $c7BR0[2][0] $r07B[0][0] $c7BR0[2][1] $r07B[0][1] 62 "07_vegetation\bush_yellow.png"
Save-SpriteFitWidth $s07B $c7BR0[1][0] $r07B[0][0] $c7BR0[1][1] $r07B[0][1] 60 "07_vegetation\bush_green.png"
Save-SpriteFitWidth $s07B $c7BR1[0][0] $r07B[1][0] $c7BR1[0][1] $r07B[1][1] 50 "07_vegetation\fern_1.png"
Save-SpriteFitWidth $s07B $c7BR2[0][0] $r07B[2][0] $c7BR2[0][1] $r07B[2][1] 52 "07_vegetation\flowers_pink.png"
Save-SpriteFitWidth $s07B $c7BR3[0][0] $r07B[3][0] $c7BR3[0][1] $r07B[3][1] 50 "07_vegetation\flowers_white.png"
Save-SpriteFitWidth $s07B $c7BR5[0][0] $r07B[5][0] $c7BR5[0][1] $r07B[5][1] 46 "07_vegetation\grass_tuft.png"

Write-Host "[7/13] Slicing Category 08 — Stone Well (Landmark 3, 98x98)..."
$s08W = Get-Sheet "Category 08 Well Water & Farm Installations\227df2f1-e49d-4e50-9c61-35d15eb402dd.png"
$r08W = Find-RowBands $s08W 36 6 20
$c8W0 = Find-ColRuns $s08W $r08W[0][0] $r08W[0][1] 36 10 40
Save-SpriteFixedBox $s08W $c8W0[0][0] $r08W[0][0] $c8W0[0][1] $r08W[0][1] 98 98 "08_well_water\well_empty.png" "bottom"
Save-SpriteFixedBox $s08W $c8W0[1][0] $r08W[0][0] $c8W0[1][1] $r08W[0][1] 98 98 "08_well_water\well_dipped.png" "bottom"
Save-SpriteFixedBox $s08W $c8W0[2][0] $r08W[0][0] $c8W0[2][1] $r08W[0][1] 98 98 "08_well_water\well_full.png" "bottom"

Write-Host "[8/13] Slicing Category 09 — Courtyard Props & Decorations..."
$s09A = Get-Sheet "Category 09 Environmental Props & Decorations\5d11f118-0921-4e2a-8ffe-14da32836395.png"
$r09A = Find-RowBands $s09A 45 1 12
$c9AR0 = Find-ColRuns $s09A $r09A[0][0] $r09A[0][1] 45 3 10
$c9AR1 = Find-ColRuns $s09A $r09A[1][0] $r09A[1][1] 45 3 10
$c9AR2 = Find-ColRuns $s09A $r09A[2][0] $r09A[2][1] 45 3 10
Save-SpriteFitWidth $s09A $c9AR0[0][0] $r09A[0][0] $c9AR0[0][1] $r09A[0][1] 34 "09_props\barrel_large.png"
Save-SpriteFitWidth $s09A $c9AR0[1][0] $r09A[0][0] $c9AR0[1][1] $r09A[0][1] 30 "09_props\barrel_med.png"
Save-SpriteFitWidth $s09A $c9AR0[8][0] $r09A[0][0] $c9AR0[8][1] $r09A[0][1] 26 "09_props\wooden_bucket.png"
Save-SpriteFitWidth $s09A $c9AR0[10][0] $r09A[0][0] $c9AR0[10][1] $r09A[0][1] 40 "09_props\wash_tub.png"
Save-SpriteFitWidth $s09A $c9AR1[0][0] $r09A[1][0] $c9AR1[0][1] $r09A[1][1] 36 "09_props\crate_closed.png"
Save-SpriteFitWidth $s09A $c9AR1[1][0] $r09A[1][0] $c9AR1[1][1] $r09A[1][1] 36 "09_props\crate_tomatoes.png"
Save-SpriteFitWidth $s09A $c9AR1[2][0] $r09A[1][0] $c9AR1[2][1] $r09A[1][1] 36 "09_props\crate_eggplant.png"
Save-SpriteFitWidth $s09A $c9AR1[3][0] $r09A[1][0] $c9AR1[3][1] $r09A[1][1] 36 "09_props\crate_pechay.png"
Save-SpriteFitWidth $s09A $c9AR1[6][0] $r09A[1][0] $c9AR1[6][1] $r09A[1][1] 32 "09_props\sack_seed.png"
Save-SpriteFitWidth $s09A $c9AR1[7][0] $r09A[1][0] $c9AR1[7][1] $r09A[1][1] 32 "09_props\sack_palay.png"
Save-SpriteFitWidth $s09A $c9AR2[0][0] $r09A[2][0] $c9AR2[0][1] $r09A[2][1] 32 "09_props\basket_woven.png"
Save-SpriteFitWidth $s09A $c9AR2[6][0] $r09A[2][0] $c9AR2[6][1] $r09A[2][1] 46 "09_props\firewood_stack.png"
Save-SpriteFitWidth $s09A 210 422 440 548 58 "09_props\bench_wood.png"
Save-SpriteFitWidth $s09A 800 422 1045 552 64 "09_props\wheelbarrow.png"
Save-SpriteFitWidth $s09A 1270 418 1515 555 68 "09_props\tool_rack.png"
Save-SpriteFitWidth $s09A 495 562 785 682 82 "09_props\clothesline_yard.png"
Save-SpriteFitWidth $s09A 130 692 245 795 28 "09_props\potted_pink.png"
Save-SpriteFitWidth $s09A 345 692 465 795 28 "09_props\potted_yellow.png"
Save-SpriteFitWidth $s09A 1185 698 1350 795 44 "09_props\flower_box.png"
Save-SpriteFitWidth $s09A 10 818 115 920 30 "09_props\clay_jar.png"
Save-SpriteFitWidth $s09A 1125 835 1280 892 44 "09_props\clearable_debris.png"

$s09B = Get-Sheet "Category 09 Environmental Props & Decorations\b99830bf-0586-407b-8300-cc71c3d53285.png"
$r09B = Find-RowBands $s09B 45 2 12
$c9BR1 = Find-ColRuns $s09B $r09B[1][0] $r09B[1][1] 45 3 10
Save-SpriteFitWidth $s09B $c9BR1[6][0] $r09B[1][0] $c9BR1[6][1] $r09B[1][1] 34 "09_props\salakot.png"
Save-SpriteFitWidth $s09B $c9BR1[7][0] $r09B[1][0] $c9BR1[7][1] $r09B[1][1] 34 "09_props\bilao.png"
Save-SpriteFitWidth $s09B 1060 760 1165 995 36 "09_props\bamboo_lantern.png"
Save-SpriteFitWidth $s09B 715 910 805 1005 40 "09_props\repair_materials_tin.png"
Save-SpriteFitWidth $s09B 450 915 568 1005 44 "09_props\repair_materials_wood.png"
Save-SpriteFitWidth $s07B $c7BR1[2][0] $r07B[1][0] $c7BR1[2][1] $r07B[1][1] 42 "09_props\clearable_weeds.png"

Write-Host "[9/13] Slicing Category 10 — Farmhouse Interior & TileSet..."
$s10A = Get-Sheet "Category 10 Farmhouse Interior\2d1ed047-d3f1-4d26-becb-f76114bc2fd4.png"
$s10B = Get-Sheet "Category 10 Farmhouse Interior\67258870-4a81-4c51-95c0-45713c97fdcd.png"
$r10B = Find-RowBands $s10B 45 1 10
$c10BR0 = Find-ColRuns $s10B $r10B[0][0] $r10B[0][1] 45 4 10
$c10BR1 = Find-ColRuns $s10B $r10B[1][0] $r10B[1][1] 45 4 10
$c10BR2 = Find-ColRuns $s10B $r10B[2][0] $r10B[2][1] 45 4 10
$c10BR3 = Find-ColRuns $s10B $r10B[3][0] $r10B[3][1] 45 4 10
$c10BR5 = Find-ColRuns $s10B $r10B[5][0] $r10B[5][1] 45 4 10

$intAtlas = New-Object System.Drawing.Bitmap(256, 64, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$gi = [System.Drawing.Graphics]::FromImage($intAtlas); $gi.Clear([System.Drawing.Color]::Transparent); $gi.Dispose()
Copy-InsetTileToAtlas $intAtlas 0 0 $s10B (Get-TightBox $s10B $c10BR0[0][0] $r10B[0][0] $c10BR0[0][1] $r10B[0][1] 45) 4 4
Copy-InsetTileToAtlas $intAtlas 1 0 $s10B (Get-TightBox $s10B $c10BR0[1][0] $r10B[0][0] $c10BR0[1][1] $r10B[0][1] 45) 4 4
Copy-InsetTileToAtlas $intAtlas 2 0 $s10B (Get-TightBox $s10B $c10BR0[2][0] $r10B[0][0] $c10BR0[2][1] $r10B[0][1] 45) 4 4
Copy-InsetTileToAtlas $intAtlas 3 0 $s10B (Get-TightBox $s10B $c10BR0[3][0] $r10B[0][0] $c10BR0[3][1] $r10B[0][1] 45) 4 4
Copy-InsetTileToAtlas $intAtlas 4 0 $s10B (Get-TightBox $s10B $c10BR0[4][0] $r10B[0][0] $c10BR0[4][1] $r10B[0][1] 45) 4 4
Copy-InsetTileToAtlas $intAtlas 5 0 $s10B (Get-TightBox $s10B $c10BR0[5][0] $r10B[0][0] $c10BR0[5][1] $r10B[0][1] 45) 4 4
Copy-InsetTileToAtlas $intAtlas 6 0 $s10B (Get-TightBox $s10B $c10BR0[8][0] $r10B[0][0] $c10BR0[8][1] $r10B[0][1] 45) 4 4
Copy-InsetTileToAtlas $intAtlas 7 0 $s10B (Get-TightBox $s10B $c10BR0[6][0] $r10B[0][0] $c10BR0[6][1] $r10B[0][1] 45) 4 4
$intAtlas.Save((Join-Path $outRoot "10_interior\interior_atlas.png"), [System.Drawing.Imaging.ImageFormat]::Png); $intAtlas.Dispose()

$intTileLines = (0..7 | ForEach-Object { "${_}:0/0 = 0" }) -join "`n"
$intTres = @"
[gd_resource type="TileSet" load_steps=3 format=3]

[ext_resource type="Texture2D" path="res://art/map01a/10_interior/interior_atlas.png" id="1_int"]

[sub_resource type="TileSetAtlasSource" id="TileSetAtlasSource_int"]
texture = ExtResource("1_int")
texture_region_size = Vector2i(32, 32)
$intTileLines

[resource]
tile_size = Vector2i(32, 32)
sources/0 = SubResource("TileSetAtlasSource_int")
"@
$utf8NoBom = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllText((Join-Path $outRoot "10_interior\interior_tileset.tres"), $intTres, $utf8NoBom)

Save-SpriteFitWidth $s10B $c10BR1[2][0] $r10B[1][0] $c10BR1[2][1] $r10B[1][1] 44 "10_interior\door_boarded.png"
Save-SpriteFitWidth $s10B $c10BR1[3][0] $r10B[1][0] $c10BR1[3][1] $r10B[1][1] 44 "10_interior\door_wood.png"
Save-SpriteFitWidth $s10B $c10BR1[4][0] $r10B[1][0] $c10BR1[4][1] $r10B[1][1] 48 "10_interior\window_capiz.png"
Save-SpriteFitWidth $s10B $c10BR1[5][0] $r10B[1][0] $c10BR1[5][1] $r10B[1][1] 52 "10_interior\window_curtain.png"
Save-SpriteFitWidth $s10B $c10BR1[7][0] $r10B[1][0] $c10BR1[7][1] $r10B[1][1] 68 "10_interior\bed_clean.png"
Save-SpriteFitWidth $s10B $c10BR1[8][0] $r10B[1][0] $c10BR1[8][1] $r10B[1][1] 68 "10_interior\bed_plaid.png"
Save-SpriteFitWidth $s10B $c10BR1[9][0] $r10B[1][0] $c10BR1[9][1] $r10B[1][1] 68 "10_interior\bed_damaged.png"
Save-SpriteFitWidth $s10B $c10BR2[0][0] $r10B[2][0] $c10BR2[0][1] $r10B[2][1] 92 "10_interior\table_dining.png"
Save-SpriteFitWidth $s10B $c10BR2[1][0] $r10B[2][0] $c10BR2[1][1] $r10B[2][1] 30 "10_interior\chair_wood.png"
Save-SpriteFitWidth $s10B $c10BR2[3][0] $r10B[2][0] $c10BR2[3][1] $r10B[2][1] 26 "10_interior\stool_wood.png"
Save-SpriteFitWidth $s10B $c10BR2[4][0] $r10B[2][0] $c10BR2[4][1] $r10B[2][1] 84 "10_interior\table_broken.png"
Save-SpriteFitWidth $s10B $c10BR2[6][0] $r10B[2][0] $c10BR2[6][1] $r10B[2][1] 84 "10_interior\desk_disturbed.png"
Save-SpriteFitWidth $s10B $c10BR2[7][0] $r10B[2][0] $c10BR2[7][1] $r10B[2][1] 84 "10_interior\desk_tidy.png"
Save-SpriteFitWidth $s10B $c10BR3[0][0] $r10B[3][0] $c10BR3[0][1] $r10B[3][1] 56 "10_interior\cabinet_damaged.png"
Save-SpriteFitWidth $s10B $c10BR3[1][0] $r10B[3][0] $c10BR3[1][1] $r10B[3][1] 56 "10_interior\cabinet_clean.png"
Save-SpriteFitWidth $s10B $c10BR3[3][0] $r10B[3][0] $c10BR3[3][1] $r10B[3][1] 56 "10_interior\cabinet_dishes.png"
Save-SpriteFitWidth $s10B $c10BR3[6][0] $r10B[3][0] $c10BR3[6][1] $r10B[3][1] 52 "10_interior\chest_wood.png"
Save-SpriteFitWidth $s10B $c10BR3[7][0] $r10B[3][0] $c10BR3[7][1] $r10B[3][1] 58 "10_interior\shelf_jars.png"
Save-SpriteFitWidth $s10B $c10BR3[10][0] $r10B[3][0] $c10BR3[10][1] $r10B[3][1] 66 "10_interior\kitchen_rack.png"
Save-SpriteFitWidth $s10B 10  618 145 725 64 "10_interior\kalan_stove.png"
Save-SpriteFitWidth $s10B 152 618 298 725 64 "10_interior\kalan_lit.png"
Save-SpriteFitWidth $s10B 468 618 612 725 60 "10_interior\prep_counter.png"
Save-SpriteFitWidth $s10B 785 618 890 725 38 "10_interior\banga_jar.png"
Save-SpriteFitWidth $s10B 10  738 118 825 38 "10_interior\elias_journal.png"
Save-SpriteFitWidth $s10B 628 738 785 825 50 "10_interior\family_photo.png"
Save-SpriteFitWidth $s10B 796 738 872 825 30 "10_interior\santo_frame.png"
Save-SpriteFitWidth $s10B 1052 738 1136 825 30 "10_interior\walis_tambo.png"
Save-SpriteFitWidth $s10B 1142 738 1222 825 30 "10_interior\oil_lamp.png"
Save-SpriteFitWidth $s10B 1295 828 1396 922 34 "10_interior\potted_indoor_pink.png"
Save-SpriteFitWidth $s10B 1405 828 1522 922 34 "10_interior\potted_indoor_green.png"
Save-SpriteFitWidth $s10B $c10BR5[0][0] $r10B[5][0] $c10BR5[0][1] $r10B[5][1] 84 "10_interior\rug_banig_plain.png"
Save-SpriteFitWidth $s10B $c10BR5[4][0] $r10B[5][0] $c10BR5[4][1] $r10B[5][1] 78 "10_interior\rug_banig_red.png"
Save-SpriteFitWidth $s10B $c10BR5[5][0] $r10B[5][0] $c10BR5[5][1] $r10B[5][1] 78 "10_interior\rug_banig_blue.png"
Save-SpriteFitWidth $s10B $c10BR5[7][0] $r10B[5][0] $c10BR5[7][1] $r10B[5][1] 92 "10_interior\hanging_garlic_corn.png"
Save-SpriteFitWidth $s10A 1325 890 1525 1018 82 "10_interior\home_altar.png"
Save-SpriteFitWidth $s10A 1015 895 1165 1015 52 "10_interior\painting_farm.png"

Write-Host "[10/13] Slicing Category 11 — Tools & Repair Materials..."
$s11A = Get-Sheet "Category 11 Farming Tools Resources & Items\2fe0b822-8988-4c65-aba2-b33749302334.png"
Save-SpriteFixedBox $s11A 20   35 165  210 32 32 "11_tools_items\tool_hoe.png" "center"
Save-SpriteFixedBox $s11A 165  35 315  210 32 32 "11_tools_items\tool_watering_can_empty.png" "center"
Save-SpriteFixedBox $s11A 315  35 470  210 32 32 "11_tools_items\tool_watering_can.png" "center"
Save-SpriteFixedBox $s11A 470  35 605  210 32 32 "11_tools_items\tool_axe.png" "center"
Save-SpriteFixedBox $s11A 605  35 725  210 32 32 "11_tools_items\tool_hammer.png" "center"
Save-SpriteFixedBox $s11A 725  35 845  210 32 32 "11_tools_items\tool_sickle.png" "center"
Save-SpriteFixedBox $s11A 20   225 165 395 32 32 "11_tools_items\tool_improved_hoe.png" "center"
Save-SpriteFixedBox $s11A 15   415 168 545 32 32 "11_tools_items\wood.png" "center"
Save-SpriteFixedBox $s11A 710  415 875 545 32 32 "11_tools_items\bamboo.png" "center"
Save-SpriteFixedBox $s11A 12   560 182 708 32 32 "11_tools_items\corrugated_tin.png" "center"
Save-SpriteFixedBox $s11A 625  560 735 708 32 32 "11_tools_items\nails.png" "center"
Save-SpriteFixedBox $s11A 958  560 1095 708 32 32 "11_tools_items\rope.png" "center"

Write-Host "[11/13] Slicing Category 12 — Courtyard Poultry..."
$s12 = Get-Sheet "Category 12 Animals & Animation Sprite Sheets\97b9562c-9296-42c0-bd28-d11a547f8a74.png"
$birds = @(
    @{ Name="chicken_white"; Y0=24;  Y1=126 },
    @{ Name="chicken_brown"; Y0=264; Y1=360 },
    @{ Name="rooster";       Y0=495; Y1=602 },
    @{ Name="chick";         Y0=737; Y1=805 }
)
foreach ($b in $birds) {
    $bn = $b.Name; $by0 = $b.Y0; $by1 = $b.Y1
    Save-SpriteFixedBox $s12 170 $by0 260 $by1 36 36 "12_animals\${bn}_idle_0.png" "bottom"
    Save-SpriteFixedBox $s12 265 $by0 342 $by1 36 36 "12_animals\${bn}_idle_1.png" "bottom"
    Save-SpriteFixedBox $s12 346 $by0 450 $by1 36 36 "12_animals\${bn}_idle_2.png" "bottom"
    $wx = @(485, 555, 622, 692, 772)
    for ($i = 0; $i -lt 4; $i++) { Save-SpriteFixedBox $s12 $wx[$i] $by0 $wx[$i+1] $by1 36 36 "12_animals\${bn}_walk_${i}.png" "bottom" }
    $px = @(788, 862, 938, 1012)
    for ($i = 0; $i -lt 3; $i++) { Save-SpriteFixedBox $s12 $px[$i] $by0 $px[$i+1] $by1 36 36 "12_animals\${bn}_peck_${i}.png" "bottom" }
    $rx = @(1290, 1368, 1444, 1522)
    for ($i = 0; $i -lt 3; $i++) { Save-SpriteFixedBox $s12 $rx[$i] $by0 $rx[$i+1] $by1 36 36 "12_animals\${bn}_rest_${i}.png" "bottom" }
}
Save-SpriteFixedBox $s12 215 888 282 1005 24 24 "12_animals\egg_single.png" "center"
Save-SpriteFixedBox $s12 955 888 1115 1005 40 36 "12_animals\nest_eggs.png" "bottom"

Write-Host "[12/13] Slicing Category 14 — VFX & Interactive Beacons..."
$s14A = Get-Sheet "Category 14  Effects & Environmental Animation Sprite Sheets\2d061543-b7f6-49c2-b9e9-10f3bb532eff.png"
$s14B = Get-Sheet "Category 14  Effects & Environmental Animation Sprite Sheets\345454aa-8158-4775-87a9-f587f8c2dc57.png"
$vfxCols = @( @(245, 395), @(425, 588), @(608, 772), @(792, 956), @(976, 1125), @(1150, 1295) )
$vfxRows = @(
    @{ Name="till";           Y0=6;   Y1=85  },
    @{ Name="water_drop";     Y0=100; Y1=172 },
    @{ Name="water_splash";   Y0=186; Y1=262 },
    @{ Name="seed_pop";       Y0=266; Y1=338 },
    @{ Name="harvest_leaves"; Y0=354; Y1=430 },
    @{ Name="sparkle_ring";   Y0=432; Y1=520 },
    @{ Name="repair_hammer";  Y0=520; Y1=600 },
    @{ Name="wind_leaf";      Y0=614; Y1=672 },
    @{ Name="sparkle_burst";  Y0=762; Y1=830 },
    @{ Name="excl";           Y0=840; Y1=908 },
    @{ Name="quest_complete"; Y0=914; Y1=1020 }
)
foreach ($vr in $vfxRows) {
    for ($fi = 0; $fi -lt 6; $fi++) {
        $cx = $vfxCols[$fi]
        Save-SpriteFixedBox $s14A $cx[0] $vr.Y0 $cx[1] $vr.Y1 48 48 "14_vfx\$($vr.Name)_${fi}.png" "center"
    }
}
$inspCols = @( @(830,925), @(965,1070), @(1100,1208), @(1245,1350), @(1395,1490) )
for ($fi = 0; $fi -lt 5; $fi++) { Save-SpriteFixedBox $s14B $inspCols[$fi][0] 672 $inspCols[$fi][1] 806 48 48 "14_vfx\inspect_${fi}.png" "center" }
$talkCols = @( @(45,135), @(175,290), @(320,432), @(462,570), @(605,695) )
for ($fi = 0; $fi -lt 5; $fi++) { Save-SpriteFixedBox $s14B $talkCols[$fi][0] 842 $talkCols[$fi][1] 1006 48 48 "14_vfx\talk_${fi}.png" "center" }

Write-Host "[13/13] Generating QA Contact Sheet..."
function Build-ContactSheet([string[]]$paths, [string]$outFile, [int]$cols = 5, [int]$cellW = 155, [int]$cellH = 120) {
    $rows = [Math]::Max(1, [int][Math]::Ceiling($paths.Count / [double]$cols))
    $sheet = New-Object System.Drawing.Bitmap(($cols * $cellW), ($rows * $cellH), [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($sheet)
    $g.Clear([System.Drawing.Color]::FromArgb(255, 22, 38, 28))
    $font = New-Object System.Drawing.Font("Consolas", 8)
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 245, 235, 208))
    $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(120, 140, 110, 70), 1)
    for ($i = 0; $i -lt $paths.Count; $i++) {
        $c = $i % $cols; $r = [int][Math]::Floor($i / $cols)
        $x = $c * $cellW; $y = $r * $cellH
        $g.DrawRectangle($pen, $x, $y, $cellW - 1, $cellH - 1)
        $p = $paths[$i]
        if (Test-Path $p) {
            $im = [System.Drawing.Bitmap]::new($p)
            $availH = $cellH - 22; $availW = $cellW - 8
            $sc = [Math]::Min($availW / [double]$im.Width, $availH / [double]$im.Height)
            $dw = [Math]::Max(1, [int]($im.Width * $sc)); $dh = [Math]::Max(1, [int]($im.Height * $sc))
            $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
            $g.DrawImage($im, $x + [int](($cellW - $dw)/2), $y + 4 + [int](($availH - $dh)/2), $dw, $dh)
            $im.Dispose()
        }
        $lbl = (Split-Path $p -Leaf).Replace(".png", "")
        if ($lbl.Length -gt 22) { $lbl = $lbl.Substring(0, 22) }
        $g.DrawString($lbl, $font, $brush, $x + 3, $y + $cellH - 16)
    }
    $pen.Dispose(); $brush.Dispose(); $font.Dispose(); $g.Dispose()
    $sheet.Save($outFile, [System.Drawing.Imaging.ImageFormat]::Png)
    $sheet.Dispose()
}

$qaFixed = @(
    (Join-Path $outRoot "01_terrain\map01a_terrain_foundation.png"),
    (Join-Path $outRoot "01_terrain\outer_canopy_grass.png"),
    (Join-Path $outRoot "01_terrain\scatter\flowers_pink.png"),
    (Join-Path $outRoot "01_terrain\scatter\flowers_white.png"),
    (Join-Path $outRoot "01_terrain\scatter\flowers_yellow.png"),
    (Join-Path $outRoot "03_structures\workbench.png"),
    (Join-Path $outRoot "03_structures\chopping_block.png"),
    (Join-Path $outRoot "04_soil_plots\border_h.png"),
    (Join-Path $outRoot "04_soil_plots\border_v.png"),
    (Join-Path $outRoot "05_crops\tomato_3.png"),
    (Join-Path $outRoot "09_props\repair_materials_tin.png"),
    (Join-Path $outRoot "09_props\repair_materials_wood.png"),
    (Join-Path $outRoot "10_interior\santo_frame.png"),
    (Join-Path $outRoot "10_interior\walis_tambo.png"),
    (Join-Path $outRoot "11_tools_items\wood.png"),
    (Join-Path $outRoot "11_tools_items\bamboo.png"),
    (Join-Path $outRoot "11_tools_items\corrugated_tin.png"),
    (Join-Path $outRoot "11_tools_items\nails.png"),
    (Join-Path $outRoot "11_tools_items\rope.png"),
    (Join-Path $outRoot "11_tools_items\tool_hoe.png")
)
Build-ContactSheet $qaFixed (Join-Path $toolsDir "qa_fixed_slices.png") 5 160 120

foreach ($v in $script:bitmapCache.Values) { $v.Dispose() }
$totalOut = (Get-ChildItem $outRoot -Recurse -File).Count
Write-Host "DONE! Exported $totalOut clean files into $outRoot (ZERO legacy character sprites)."
