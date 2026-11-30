# Installs the latest gh-get release for Windows.
# Usage: irm https://raw.githubusercontent.com/paulocorcino/gh-get/main/scripts/install.ps1 | iex
$ErrorActionPreference = 'Stop'

$base = 'https://github.com/paulocorcino/gh-get/releases/latest/download'
$arch = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'amd64' }
$asset = "gh-get_windows_$arch.exe"

$tmp = Join-Path ([IO.Path]::GetTempPath()) ("gh-get-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    $exe = Join-Path $tmp $asset
    Invoke-WebRequest -UseBasicParsing "$base/$asset" -OutFile $exe
    $sums = (Invoke-WebRequest -UseBasicParsing "$base/checksums.txt").Content
    if ($sums -is [byte[]]) { $sums = [Text.Encoding]::UTF8.GetString($sums) }

    $want = ($sums -split "`n" | Where-Object { ($_ -split '\s+')[1] -eq $asset } | ForEach-Object { ($_ -split '\s+')[0] }) | Select-Object -First 1
    $got = (Get-FileHash -Algorithm SHA256 $exe).Hash.ToLower()
    if (-not $want -or $want -ne $got) { throw "gh-get: checksum mismatch for $asset" }

    & $exe --install
    if ($LASTEXITCODE -ne 0) { throw "gh-get: --install failed (exit $LASTEXITCODE)" }
}
finally {
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
