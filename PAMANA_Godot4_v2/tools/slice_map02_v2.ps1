# PAMANA Map 02 (Barangay Village & Barangay Hall Interior) — Asset Slicer & Organizer
# Source (READ-ONLY): C:\Users\ADMIN\Documents\Pamana Game Assets\2nd Map Assets
# Target Project: C:\Users\ADMIN\.gemini\antigravity\scratch\PAMANA_Godot4_v2\art\map02
# Skips misplaced MAP 01A terrain copy inside Category 11.

Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = "Stop"

Add-Type -TypeDefinition @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public static class Map02Enhancer {
    public static void SharpenBitmap(Bitmap bmp, double amount) {
        int w = bmp.Width, h = bmp.Height;
        var rect = new Rectangle(0, 0, w, h);
        var bd = bmp.LockBits(rect, ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
        int stride = Math.Abs(bd.Stride);
        byte[] src = new byte[stride * h];
        byte[] dst = new byte[stride * h];
        Marshal.Copy(bd.Scan0, src, 0, src.Length);
        Array.Copy(src, dst, src.Length);

        for (int y = 1; y < h - 1; y++) {
            int row = y * stride;
            for (int x = 1; x < w - 1; x++) {
                int o = row + x * 4;
                if (src[o + 3] < 220) continue;
                if (src[o - 4 + 3] < 200 || src[o + 4 + 3] < 200 || src[o - stride + 3] < 200 || src[o + stride + 3] < 200) continue;
                for (int c = 0; c < 3; c++) {
                    int blur = (src[o - stride + c] + src[o + stride + c] + src[o - 4 + c] + src[o + 4 + c] + 4 * src[o + c]) >> 3;
                    int v = (int)Math.Round(src[o + c] + amount * (src[o + c] - blur));
                    if (v < 0) v = 0; else if (v > 255) v = 255;
                    dst[o + c] = (byte)v;
                }
            }
        }
        Marshal.Copy(dst, 0, bd.Scan0, dst.Length);
        bmp.UnlockBits(bd);
    }

    public static void EnhanceMap02Terrain(Bitmap bmp) {
        int w = bmp.Width, h = bmp.Height;
        var bd = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
        int stride = Math.Abs(bd.Stride);
        byte[] src = new byte[stride * h];
        byte[] tmp = new byte[stride * h];
        byte[] dst = new byte[stride * h];
        Marshal.Copy(bd.Scan0, src, 0, src.Length);
        Array.Copy(src, tmp, src.Length);
        Array.Copy(src, dst, src.Length);

        // Grid-free 2-radius separable blur + edge-preserving unsharp mask (ZERO tile stamping)
        for (int y = 0; y < h; y++) {
            int row = y * stride;
            for (int x = 2; x < w - 2; x++) {
                int o = row + x * 4;
                if (src[o + 3] < 245) continue;
                for (int c = 0; c < 3; c++) {
                    tmp[o + c] = (byte)((src[o - 8 + c] + src[o - 4 + c] + src[o + c] + src[o + 4 + c] + src[o + 8 + c]) / 5);
                }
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
                    int val = (int)Math.Round(src[o + c] + 1.05 * (src[o + c] - bl));
                    if (val < 0) val = 0; else if (val > 255) val = 255;
                    dst[o + c] = (byte)val;
                }
            }
        }
        Marshal.Copy(dst, 0, bd.Scan0, dst.Length);
        bmp.UnlockBits(bd);
    }
}
"@ -ReferencedAssemblies System.Drawing

$srcRoot = "C:\Users\ADMIN\Documents\Pamana Game Assets\2nd Map Assets"
$genTerrainSrc = "C:\Users\ADMIN\.gemini\antigravity\brain\0b9e59f0-6267-4b6c-88c8-9dfbba8541c1\map02_terrain_gen_v2_1795692778103.jpg"
$refTerrainSrc = "C:\Users\ADMIN\.gemini\antigravity\brain\0b9e59f0-6267-4b6c-88c8-9dfbba8541c1\.user_uploaded\media_1795677542319_62356e43.jpg"
$terrainSrc = if (Test-Path $genTerrainSrc) { $genTerrainSrc } else { $refTerrainSrc }
$gridDebugOut = "C:\Users\ADMIN\.gemini\antigravity\brain\0b9e59f0-6267-4b6c-88c8-9dfbba8541c1\scratch\map02_terrain_grid.png"
$projRoot = "C:\Users\ADMIN\.gemini\antigravity\scratch\PAMANA_Godot4_v2"
$outRoot = Join-Path $projRoot "art\map02"

$subDirs = @(
    "01_terrain",
    "02_roads_plaza",
    "03_buildings",
    "04_mercado_props",
    "05_pandayan_props",
    "06_barangay_hall_props",
    "07_plaza",
    "08_vegetation",
    "09_fences_gates",
    "10_household_props",
    "11_paddies_gardens",
    "12_signage",
    "13_story_interactive",
    "14_barangay_interior",
    "14_barangay_interior\modular",
    "15_reference"
)
foreach ($d in $subDirs) {
    $full = Join-Path $outRoot $d
    if (-not (Test-Path $full)) { New-Item -ItemType Directory -Path $full -Force | Out-Null }
}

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

function Find-RowBandsRegion([System.Drawing.Bitmap]$bmp, [int]$x0, [int]$y0, [int]$x1, [int]$y1, [int]$alphaThresh = 40, [int]$minGap = 4, [int]$minHeight = 10) {
    $pd = Get-PixelData $bmp
    $x0 = [Math]::Max(0, $x0); $y0 = [Math]::Max(0, $y0)
    $x1 = [Math]::Min($pd.W - 1, $x1); $y1 = [Math]::Min($pd.H - 1, $y1)
    $stride = $pd.Stride; $bytes = $pd.Bytes
    $rows = New-Object System.Collections.Generic.List[object]
    $inRun = $false; $rStart = 0; $gap = 0; $lastOn = 0
    for ($y = $y0; $y -le $y1; $y++) {
        $base = $y * $stride; $cnt = 0
        for ($x = $x0; $x -le $x1; $x++) {
            if ($bytes[$base + $x * 4 + 3] -ge $alphaThresh) { $cnt++; if ($cnt -ge 3) { break } }
        }
        if ($cnt -ge 3) {
            if (-not $inRun) { $inRun = $true; $rStart = $y }
            $lastOn = $y; $gap = 0
        } elseif ($inRun) {
            $gap++
            if ($gap -gt $minGap) {
                if (($lastOn - $rStart + 1) -ge $minHeight) { $rows.Add(@($rStart, $lastOn)) }
                $inRun = $false
            }
        }
    }
    if ($inRun -and (($lastOn - $rStart + 1) -ge $minHeight)) { $rows.Add(@($rStart, $lastOn)) }
    return ,$rows.ToArray()
}

