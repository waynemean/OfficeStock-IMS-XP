$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$outDir = Join-Path $root 'dist\InventoryManager'
$csc32 = 'C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe'
$csc64 = 'C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$csc = if (Test-Path $csc32) { $csc32 } else { $csc64 }
$fw = Split-Path -Parent $csc

$names = @('System.dll', 'System.Drawing.dll')
$refs = @()
foreach ($n in $names) { $refs += (Join-Path $fw $n) }

$srcs = Get-ChildItem (Join-Path $root 'src\InventoryManager\Common') -Filter '*.cs' |
    Where-Object { $_.Name -eq 'UiFont.cs' -or $_.Name -eq 'DateTimeHelper.cs' }

$rsp = Join-Path $root 'deps\xpcompat.rsp'
$lines = New-Object System.Collections.Generic.List[string]
$lines.Add('/target:exe')
$lines.Add('/nologo')
$lines.Add('/out:' + (Join-Path $outDir 'XpCompatibilityTest.exe'))
foreach ($r in $refs) { $lines.Add('/r:' + $r) }
foreach ($s in $srcs) { $lines.Add($s.FullName) }
$lines.Add((Join-Path $root 'tests\XpCompatibilityTest.cs'))
[IO.File]::WriteAllLines($rsp, $lines, (New-Object Text.UTF8Encoding($true)))

& $csc ('@' + $rsp)
if ($LASTEXITCODE -ne 0) { throw 'XpCompatibilityTest compilation failed.' }

Push-Location $outDir
& '.\XpCompatibilityTest.exe'
$code = $LASTEXITCODE
Pop-Location

Remove-Item -LiteralPath (Join-Path $outDir 'XpCompatibilityTest.exe') -Force
if ($code -ne 0) { throw 'XpCompatibilityTest failed.' }
