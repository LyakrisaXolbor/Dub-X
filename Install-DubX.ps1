[CmdletBinding()]
param(
    [string]$InstallPath = "",
    [switch]$NoLaunch,
    [switch]$SkipModelPreparation
)
$ErrorActionPreference = 'Stop'
$repository = 'LyakrisaXolbor/Dub-X'
$base = "https://github.com/$repository/releases"
if (-not [Environment]::Is64BitOperatingSystem -or $env:PROCESSOR_ARCHITECTURE -eq 'ARM64') {
    throw 'DubX currently requires Windows x64.'
}
if (-not $InstallPath) { $InstallPath = Join-Path $env:LOCALAPPDATA 'Programs\DubX' }
$InstallPath = [IO.Path]::GetFullPath($InstallPath)
if ($InstallPath.TrimEnd('\') -eq [IO.Path]::GetPathRoot($InstallPath).TrimEnd('\')) {
    throw 'Choose a dedicated installation directory, not a drive root.'
}
$marker = Join-Path $InstallPath '.runtime\install-incomplete'
if (Test-Path -LiteralPath $InstallPath) {
    if (-not (Test-Path -LiteralPath $marker)) {
        throw 'Installation directory already exists. Use the existing DubX Launcher to update; no files were changed.'
    }
    if (-not (Test-Path -LiteralPath (Join-Path $InstallPath 'scripts\bootstrap-youdub.ps1'))) {
        throw 'Incomplete installation has no bootstrap script. Choose a new empty directory.'
    }
    Write-Host 'Resuming dependency preparation in the previous installation directory.'
} else {
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('dubx-install-' + [guid]::NewGuid().ToString('N'))
    $staging = $InstallPath + '.installing-' + [guid]::NewGuid().ToString('N')
    New-Item -ItemType Directory -Path $tmp -Force | Out-Null
    try {
        $manifestFile = Join-Path $tmp 'manifest.json'
        Invoke-WebRequest -UseBasicParsing -Uri "$base/latest/download/manifest.json" -OutFile $manifestFile
        $m = Get-Content -LiteralPath $manifestFile -Raw -Encoding UTF8 | ConvertFrom-Json
        if ([string]$m.version -notmatch '^\d+\.\d+\.\d+$' -or [string]$m.sha256 -notmatch '^[a-fA-F0-9]{64}$') {
            throw 'Invalid official release manifest.'
        }
        $file = "youdub-$($m.version).zip"
        $expectedUrl = "$base/download/v$($m.version)/$file"
        if ($m.package_url -cne $expectedUrl -or $m.package_asset_name -cne $file) {
            throw 'Release package URL or filename does not match the official repository.'
        }
        $archive = Join-Path $tmp $file
        Write-Host "Downloading DubX $($m.version)..."
        Invoke-WebRequest -UseBasicParsing -Uri $expectedUrl -OutFile $archive -TimeoutSec 1800
        if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ine $m.sha256) {
            throw 'Package checksum mismatch. Nothing installed.'
        }
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $zip = [IO.Compression.ZipFile]::OpenRead($archive)
        try {
            $root = [IO.Path]::GetFullPath($staging).TrimEnd('\') + '\'
            foreach ($entry in $zip.Entries) {
                if (-not ([IO.Path]::GetFullPath((Join-Path $staging $entry.FullName))).StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) {
                    throw 'Unsafe ZIP entry.'
                }
            }
        } finally { $zip.Dispose() }
        [IO.Compression.ZipFile]::ExtractToDirectory($archive,$staging)
        foreach ($required in @('launcher\DubX.Launcher.exe','scripts\bootstrap-youdub.ps1','apps\web\.next\standalone\server.js','backend\app\main.pyc')) {
            if (!(Test-Path -LiteralPath (Join-Path $staging $required))) { throw "Release is incomplete: $required" }
        }
        $versionFile = Join-Path $staging 'launcher\version.json'
        if ((Get-Content -LiteralPath $versionFile -Raw | ConvertFrom-Json).version -ne $m.version) { throw 'Version mismatch.' }
        New-Item -ItemType Directory -Path (Join-Path $staging '.runtime') -Force | Out-Null
        New-Item -ItemType File -Path (Join-Path $staging '.runtime\install-incomplete') | Out-Null
        [IO.Directory]::Move($staging, $InstallPath)
    } finally {
        if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force }
        if (Test-Path -LiteralPath $staging) { Remove-Item -LiteralPath $staging -Recurse -Force }
    }
}
$bootstrap = Join-Path $InstallPath 'scripts\bootstrap-youdub.ps1'
& $bootstrap -InstallPath $InstallPath -Repository $repository -NonInteractive -NoLaunch -SkipModelPreparation:$SkipModelPreparation
if ($LASTEXITCODE -ne 0) { throw "Environment preparation failed ($LASTEXITCODE)." }
Remove-Item -LiteralPath $marker -Force
Write-Host "DubX installed: $InstallPath"
if (-not $NoLaunch) {
    if (Get-NetTCPConnection -LocalPort 3000,8000 -State Listen -ErrorAction SilentlyContinue) {
        Write-Warning 'Local application ports are already in use; close the other application before launching DubX.'
        return
    }
    Start-Process -FilePath (Join-Path $InstallPath 'launcher\DubX.Launcher.exe') -WorkingDirectory $InstallPath
    $healthy = $false
    for ($i=0; $i -lt 90; $i++) {
        try {
            $health = Invoke-RestMethod -Uri 'http://127.0.0.1:3000/api/health' -TimeoutSec 3
            $session = Invoke-RestMethod -Uri 'http://127.0.0.1:3000/api/auth/session' -TimeoutSec 3
            if ($health.status -eq 'ok' -and $session.local_mode) { $healthy = $true; break }
        } catch {}
        Start-Sleep -Seconds 1
    }
    if (-not $healthy) { throw 'Installation completed but the local application did not pass its startup check. Inspect Launcher diagnostics.' }
    Write-Host 'DubX local UI and backend verified. Configure your own Fish Audio and WorkBuddy/DeepSeek accounts in Settings.'
}
