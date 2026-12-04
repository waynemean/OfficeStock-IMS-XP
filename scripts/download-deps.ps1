$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$pkgDir = Join-Path $root 'deps\packages'
New-Item -ItemType Directory -Force -Path $pkgDir | Out-Null

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.IO.Compression.FileSystem

$packages = @(
    @{ Name = 'sqlite0981'; Url = 'https://www.nuget.org/api/v2/package/System.Data.SQLite.Core/1.0.98.1' },
    @{ Name = 'npoi241'; Url = 'https://www.nuget.org/api/v2/package/NPOI/2.4.1' },
    @{ Name = 'sharpziplib086'; Url = 'https://www.nuget.org/api/v2/package/SharpZipLib/0.86.0' },
    @{ Name = 'bouncycastle189'; Url = 'https://www.nuget.org/api/v2/package/Portable.BouncyCastle/1.8.9' }
)

foreach ($p in $packages) {
    $nupkg = Join-Path $pkgDir ($p.Name + '.nupkg')
    $dest = Join-Path $pkgDir $p.Name
    if (-not (Test-Path $nupkg)) {
        Write-Host ('Downloading ' + $p.Name)
        Invoke-WebRequest -Uri $p.Url -OutFile $nupkg -UseBasicParsing -TimeoutSec 180
    }
    if (-not (Test-Path $dest)) {
        Write-Host ('Extracting ' + $p.Name)
        [System.IO.Compression.ZipFile]::ExtractToDirectory($nupkg, $dest)
    }
}
Write-Host 'Dependencies ready.'