function Find-ColRunsRegion([System.Drawing.Bitmap]$bmp, [int]$x0, [int]$y0, [int]$x1, [int]$y1, [int]$alphaThresh = 40, [int]$minGap = 5, [int]$minWidth = 8) {
    $pd = Get-PixelData $bmp
    $x0 = [Math]::Max(0, $x0); $y0 = [Math]::Max(0, $y0)
    $x1 = [Math]::Min($pd.W - 1, $x1); $y1 = [Math]::Min($pd.H - 1, $y1)
    $stride = $pd.Stride; $bytes = $pd.Bytes
    $cols = New-Object System.Collections.Generic.List[object]
    $inRun = $false; $cStart = 0; $gap = 0; $lastOn = 0
    for ($x = $x0; $x -le $x1; $x++) {
        $on = $false
        for ($y = $y0; $y -le $y1; $y++) {
            if ($bytes[$y * $stride + $x * 4 + 3] -ge $alphaThresh) { $on = $true; break }
        }
        if ($on) {
            if (-not $inRun) { $inRun = $true; $cStart = $x }
            $lastOn = $x; $gap = 0
        } elseif ($inRun) {
            $gap++
            if ($gap -gt $minGap) {
                if (($lastOn - $cStart + 1) -ge $minWidth) { $cols.Add(@($cStart, $lastOn)) }
                $inRun = $false
            }
        }
    }
    if ($inRun -and (($lastOn - $cStart + 1) -ge $minWidth)) { $cols.Add(@($cStart, $lastOn)) }
    return ,$cols.ToArray()
}

