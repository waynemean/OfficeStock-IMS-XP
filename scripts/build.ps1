$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$src = Join-Path $root 'src\InventoryManager'
$pkgDir = Join-Path $root 'deps\packages'
$outDir = Join-Path $root 'dist\InventoryManager'
$csc32 = 'C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe'
$csc64 = 'C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$csc = if (Test-Path $csc32) { $csc32 } else { $csc64 }
$exeName = ([char]0x529E).ToString() + ([char]0x516C).ToString() + ([char]0x7528).ToString() + ([char]0x54C1).ToString() + ([char]0x5E93).ToString() + ([char]0x5B58).ToString() + ([char]0x7BA1).ToString() + ([char]0x7406).ToString() + ([char]0x7CFB).ToString() + ([char]0x7EDF).ToString()
$zipName = ([char]0x529E).ToString() + ([char]0x516C).ToString() + ([char]0x7528).ToString() + ([char]0x54C1).ToString() + ([char]0x5E93).ToString() + ([char]0x5B58).ToString() + ([char]0x7BA1).ToString() + ([char]0x7406).ToString() + ([char]0x7CFB).ToString() + ([char]0x7EDF).ToString() + '-OfficeStock-IMS-WindowsXP.zip'

if (-not (Test-Path $csc)) { throw 'C# compiler not found: ' + $csc }
& (Join-Path $PSScriptRoot 'download-deps.ps1') | Out-Null
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$dlls = @(
    @{ Src = (Join-Path $pkgDir 'sqlite0981\lib\net40\System.Data.SQLite.dll'); Dst = 'System.Data.SQLite.dll' },
    @{ Src = (Join-Path $pkgDir 'sqlite0981\build\net40\x86\SQLite.Interop.dll'); Dst = 'x86\SQLite.Interop.dll' },
    @{ Src = (Join-Path $pkgDir 'sqlite0981\build\net40\x64\SQLite.Interop.dll'); Dst = 'x64\SQLite.Interop.dll' },
    @{ Src = (Join-Path $pkgDir 'npoi241\lib\net40\NPOI.dll'); Dst = 'NPOI.dll' },
    @{ Src = (Join-Path $pkgDir 'npoi241\lib\net40\NPOI.OOXML.dll'); Dst = 'NPOI.OOXML.dll' },
    @{ Src = (Join-Path $pkgDir 'npoi241\lib\net40\NPOI.OpenXml4Net.dll'); Dst = 'NPOI.OpenXml4Net.dll' },
    @{ Src = (Join-Path $pkgDir 'npoi241\lib\net40\NPOI.OpenXmlFormats.dll'); Dst = 'NPOI.OpenXmlFormats.dll' },
    @{ Src = (Join-Path $pkgDir 'sharpziplib086\lib\20\ICSharpCode.SharpZipLib.dll'); Dst = 'ICSharpCode.SharpZipLib.dll' },
    @{ Src = (Join-Path $pkgDir 'bouncycastle189\lib\net40\BouncyCastle.Crypto.dll'); Dst = 'BouncyCastle.Crypto.dll' }
)
foreach ($d in $dlls) {
    if (-not (Test-Path $d.Src)) { throw ('Missing dependency: ' + $d.Src) }
    $target = Join-Path $outDir $d.Dst
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
    Copy-Item $d.Src $target -Force
}

$frameworkDir = Split-Path -Parent $csc
$refs = @(
    (Join-Path $frameworkDir 'System.dll'), (Join-Path $frameworkDir 'System.Core.dll'),
    (Join-Path $frameworkDir 'System.Data.dll'), (Join-Path $frameworkDir 'System.Drawing.dll'),
    (Join-Path $frameworkDir 'System.Windows.Forms.dll'), (Join-Path $frameworkDir 'System.Xml.dll'),
    (Join-Path $frameworkDir 'System.Configuration.dll'), (Join-Path $frameworkDir 'System.Runtime.Serialization.dll')
)
foreach ($d in $dlls) {
    if ($d.Dst -eq 'System.Data.SQLite.dll' -or $d.Dst -like 'NPOI*' -or $d.Dst -like 'ICSharpCode*' -or $d.Dst -like 'BouncyCastle*') {
        $refs += (Join-Path $outDir $d.Dst)
    }
}

$rsp = Join-Path $root 'deps\build.rsp'
$lines = New-Object System.Collections.Generic.List[string]
$lines.Add('/target:winexe'); $lines.Add('/optimize+'); $lines.Add('/nologo')
$iconPath = Join-Path $src 'app.ico'
if (Test-Path $iconPath) {
    $lines.Add('/win32icon:' + $iconPath)
    $lines.Add('/resource:' + $iconPath + ',InventoryManager.app.ico')
}
$lines.Add('/out:' + (Join-Path $outDir 'InventoryManager.exe'))
foreach ($r in $refs) { $lines.Add('/r:' + $r) }
Get-ChildItem -Path $src -Recurse -Filter '*.cs' | ForEach-Object { $lines.Add($_.FullName) }
[IO.File]::WriteAllLines($rsp, $lines, (New-Object Text.UTF8Encoding($true)))
& $csc ('@' + $rsp)
if ($LASTEXITCODE -ne 0) { throw 'Compilation failed.' }

$tempExe = Join-Path $outDir 'InventoryManager.exe'
$finalExe = Join-Path $outDir ($exeName + '.exe')
Get-ChildItem -Path $outDir -Filter '*.exe' | Where-Object { $_.Name -ne 'InventoryManager.exe' } | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force }
Move-Item $tempExe $finalExe -Force
Get-ChildItem -Path $outDir -Filter '*.exe.config' | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Force }
Copy-Item (Join-Path $src 'App.config') (Join-Path $outDir ($exeName + '.exe.config')) -Force

# 发布包不得包含用户数据、配置、日志和导出文件，避免覆盖安装后丢失数据
foreach ($name in @('officestock.db', 'config', 'logs', 'exports', 'backups')) {
    $path = Join-Path $outDir $name
    if ([IO.Directory]::Exists($path)) { [IO.Directory]::Delete($path, $true) }
    elseif ([IO.File]::Exists($path)) { [IO.File]::Delete($path) }
}

$zip = Join-Path $root ('dist\' + $zipName)
if (Test-Path $zip) { [IO.File]::Delete($zip) }
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$gbk = [Text.Encoding]::GetEncoding(936)
$stream = [IO.File]::Open($zip, [IO.FileMode]::CreateNew)
try {
    $archive = New-Object IO.Compression.ZipArchive($stream, [IO.Compression.ZipArchiveMode]::Create, $false, $gbk)
    try {
        Get-ChildItem -LiteralPath $outDir -Recurse -File | ForEach-Object {
            $relative = $_.FullName.Substring($outDir.Length + 1)
            [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $_.FullName, $relative, [IO.Compression.CompressionLevel]::Optimal) | Out-Null
        }
    } finally { $archive.Dispose() }
} finally { $stream.Dispose() }

Write-Host ('BUILD OK: ' + $finalExe)
Write-Host ('PACKAGE: ' + $zip)