function Get-TightBox([System.Drawing.Bitmap]$bmp, [int]$x0, [int]$y0, [int]$x1, [int]$y1, [int]$alphaThresh = 36) {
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

$script:savedCount = 0

function Save-Cell([System.Drawing.Bitmap]$src, [int]$x0, [int]$y0, [int]$x1, [int]$y1, [int]$outW, [int]$outH, [string]$relOut, [bool]$keepAspect = $true, [string]$align = "bottom", [bool]$binarize = $true, [bool]$forceOpaque = $false, [int]$inset = 0, [bool]$sharpen = $false) {
    $box = Get-TightBox $src $x0 $y0 $x1 $y1 36
    if ($inset -gt 0) {
        $ix = [Math]::Min($inset, [int]($box.Width / 6))
        $iy = [Math]::Min($inset, [int]($box.Height / 6))
        $box = [System.Drawing.Rectangle]::new($box.X + $ix, $box.Y + $iy, [Math]::Max(8, $box.Width - 2 * $ix), [Math]::Max(8, $box.Height - 2 * $iy))
    }
    $out = Resize-Clean $src $box $outW $outH $keepAspect $align $binarize $forceOpaque
    if ($sharpen) { [Map02Enhancer]::SharpenBitmap($out, 0.85) }
    $out.Save((Join-Path $outRoot $relOut), [System.Drawing.Imaging.ImageFormat]::Png)
    $out.Dispose()
    $script:savedCount++
}

function Save-GridPick([System.Drawing.Bitmap]$src, [object[]]$picks, [int]$x0 = 0, [int]$y0 = 0, [int]$x1 = -1, [int]$y1 = -1, [int]$minGapX = 3, [int]$minGapY = 4, [int]$bandThresh = 140) {
    if ($x1 -lt 0) { $x1 = $src.Width - 1 }
    if ($y1 -lt 0) { $y1 = $src.Height - 1 }
    $rows = Find-RowBandsRegion $src $x0 $y0 $x1 $y1 $bandThresh $minGapY 10
    $rowCols = @{}
    foreach ($p in $picks) {
        $r = [int]$p.r; $c = [int]$p.c
        if ($r -ge $rows.Count) { throw "Row $r out of range (rows=$($rows.Count)) for $($p.out)" }
        if (-not $rowCols.ContainsKey($r)) {
            $rb = $rows[$r]
            $rowCols[$r] = Find-ColRunsRegion $src $x0 $rb[0] $x1 $rb[1] $bandThresh $minGapX 8
        }
        $cols = $rowCols[$r]
        if ($c -ge $cols.Count) { throw "Col $c out of range in row $r (cols=$($cols.Count)) for $($p.out)" }
        $rb = $rows[$r]; $cb = $cols[$c]
        $keepAsp = if ($p.ContainsKey("keepAspect")) { [bool]$p.keepAspect } else { $true }
        $align = if ($p.ContainsKey("align")) { [string]$p.align } else { "bottom" }
        $bin = if ($p.ContainsKey("binarize")) { [bool]$p.binarize } else { $true }
        $opaq = if ($p.ContainsKey("opaque")) { [bool]$p.opaque } else { $false }
        $inset = if ($p.ContainsKey("inset")) { [int]$p.inset } else { 0 }
        $sharp = if ($p.ContainsKey("sharpen")) { [bool]$p.sharpen } else { $false }
        Save-Cell $src $cb[0] $rb[0] $cb[1] $rb[1] ([int]$p.w) ([int]$p.h) $p.out $keepAsp $align $bin $opaq $inset $sharp
    }
}

Write-Host "[01/15] Slicing Category 01 — Ground & Terrain Tilesets..."
$s01a = Get-Sheet "Category 01 Ground & Terrain Tilesets\42eae98e-47dd-44f4-82ac-09d9a37d41f4.png"
Save-GridPick $s01a @(
    @{ r=0; c=0; w=64; h=64; out="01_terrain\grass_tile_0.png"; keepAspect=$false; binarize=$false; opaque=$true; inset=3 },
    @{ r=0; c=1; w=64; h=64; out="01_terrain\grass_tile_1.png"; keepAspect=$false; binarize=$false; opaque=$true; inset=3 },
    @{ r=0; c=3; w=64; h=64; out="01_terrain\grass_tile_flowers.png"; keepAspect=$false; binarize=$false; opaque=$true; inset=3 },
    @{ r=0; c=7; w=64; h=64; out="01_terrain\grass_tile_dark.png"; keepAspect=$false; binarize=$false; opaque=$true; inset=10 },
    @{ r=1; c=0; w=64; h=64; out="01_terrain\dirt_tile_0.png"; keepAspect=$false; binarize=$false; opaque=$true; inset=3 },
    @{ r=1; c=1; w=64; h=64; out="01_terrain\dirt_tile_1.png"; keepAspect=$false; binarize=$false; opaque=$true; inset=3 },
    @{ r=1; c=2; w=64; h=64; out="01_terrain\dirt_tile_2.png"; keepAspect=$false; binarize=$false; opaque=$true; inset=3 },
    @{ r=7; c=0; w=36; h=32; out="01_terrain\scatter_rock_1.png"; sharpen=$true },
    @{ r=7; c=1; w=48; h=36; out="01_terrain\scatter_rock_2.png"; sharpen=$true },
    @{ r=7; c=2; w=56; h=40; out="01_terrain\scatter_rock_3.png"; sharpen=$true },
    @{ r=7; c=14; w=52; h=40; out="01_terrain\scatter_flowers_1.png"; sharpen=$true },
    @{ r=7; c=15; w=52; h=40; out="01_terrain\scatter_flowers_2.png"; sharpen=$true },
    @{ r=7; c=16; w=52; h=40; out="01_terrain\scatter_flowers_3.png"; sharpen=$true },
    @{ r=7; c=17; w=52; h=40; out="01_terrain\scatter_flowers_4.png"; sharpen=$true }
)
# Convert grass_tile_dark.png into a 128x128 2x2 mirror-seamless backdrop tile (zero square boxes)
$darkTilePath = Join-Path $outRoot "01_terrain\grass_tile_dark.png"
$darkBytes = [System.IO.File]::ReadAllBytes($darkTilePath)
$darkMs = New-Object System.IO.MemoryStream(, $darkBytes)
$dq = [System.Drawing.Bitmap]::new($darkMs)
$darkSeamless = New-Object System.Drawing.Bitmap(128, 128, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$dg = [System.Drawing.Graphics]::FromImage($darkSeamless)
$dg.DrawImage($dq, 0, 0, 64, 64)
$dFlipX = $dq.Clone(); $dFlipX.RotateFlip([System.Drawing.RotateFlipType]::RotateNoneFlipX); $dg.DrawImage($dFlipX, 64, 0, 64, 64)
$dFlipY = $dq.Clone(); $dFlipY.RotateFlip([System.Drawing.RotateFlipType]::RotateNoneFlipY); $dg.DrawImage($dFlipY, 0, 64, 64, 64)
$dFlipXY = $dq.Clone(); $dFlipXY.RotateFlip([System.Drawing.RotateFlipType]::RotateNoneFlipXY); $dg.DrawImage($dFlipXY, 64, 64, 64, 64)
$dg.Dispose(); $dq.Dispose(); $dFlipX.Dispose(); $dFlipY.Dispose(); $dFlipXY.Dispose(); $darkMs.Dispose()
$darkSeamless.Save($darkTilePath, [System.Drawing.Imaging.ImageFormat]::Png)
$darkSeamless.Dispose()

$s01b = Get-Sheet "Category 01 Ground & Terrain Tilesets\824a26e7-0bdd-4475-9c9b-a475289d5124.png"
Save-GridPick $s01b @(
    @{ r=0; c=0; w=72; h=52; out="01_terrain\stone_embankment_1.png"; sharpen=$true },
    @{ r=0; c=1; w=72; h=52; out="01_terrain\stone_embankment_2.png"; sharpen=$true }
) 0 605 510 705

Write-Host "[00/15] Building Crisp 2x Enhanced MAP 02 Terrain Foundation (3600x2880 -> 1800x1440 world)..."
if (Test-Path $terrainSrc) {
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

    $visited = New-Object bool[] ($tw * $th)
    $q = New-Object System.Collections.Generic.Queue[int]
    for ($x = 0; $x -lt $tw; $x++) {
        foreach ($y in @(0, ($th - 1))) {
            $idx = $y * $tw + $x; $o = $y * $tStride + $x * 4
            if ($tBuf[$o] -le 26 -and $tBuf[$o+1] -le 26 -and $tBuf[$o+2] -le 26) { $visited[$idx] = $true; $q.Enqueue($idx) }
        }
    }
    for ($y = 0; $y -lt $th; $y++) {
        foreach ($x in @(0, ($tw - 1))) {
            $idx = $y * $tw + $x; $o = $y * $tStride + $x * 4
            if (-not $visited[$idx] -and $tBuf[$o] -le 26 -and $tBuf[$o+1] -le 26 -and $tBuf[$o+2] -le 26) { $visited[$idx] = $true; $q.Enqueue($idx) }
        }
    }
    while ($q.Count -gt 0) {
        $cur = $q.Dequeue()
        $cx = $cur % $tw; $cy = [int][Math]::Floor($cur / $tw)
        $o = $cy * $tStride + $cx * 4
        $tBuf[$o] = 0; $tBuf[$o+1] = 0; $tBuf[$o+2] = 0; $tBuf[$o+3] = 0
        if ($cx -gt 0) { $n = $cur - 1; if (-not $visited[$n]) { $no = $o - 4; if ($tBuf[$no] -le 30 -and $tBuf[$no+1] -le 30 -and $tBuf[$no+2] -le 30) { $visited[$n] = $true; $q.Enqueue($n) } } }
        if ($cx -lt ($tw - 1)) { $n = $cur + 1; if (-not $visited[$n]) { $no = $o + 4; if ($tBuf[$no] -le 30 -and $tBuf[$no+1] -le 30 -and $tBuf[$no+2] -le 30) { $visited[$n] = $true; $q.Enqueue($n) } } }
        if ($cy -gt 0) { $n = $cur - $tw; if (-not $visited[$n]) { $no = $o - $tStride; if ($tBuf[$no] -le 30 -and $tBuf[$no+1] -le 30 -and $tBuf[$no+2] -le 30) { $visited[$n] = $true; $q.Enqueue($n) } } }
        if ($cy -lt ($th - 1)) { $n = $cur + $tw; if (-not $visited[$n]) { $no = $o + $tStride; if ($tBuf[$no] -le 30 -and $tBuf[$no+1] -le 30 -and $tBuf[$no+2] -le 30) { $visited[$n] = $true; $q.Enqueue($n) } } }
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

    # Measure tight flood-keyed island bbox and map into reference island dest rect (4, 102, 3596, 2683)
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
        [System.Drawing.Rectangle]::new(4, 102, 3596, 2683)
    } else {
        [System.Drawing.Rectangle]::new(0, 0, 3600, 2880)
    }

    $up = New-Object System.Drawing.Bitmap(3600, 2880, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $gu = [System.Drawing.Graphics]::FromImage($up)
    $gu.Clear([System.Drawing.Color]::Transparent)
    $gu.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $gu.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
    $gu.DrawImage($tBmp, $dstRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)
    $gu.Dispose(); $tBmp.Dispose()
    [Map02Enhancer]::EnhanceMap02Terrain($up)
    $up.Save((Join-Path $outRoot "01_terrain\map02_terrain_foundation.png"), [System.Drawing.Imaging.ImageFormat]::Png)

    # Save 100px coordinate-grid preview in scratch dir for exact prop placement
    $gridBmp = New-Object System.Drawing.Bitmap(1800, 1440, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $gg = [System.Drawing.Graphics]::FromImage($gridBmp)
    $gg.Clear([System.Drawing.Color]::FromArgb(20, 38, 28))
    $gg.DrawImage($up, 0, 0, 1800, 1440)
    $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(145, 0, 255, 255), 1)
    $font = New-Object System.Drawing.Font("Consolas", 14, [System.Drawing.FontStyle]::Bold)
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Yellow)
    for ($gx = 0; $gx -lt 1800; $gx += 100) {
        $gg.DrawLine($pen, $gx, 0, $gx, 1440)
        $gg.DrawString("$gx", $font, $brush, $gx + 3, 4)
    }
    for ($gy = 0; $gy -lt 1440; $gy += 100) {
        $gg.DrawLine($pen, 0, $gy, 1800, $gy)
        $gg.DrawString("$gy", $font, $brush, 4, $gy + 3)
    }
    $pen.Dispose(); $font.Dispose(); $brush.Dispose(); $gg.Dispose()
    $gridBmp.Save($gridDebugOut, [System.Drawing.Imaging.ImageFormat]::Png)
    $gridBmp.Dispose(); $up.Dispose()
    $script:savedCount++
}

Write-Host "[02/15] Slicing Category 02 — Roads Pathways & Plaza Tilesets..."
$s02a = Get-Sheet "Category 02 Roads Pathways & Plaza Tilesets\5cf0d19d-84d3-4d02-9daf-9165cc6b009f.png"
Save-GridPick $s02a @(
    @{ r=0; c=0; w=64; h=64; out="02_roads_plaza\road_dirt_plain.png"; keepAspect=$false; binarize=$false; opaque=$true; inset=3 },
    @{ r=0; c=1; w=64; h=64; out="02_roads_plaza\road_dirt_h.png"; keepAspect=$false; binarize=$false; opaque=$true; inset=2 },
    @{ r=0; c=2; w=64; h=64; out="02_roads_plaza\road_dirt_v.png"; keepAspect=$false; binarize=$false; opaque=$true; inset=2 },
    @{ r=3; c=0; w=64; h=64; out="02_roads_plaza\cobble_tile_0.png"; keepAspect=$false; binarize=$false; opaque=$true; inset=3 },
    @{ r=3; c=1; w=64; h=64; out="02_roads_plaza\cobble_tile_1.png"; keepAspect=$false; binarize=$false; opaque=$true; inset=3 }
)
Save-GridPick $s02a @(
    @{ r=0; c=0; w=384; h=384; out="02_roads_plaza\plaza_cobble_circle.png"; align="center"; sharpen=$true }
) 0 555 ($s02a.Width - 1) 758
Save-GridPick $s02a @(
    @{ r=0; c=0; w=52; h=36; out="02_roads_plaza\stepping_stone_1.png"; sharpen=$true },
    @{ r=0; c=2; w=56; h=40; out="02_roads_plaza\stepping_stone_2.png"; sharpen=$true },
    @{ r=0; c=4; w=64; h=42; out="02_roads_plaza\stepping_stone_2a.png"; sharpen=$true },
    @{ r=0; c=9; w=88; h=46; out="02_roads_plaza\stepping_stone_group.png"; sharpen=$true }
) 0 762 ($s02a.Width - 1) 860 3 4 128
$s02b = Get-Sheet "Category 02 Roads Pathways & Plaza Tilesets\cd68446d-8f67-40ac-a8d5-c19b442ab027.png"
Save-GridPick $s02b @(
    @{ r=5; c=3; w=72; h=60; out="02_roads_plaza\stairs_grass_stone.png"; sharpen=$true }
)

Write-Host "[03/15] Slicing Category 03 — Residential Houses, Barangay Hall, Mercado & Pandayan..."
$s03a = Get-Sheet "Category 03 Residential Houses & Modular Architecture\e6bc0e0c-24df-4b62-a65e-8b9ec235b105.png"
Save-GridPick $s03a @(
    @{ r=0; c=0; w=264; h=172; out="03_buildings\lola_selya_house.png" },
    @{ r=0; c=1; w=286; h=172; out="03_buildings\reyes_house.png" },
    @{ r=1; c=0; w=264; h=172; out="03_buildings\aling_rosa_house.png" }
)
$s03b = Get-Sheet "Category 03 Residential Houses & Modular Architecture\ef4b58fc-50ba-49ac-8657-023e2c6f37f1.png"
Save-GridPick $s03b @(
    @{ r=0; c=0; w=340; h=248; out="03_buildings\barangay_hall.png" },
    @{ r=1; c=0; w=296; h=168; out="03_buildings\santos_house.png" },
    @{ r=1; c=1; w=276; h=168; out="03_buildings\tomas_belen_house.png" }
)
$s03c = Get-Sheet "Category 03 Residential Houses & Modular Architecture\6571494b-2ddb-4eab-9f7c-89af401798e3.png"
Save-GridPick $s03c @(
    @{ r=0; c=0; w=74; h=92; out="03_buildings\mercado_barrel_shed.png" },
    @{ r=0; c=1; w=126; h=112; out="03_buildings\mercado_stall_nestor.png" },
    @{ r=0; c=2; w=116; h=108; out="03_buildings\mercado_stall_nelson.png" },
    @{ r=1; c=0; w=268; h=168; out="03_buildings\pandayan_blacksmith.png" }
)

Write-Host "[04/15] Slicing Category 04 — Mercado Market Props & Produce..."
$s04a = Get-Sheet "Category 04 Mercado Market Props & Merchandise\27d85e10-a51e-4e0e-9796-6b678c324e48.png"
Save-GridPick $s04a @(
    @{ r=0; c=2; w=36; h=34; out="04_mercado_props\crate_open.png" },
    @{ r=0; c=6; w=38; h=38; out="04_mercado_props\crate_closed.png" },
    @{ r=1; c=5; w=54; h=48; out="04_mercado_props\crate_stack_3.png" },
    @{ r=2; c=2; w=32; h=42; out="04_mercado_props\barrel_open.png" },
    @{ r=2; c=6; w=32; h=42; out="04_mercado_props\barrel_closed.png" },
    @{ r=3; c=1; w=38; h=24; out="04_mercado_props\bilao_empty.png" },
    @{ r=3; c=4; w=32; h=30; out="04_mercado_props\basket_woven.png" },
    @{ r=3; c=7; w=34; h=38; out="04_mercado_props\bayong_pink.png" },
    @{ r=4; c=4; w=34; h=38; out="04_mercado_props\sack_palay.png" },
    @{ r=5; c=1; w=34; h=40; out="04_mercado_props\clay_jar_lg.png" }
)
$s04b = Get-Sheet "Category 04 Mercado Market Props & Merchandise\3f373ea4-b8fc-41a2-8279-b216378d8b3a.png"
Save-GridPick $s04b @(
    @{ r=2; c=0; w=44; h=32; out="04_mercado_props\bilao_pechay.png" },
    @{ r=2; c=1; w=44; h=32; out="04_mercado_props\bilao_eggplant.png" },
    @{ r=2; c=2; w=44; h=32; out="04_mercado_props\bilao_tomato.png" },
    @{ r=2; c=6; w=44; h=32; out="04_mercado_props\bilao_banana.png" },
    @{ r=3; c=0; w=40; h=36; out="04_mercado_props\crate_pechay.png" },
    @{ r=3; c=3; w=40; h=36; out="04_mercado_props\crate_tomato.png" },
    @{ r=3; c=4; w=40; h=36; out="04_mercado_props\crate_eggplant.png" },
    @{ r=3; c=9; w=40; h=36; out="04_mercado_props\crate_banana.png" }
)

Write-Host "[05/15] Slicing Category 05 — Pandayan Equipment & Workshop Props..."
$s05a = Get-Sheet "Category 05 Pandayan Equipment & Workshop Props\478702ec-e533-4cf6-9a3e-ec681922a221.png"
Save-GridPick $s05a @(
    @{ r=0; c=0; w=76; h=76; out="05_pandayan_props\forge_lit.png" },
    @{ r=0; c=2; w=46; h=46; out="05_pandayan_props\anvil_stump.png" }
) 0 0 844 274 2 4 140
Save-GridPick $s05a @(
    @{ r=0; c=0; w=48; h=46; out="05_pandayan_props\grindstone.png" },
    @{ r=0; c=1; w=52; h=46; out="05_pandayan_props\bellows.png" },
    @{ r=0; c=2; w=68; h=48; out="05_pandayan_props\workbench_vise.png" }
) 845 0 ($s05a.Width - 1) 268 2 4 140
Save-Cell $s05a 705 282 934 478 56 48 "05_pandayan_props\tool_rack_hammers.png"
Save-Cell $s05a 1280 282 1526 478 58 48 "05_pandayan_props\tool_rack_bolos.png"
Save-GridPick $s05a @(
    @{ r=0; c=0; w=38; h=30; out="05_pandayan_props\coal_pile.png" }
) 0 635 ($s05a.Width - 1) 748 2 4 140
Save-Cell $s05a 428 635 574 748 42 30 "05_pandayan_props\iron_ingots.png"
Save-GridPick $s05a @(
    @{ r=0; c=0; w=46; h=34; out="05_pandayan_props\logs_stack.png" },
    @{ r=0; c=3; w=46; h=34; out="05_pandayan_props\lumber_stack.png" },
    @{ r=0; c=7; w=44; h=34; out="05_pandayan_props\quench_trough.png" },
    @{ r=0; c=8; w=30; h=36; out="05_pandayan_props\quench_bucket.png" }
) 0 750 ($s05a.Width - 1) 876 2 4 140

Write-Host "[06/15] Slicing Category 06 — Barangay Hall & Community Props..."
$s06a = Get-Sheet "Category 06 Barangay Hall & Community Props\058e4789-20b7-418d-86dc-59d96dbf162d.png"
Save-GridPick $s06a @(
    @{ r=0; c=0; w=64; h=118; out="06_barangay_hall_props\barangay_flagpole.png" },
    @{ r=0; c=3; w=64; h=64; out="06_barangay_hall_props\barangay_seal.png"; align="center" },
    @{ r=0; c=4; w=112; h=54; out="06_barangay_hall_props\barangay_hall_sign.png"; align="center" },
    @{ r=1; c=0; w=82; h=62; out="06_barangay_hall_props\noticeboard_empty.png" },
    @{ r=1; c=1; w=82; h=62; out="06_barangay_hall_props\noticeboard_posted.png" },
    @{ r=1; c=2; w=82; h=62; out="06_barangay_hall_props\noticeboard_weathered.png" },
    @{ r=1; c=3; w=82; h=62; out="06_barangay_hall_props\noticeboard_rally.png" },
    @{ r=3; c=4; w=32; h=36; out="06_barangay_hall_props\deed_map_icon.png" },
    @{ r=3; c=8; w=30; h=36; out="06_barangay_hall_props\ledger_brown.png" },
    @{ r=3; c=10; w=36; h=34; out="06_barangay_hall_props\archive_box.png" }
)
Save-GridPick $s06a @(
    @{ r=0; c=0; w=64; h=38; out="06_barangay_hall_props\stone_planter_1.png" },
    @{ r=0; c=1; w=64; h=38; out="06_barangay_hall_props\stone_planter_2.png" },
    @{ r=0; c=2; w=32; h=44; out="06_barangay_hall_props\pot_palm.png" },
    @{ r=0; c=5; w=30; h=38; out="06_barangay_hall_props\pot_pink_flowers.png" }
) 0 658 ($s06a.Width - 1) 855 2 4 140

Write-Host "[07/15] Slicing Category 07 — Plaza & Public Space Assets (with X-split on tree/planter sheet)..."
$s07a = Get-Sheet "Category 07 Plaza & Public Space Assets\1fda6aa1-1498-45db-b4f1-55004084643a.png"
Save-GridPick $s07a @(
    @{ r=0; c=0; w=44; h=90; out="07_plaza\lamp_single_left.png" },
    @{ r=0; c=2; w=54; h=94; out="07_plaza\lamp_banners_2.png" },
    @{ r=0; c=3; w=64; h=94; out="07_plaza\lamp_banners_3.png" },
    @{ r=0; c=4; w=56; h=92; out="07_plaza\lamp_double.png" },
    @{ r=0; c=5; w=44; h=90; out="07_plaza\lamp_single_right.png" }
)
$s07b = Get-Sheet "Category 07 Plaza & Public Space Assets\9acdfd83-58e4-4bed-80fc-58abbc25ed53.png"
$s07bTree = $s07b.Clone((New-Object System.Drawing.Rectangle(0, 0, $s07b.Width, $s07b.Height)), [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$maxXTree = [Math]::Min(720, $s07bTree.Width - 1)
for ($py = 685; $py -lt $s07bTree.Height; $py++) {
    for ($px = 564; $px -le $maxXTree; $px++) {
        $s07bTree.SetPixel($px, $py, [System.Drawing.Color]::FromArgb(0, 0, 0, 0))
    }
}
Save-Cell $s07bTree 0 0 715 ($s07bTree.Height - 1) 336 356 "07_plaza\plaza_tree_center.png" $true "bottom" $true $false 0 $true
$s07bTree.Dispose()
# Crop planters explicitly without clipping the left curved stone wall (PlanterFlowers starts x=712)
$s07bPlanter = $s07b.Clone((New-Object System.Drawing.Rectangle(0, 0, $s07b.Width, $s07b.Height)), [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
for ($py = 415; $py -le 455; $py++) {
    for ($px = 710; $px -le 724; $px++) {
        $s07bPlanter.SetPixel($px, $py, [System.Drawing.Color]::FromArgb(0, 0, 0, 0))
    }
}
Save-Cell $s07bPlanter 710 0 1225 454 240 184 "07_plaza\plaza_planter_flowers.png" $true "bottom" $true $false 0 $true
$s07bPlanter.Dispose()
Save-Cell $s07b 1235 0 1765 454 240 184 "07_plaza\plaza_planter_dirt.png" $true "bottom" $true $false 0 $true
Save-Cell $s07b 710 456 1225 675 104 50 "07_plaza\plaza_wall_curve_1.png" $true "bottom" $true $false 0 $true
Save-Cell $s07b 1235 456 1765 675 104 50 "07_plaza\plaza_wall_curve_2.png" $true "bottom" $true $false 0 $true

$s07c = Get-Sheet "Category 07 Plaza & Public Space Assets\c24969ac-386f-498b-b2f0-156f4d1bae94.png"
Save-GridPick $s07c @(
    @{ r=0; c=0; w=60; h=44; out="07_plaza\bench_front.png" },
    @{ r=0; c=1; w=60; h=44; out="07_plaza\bench_back.png" },
    @{ r=0; c=2; w=34; h=56; out="07_plaza\bench_right.png" },
    @{ r=0; c=3; w=34; h=56; out="07_plaza\bench_left.png" },
    @{ r=2; c=0; w=58; h=26; out="07_plaza\bench_simple.png" },
    @{ r=2; c=3; w=26; h=28; out="07_plaza\stool_round.png" }
)

Write-Host "[08/15] Slicing Category 08 — Trees, Palms, Flowering Bushes & Boulders..."
$s08a = Get-Sheet "Category 08 Trees Vegetation & Landscaping\3dc69039-d3d9-4505-9b1e-43e409d092d3.png"
Save-GridPick $s08a @(
    @{ r=0; c=0; w=116; h=148; out="08_vegetation\palm_tall.png" },
    @{ r=0; c=1; w=112; h=136; out="08_vegetation\palm_curve_l.png" },
    @{ r=0; c=2; w=112; h=136; out="08_vegetation\palm_curve_r.png" },
    @{ r=0; c=3; w=120; h=148; out="08_vegetation\palm_coconuts.png" },
    @{ r=0; c=4; w=86; h=104; out="08_vegetation\palm_short.png" },
    @{ r=1; c=0; w=104; h=102; out="08_vegetation\banana_large.png" },
    @{ r=1; c=1; w=76; h=80; out="08_vegetation\banana_young.png" },
    @{ r=1; c=2; w=112; h=98; out="08_vegetation\banana_clump.png" },
    @{ r=1; c=3; w=108; h=102; out="08_vegetation\banana_fruiting.png" }
)
$s08b = Get-Sheet "Category 08 Trees Vegetation & Landscaping\87940155-db03-48f7-9905-7599a2b7781d.png"
Save-GridPick $s08b @(
    @{ r=0; c=0; w=166; h=148; out="08_vegetation\tree_shade_xl.png" },
    @{ r=0; c=1; w=124; h=118; out="08_vegetation\tree_shade_med.png" },
    @{ r=0; c=2; w=94; h=96; out="08_vegetation\tree_shade_sm.png" },
    @{ r=0; c=3; w=112; h=148; out="08_vegetation\tree_tall.png" },
    @{ r=1; c=0; w=124; h=136; out="08_vegetation\tree_lush.png" },
    @{ r=1; c=1; w=122; h=130; out="08_vegetation\tree_curved.png" },
    @{ r=1; c=2; w=148; h=124; out="08_vegetation\tree_grove.png" },
    @{ r=1; c=3; w=84; h=96; out="08_vegetation\tree_sapling.png" }
)
$s08c = Get-Sheet "Category 08 Trees Vegetation & Landscaping\8fc6cf0b-e893-4faf-8654-4e42325a5cba.png"
Save-GridPick $s08c @(
    @{ r=0; c=0; w=98; h=84; out="08_vegetation\bougainvillea_bush.png" },
    @{ r=0; c=1; w=100; h=88; out="08_vegetation\flower_arch.png" },
    @{ r=0; c=2; w=86; h=78; out="08_vegetation\hibiscus_bush.png" },
    @{ r=1; c=0; w=58; h=50; out="08_vegetation\hibiscus_low.png" },
    @{ r=1; c=1; w=96; h=52; out="08_vegetation\flower_hedge.png" },
    @{ r=1; c=2; w=86; h=56; out="08_vegetation\tropical_flower_bed.png" },
    @{ r=1; c=3; w=62; h=52; out="08_vegetation\yellow_flower_bush.png" }
)
$s08d = Get-Sheet "Category 08 Trees Vegetation & Landscaping\d3080959-5b61-49b4-8604-fd0ec67b4d55.png"
Save-GridPick $s08d @(
    @{ r=0; c=0; w=66; h=56; out="08_vegetation\boulder_large.png" },
    @{ r=0; c=1; w=62; h=52; out="08_vegetation\boulder_mossy.png" },
    @{ r=0; c=2; w=58; h=48; out="08_vegetation\boulder_cluster.png" },
    @{ r=0; c=3; w=84; h=70; out="08_vegetation\rock_outcrop.png" },
    @{ r=1; c=0; w=62; h=54; out="08_vegetation\rock_fern.png" },
    @{ r=1; c=1; w=68; h=54; out="08_vegetation\stump_roots.png" },
    @{ r=1; c=2; w=60; h=54; out="08_vegetation\stump_mushroom.png" },
    @{ r=1; c=3; w=64; h=44; out="08_vegetation\fallen_log.png" }
)
$s08e = Get-Sheet "Category 08 Trees Vegetation & Landscaping\e0864a87-7b61-43c0-92a9-373d8857ac30.png"
Save-GridPick $s08e @(
    @{ r=0; c=0; w=68; h=60; out="08_vegetation\bush_round_lg.png" },
    @{ r=0; c=1; w=58; h=54; out="08_vegetation\bush_white_flowers.png" },
    @{ r=0; c=2; w=44; h=40; out="08_vegetation\bush_small.png" },
    @{ r=0; c=3; w=86; h=42; out="08_vegetation\hedge_pink_flowers.png" },
    @{ r=1; c=2; w=52; h=42; out="08_vegetation\fern_cluster.png" },
    @{ r=1; c=3; w=56; h=48; out="08_vegetation\tall_grass.png" }
)

Write-Host "[09/15] Slicing Category 09 — Fences, Gates & Boundaries..."
$s09a = Get-Sheet "Category 09 Fences Gates & Boundaries\26f38c08-e941-4666-a5ba-3c1d32ab665d.png"
Save-GridPick $s09a @(
    @{ r=0; c=0; w=40; h=32; out="09_fences_gates\fence_bamboo_1.png" },
    @{ r=0; c=1; w=62; h=32; out="09_fences_gates\fence_bamboo_2.png" },
    @{ r=0; c=2; w=84; h=32; out="09_fences_gates\fence_bamboo_3.png" },
    @{ r=0; c=3; w=108; h=32; out="09_fences_gates\fence_bamboo_4.png" },
    @{ r=0; c=4; w=18; h=34; out="09_fences_gates\fence_post.png" },
    @{ r=1; c=0; w=42; h=46; out="09_fences_gates\fence_corner_tl.png" },
    @{ r=1; c=1; w=42; h=46; out="09_fences_gates\fence_corner_tr.png" },
    @{ r=1; c=2; w=42; h=46; out="09_fences_gates\fence_corner_bl.png" },
    @{ r=1; c=3; w=42; h=46; out="09_fences_gates\fence_corner_br.png" },
    @{ r=1; c=6; w=20; h=48; out="09_fences_gates\fence_vert.png" }
)
$s09b = Get-Sheet "Category 09 Fences Gates & Boundaries\050ba460-d925-487e-b667-2a5d136a404a.png"
Save-GridPick $s09b @(
    @{ r=0; c=1; w=50; h=34; out="09_fences_gates\fence_flower_pink.png" },
    @{ r=0; c=2; w=50; h=34; out="09_fences_gates\fence_flower_white.png" },
    @{ r=0; c=3; w=68; h=34; out="09_fences_gates\fence_flower_mixed.png" }
)

Write-Host "[10/15] Slicing Category 10 — Household & Environmental Props..."
$s10a = Get-Sheet "Category 10 Household & Environmental Props\e7d806bb-4a26-404c-9bb1-2120e5b2047c.png"
Save-GridPick $s10a @(
    @{ r=0; c=0; w=88; h=58; out="10_household_props\clothesline_full.png" },
    @{ r=0; c=2; w=84; h=56; out="10_household_props\clothesline_empty.png" },
    @{ r=3; c=1; w=38; h=34; out="10_household_props\laundry_basket_full.png" },
    @{ r=3; c=5; w=42; h=30; out="10_household_props\wash_basin_water.png" }
)
$s10b = Get-Sheet "Category 10 Household & Environmental Props\09463185-9c49-45e5-b408-480bda916906.png"
Save-GridPick $s10b @(
    @{ r=0; c=0; w=32; h=30; out="10_household_props\watering_can_metal.png" },
    @{ r=0; c=2; w=76; h=52; out="10_household_props\trellis_gourd.png" },
    @{ r=2; c=0; w=52; h=56; out="10_household_props\bamboo_shelf.png" },
    @{ r=2; c=2; w=60; h=48; out="10_household_props\drying_mat_rack.png" },
    @{ r=2; c=4; w=60; h=48; out="10_household_props\drying_fish_rack.png" }
)
Save-GridPick $s10b @(
    @{ r=0; c=3; w=32; h=54; out="10_household_props\bamboo_ladder.png" },
    @{ r=0; c=7; w=28; h=32; out="10_household_props\bucket_wood.png" }
) 0 504 ($s10b.Width - 1) 758 2 4 140

Write-Host "[11/15] Slicing Category 11 — Rice Paddies, Village Gardens & Irrigation (skipping misplaced MAP 01A copy)..."
$s11a = Get-Sheet "Category 11 Rice Paddies Gardens & Irrigation\13eb50f5-b1de-4c55-a94e-f9affcacd439.png"
Save-GridPick $s11a @(
    @{ r=2; c=0; w=240; h=132; out="11_paddies_gardens\paddy_wide_green.png"; sharpen=$true },
    @{ r=3; c=0; w=240; h=132; out="11_paddies_gardens\paddy_wide_gold.png"; sharpen=$true },
    @{ r=4; c=0; w=276; h=214; out="11_paddies_gardens\paddy_dual_large.png"; sharpen=$true }
) 1030 0 ($s11a.Width - 1) ($s11a.Height - 1)
Save-GridPick $s11a @(
    @{ r=2; c=0; w=76; h=76; out="11_paddies_gardens\paddy_sq_water.png"; sharpen=$true },
    @{ r=2; c=2; w=76; h=76; out="11_paddies_gardens\paddy_sq_seedling.png"; sharpen=$true },
    @{ r=2; c=4; w=76; h=76; out="11_paddies_gardens\paddy_sq_green.png"; sharpen=$true },
    @{ r=2; c=5; w=76; h=76; out="11_paddies_gardens\paddy_sq_gold.png"; sharpen=$true }
) 0 0 1029 ($s11a.Height - 1)

$s11b = Get-Sheet "Category 11 Rice Paddies Gardens & Irrigation\3fefef08-498b-4ec9-8986-bf4cd9632b44.png"
Save-GridPick $s11b @(
    @{ r=2; c=3; w=128; h=84; out="11_paddies_gardens\garden_pechay_fenced.png"; sharpen=$true },
    @{ r=2; c=7; w=136; h=84; out="11_paddies_gardens\garden_tomato_fenced.png"; sharpen=$true },
    @{ r=3; c=3; w=124; h=80; out="11_paddies_gardens\garden_eggplant_fenced.png"; sharpen=$true },
    @{ r=3; c=6; w=132; h=86; out="11_paddies_gardens\garden_trellis_lg.png"; sharpen=$true },
    @{ r=4; c=2; w=136; h=82; out="11_paddies_gardens\garden_mixed_fenced_sm.png"; sharpen=$true },
    @{ r=4; c=3; w=156; h=80; out="11_paddies_gardens\garden_mixed_fenced_lg.png"; sharpen=$true },
    @{ r=5; c=1; w=144; h=84; out="11_paddies_gardens\garden_flower_mixed.png"; sharpen=$true },
    @{ r=5; c=3; w=170; h=84; out="11_paddies_gardens\garden_flower_trellis_xl.png"; sharpen=$true }
)
$s11c = Get-Sheet "Category 11 Rice Paddies Gardens & Irrigation\d8cd68c1-75cf-490c-a600-90b884c2458c.png"
Save-GridPick $s11c @(
    @{ r=0; c=0; w=64; h=36; out="11_paddies_gardens\canal_h_sm.png" },
    @{ r=0; c=1; w=100; h=36; out="11_paddies_gardens\canal_h_med.png" },
    @{ r=0; c=2; w=160; h=36; out="11_paddies_gardens\canal_h_lg.png" }
) 0 0 1020 275
Save-GridPick $s11c @(
    @{ r=0; c=0; w=36; h=72; out="11_paddies_gardens\canal_v_sm.png" },
    @{ r=0; c=1; w=36; h=110; out="11_paddies_gardens\canal_v_med.png" }
) 1021 0 ($s11c.Width - 1) 275
Save-GridPick $s11c @(
    @{ r=0; c=1; w=76; h=68; out="11_paddies_gardens\canal_t_south.png" }
) 0 495 ($s11c.Width - 1) 690

Write-Host "[12/15] Slicing Category 12 — Signage & Map Transitions (2x Crisp Legible Resolution)..."
$s12a = Get-Sheet "Category 12 Signage & Map Transitions\a474f860-27cd-47a7-83c6-1612245337a2.png"
Save-GridPick $s12a @(
    @{ r=0; c=0; w=192; h=144; out="12_signage\sign_welcome_village.png"; sharpen=$true },
    @{ r=0; c=1; w=180; h=144; out="12_signage\sign_plaza.png"; sharpen=$true },
    @{ r=0; c=2; w=176; h=144; out="12_signage\sign_mercado.png"; sharpen=$true },
    @{ r=1; c=0; w=176; h=118; out="12_signage\sign_nestor.png"; sharpen=$true },
    @{ r=1; c=1; w=176; h=118; out="12_signage\sign_nelson.png"; sharpen=$true },
    @{ r=1; c=2; w=180; h=118; out="12_signage\sign_pandayan.png"; sharpen=$true },
    @{ r=2; c=0; w=168; h=110; out="12_signage\sign_aling_rosa.png"; sharpen=$true },
    @{ r=2; c=1; w=168; h=110; out="12_signage\sign_lola_selya.png"; sharpen=$true },
    @{ r=2; c=2; w=168; h=110; out="12_signage\sign_reyes.png"; sharpen=$true },
    @{ r=2; c=3; w=168; h=110; out="12_signage\sign_santos.png"; sharpen=$true },
    @{ r=2; c=4; w=168; h=110; out="12_signage\sign_tomas_belen.png"; sharpen=$true }
)
Save-GridPick $s12a @(
    @{ r=0; c=0; w=156; h=100; out="12_signage\garden_sign_community.png"; sharpen=$true },
    @{ r=0; c=1; w=156; h=100; out="12_signage\garden_sign_vegetable.png"; sharpen=$true },
    @{ r=0; c=2; w=156; h=100; out="12_signage\garden_sign_herb.png"; sharpen=$true },
    @{ r=0; c=3; w=156; h=100; out="12_signage\garden_sign_nursery.png"; sharpen=$true },
    @{ r=0; c=4; w=156; h=100; out="12_signage\garden_sign_produce.png"; sharpen=$true }
) 0 746 ($s12a.Width - 1) 876
Save-GridPick $s12a @(
    @{ r=0; c=0; w=136; h=106; out="12_signage\arrow_west_farm.png"; sharpen=$true },
    @{ r=0; c=1; w=136; h=106; out="12_signage\arrow_east_newdawn.png"; sharpen=$true },
    @{ r=0; c=2; w=136; h=106; out="12_signage\arrow_se_riverside.png"; sharpen=$true },
    @{ r=0; c=3; w=152; h=126; out="12_signage\noticeboard_hall_booth.png"; sharpen=$true }
) 0 885 ($s12a.Width - 1) ($s12a.Height - 1)
$s12b = Get-Sheet "Category 12 Signage & Map Transitions\fd8b6e89-5061-4ea1-b86e-5d61bbc2a06a.png"
Save-GridPick $s12b @(
    @{ r=0; c=0; w=208; h=186; out="12_signage\gate_west_farm.png"; sharpen=$true },
    @{ r=0; c=1; w=208; h=186; out="12_signage\gate_east_newdawn.png"; sharpen=$true },
    @{ r=0; c=2; w=228; h=194; out="12_signage\arch_se_riverside.png"; sharpen=$true },
    @{ r=3; c=3; w=112; h=120; out="12_signage\post_farm.png"; sharpen=$true },
    @{ r=3; c=4; w=112; h=120; out="12_signage\post_newdawn.png"; sharpen=$true },
    @{ r=3; c=5; w=112; h=120; out="12_signage\post_riverside.png"; sharpen=$true }
)

Write-Host "[13/15] Slicing Category 13 — Story & Interactive Assets (2x Crisp)..."
$s13a = Get-Sheet "Category 13 Story & Interactive Assets\60c068f0-b309-4737-a168-166656abf7d9.png"
Save-GridPick $s13a @(
    @{ r=0; c=2; w=96; h=120; out="13_story_interactive\land_deed_map.png"; align="center"; sharpen=$true },
    @{ r=0; c=3; w=88; h=112; out="13_story_interactive\notebook_spiral.png"; align="center"; sharpen=$true },
    @{ r=1; c=0; w=96; h=120; out="13_story_interactive\poster_rally_sun.png"; align="center"; sharpen=$true }
)
$s13b = Get-Sheet "Category 13 Story & Interactive Assets\f5b07681-bde3-435b-b898-28a82e80b4ea.png"
Save-GridPick $s13b @(
    @{ r=1; c=1; w=108; h=88; out="13_story_interactive\village_map_color.png"; align="center"; sharpen=$true },
    @{ r=1; c=6; w=104; h=88; out="13_story_interactive\framed_village_photo.png"; align="center"; sharpen=$true },
    @{ r=2; c=0; w=112; h=142; out="13_story_interactive\poster_rallya_full.png"; align="center"; sharpen=$true },
    @{ r=2; c=1; w=112; h=142; out="13_story_interactive\poster_rallya_torn.png"; align="center"; sharpen=$true },
    @{ r=2; c=2; w=112; h=142; out="13_story_interactive\notice_paunawa.png"; align="center"; sharpen=$true },
    @{ r=2; c=4; w=112; h=142; out="13_story_interactive\notice_anunsyo.png"; align="center"; sharpen=$true }
)

Write-Host "[14/15] Slicing Category 14 — Barangay Hall Full Interior & Modular Assets..."
$s14full = Get-Sheet "Category 14 Required Building Interiors\1cdfdd31-d0b9-4eb2-a842-ca66b8aa4c06.png"
Save-Cell $s14full 0 0 ($s14full.Width - 1) ($s14full.Height - 1) 576 384 "14_barangay_interior\barangay_hall_interior_full.png" $true "center" $false $false 0

$s14decor = Get-Sheet "Category 14 Required Building Interiors\5ac96336-6a89-4cbf-afad-716861aeeff0.png"
Save-GridPick $s14decor @(
    @{ r=0; c=0; w=48; h=52; out="14_barangay_interior\modular\flag_wall.png"; align="center" },
    @{ r=0; c=1; w=44; h=44; out="14_barangay_interior\modular\seal_wall.png"; align="center" },
    @{ r=0; c=2; w=36; h=36; out="14_barangay_interior\modular\clock_wall.png"; align="center" }
)
Save-GridPick $s14decor @(
    @{ r=0; c=0; w=56; h=44; out="14_barangay_interior\modular\corkboard_wall.png"; align="center" }
) 0 320 ($s14decor.Width - 1) 545
$s14desk = Get-Sheet "Category 14 Required Building Interiors\7dcbe5ba-7e89-41a7-bdde-18c29125d409.png"
Save-GridPick $s14desk @(
    @{ r=0; c=0; w=84; h=64; out="14_barangay_interior\modular\captain_desk.png" },
    @{ r=1; c=2; w=86; h=48; out="14_barangay_interior\modular\reception_counter.png" },
    @{ r=3; c=0; w=96; h=62; out="14_barangay_interior\modular\meeting_table.png" },
    @{ r=4; c=0; w=68; h=38; out="14_barangay_interior\modular\waiting_bench.png" }
)
$s14arch = Get-Sheet "Category 14 Required Building Interiors\e7564e3b-e950-46e2-bb60-ce344b6e0d69.png"
Save-GridPick $s14arch @(
    @{ r=0; c=0; w=54; h=72; out="14_barangay_interior\modular\archive_cabinet_closed.png" },
    @{ r=0; c=1; w=62; h=72; out="14_barangay_interior\modular\archive_cabinet_open.png" },
    @{ r=0; c=2; w=40; h=68; out="14_barangay_interior\modular\file_cabinet.png" },
    @{ r=2; c=4; w=48; h=36; out="14_barangay_interior\modular\records_chest.png" }
)

Write-Host "[15/15] Saving Category 15 — Reference Mockups..."
$s15a = Get-Sheet "Category 15 Complete Tilemap & Godot Integration\3424d198-5a40-484c-8e28-2ff9a3243e84.png"
Save-Cell $s15a 0 0 ($s15a.Width - 1) ($s15a.Height - 1) 701 561 "15_reference\village_ref_1.png" $false "center" $false $true 0
$s15b = Get-Sheet "Category 15 Complete Tilemap & Godot Integration\ca9a599a-f28f-45ce-84af-9e211cc8a5df.png"
Save-Cell $s15b 0 0 ($s15b.Width - 1) ($s15b.Height - 1) 701 561 "15_reference\village_ref_2.png" $false "center" $false $true 0

foreach ($bmp in $script:bitmapCache.Values) { $bmp.Dispose() }

# Build UTF-8 without BOM ASSET_MANIFEST.json summarizing all 15 folders
$folderCounts = [ordered]@{}
foreach ($d in $subDirs) {
    $full = Join-Path $outRoot $d
    $pngs = @(Get-ChildItem -Path $full -File -Filter "*.png" -ErrorAction SilentlyContinue)
    $folderCounts[$d] = $pngs.Count
}
$manifest = [ordered]@{
    project = "PAMANA_Godot4_v2"
    map = "MAP 02 — Barangay Village & Barangay Hall Interior"
    source_directory = $srcRoot
    total_sliced_pngs = $script:savedCount
    skipped_files = @("Category 11 Rice Paddies Gardens & Irrigation\MAP 01A — Full Base Land & Terrain Foundation.png")
    terrain_foundation_slot = "res://art/map02/01_terrain/map02_terrain_foundation.png"
    categories = $folderCounts
}
$jsonText = $manifest | ConvertTo-Json -Depth 4
[System.IO.File]::WriteAllText((Join-Path $outRoot "ASSET_MANIFEST.json"), $jsonText, (New-Object System.Text.UTF8Encoding($false)))

Write-Host "[DONE] Sliced and compiled $($script:savedCount) MAP 02 PNG assets + ASSET_MANIFEST.json into $outRoot"
