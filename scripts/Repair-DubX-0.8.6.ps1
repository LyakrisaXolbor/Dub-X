#requires -Version 5.1
<#
DubX 0.8.6 repair installer.
Installs the officially published, SHA256-verified release into the EXISTING
DubX directory. Preserves .env, private secrets, .venv, data, workfolder and
.runtime via the bundled transactional updater. No admin rights required.
Use -CheckOnly to inspect the installed version without changing anything.
#>
[CmdletBinding()]
param(
    [string]$InstallRoot = "",
    [switch]$CheckOnly,
    [switch]$NoRestart
)

$ErrorActionPreference = 'Stop'
$TargetVersion = '0.8.6'
$ReleaseBase = 'https://github.com/LyakrisaXolbor/Dub-X/releases/download/v0.8.6'
$WorkDir = Join-Path ([IO.Path]::GetTempPath()) 'DubX-086-verified-repair'
$LogPath = Join-Path $WorkDir 'repair.log'

function Report([string]$message) {
    $line = "[$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] $message"
    Write-Host $line
    Add-Content -LiteralPath $LogPath -Value $line -Encoding UTF8
}

function Valid-Installation([string]$candidate) {
    if (-not $candidate) { return $false }
    return (Test-Path -LiteralPath (Join-Path $candidate 'launcher\version.json')) -and
           (Test-Path -LiteralPath (Join-Path $candidate 'backend\app\main.pyc')) -and
           (Test-Path -LiteralPath (Join-Path $candidate 'apps\web\.next\standalone\server.js'))
}

function Find-InstallRoot {
    if ($InstallRoot) {
        $path = [IO.Path]::GetFullPath([Environment]::ExpandEnvironmentVariables($InstallRoot))
        if (-not (Valid-Installation $path)) { throw "DubX installation was not found at: $path" }
        return $path
    }
    $desktop = [Environment]::GetFolderPath('DesktopDirectory')
    $shortcut = Join-Path $desktop 'DubX Launcher.lnk'
    if (Test-Path -LiteralPath $shortcut) {
        $shell = New-Object -ComObject WScript.Shell
        try {
            $target = $shell.CreateShortcut($shortcut).TargetPath
            if ($target -and (Test-Path -LiteralPath $target)) {
                $folder = Split-Path -Parent (Split-Path -Parent $target)
                if (Valid-Installation $folder) { return [IO.Path]::GetFullPath($folder) }
            }
        } finally {
            [System.Runtime.InteropServices.Marshal]::FinalReleaseComObject($shell) | Out-Null
        }
    }
    $base = Join-Path $env:LOCALAPPDATA 'Programs'
    $candidates = @(@('DubX-063', 'DubX') | ForEach-Object { Join-Path $base $_ } |
        Where-Object { Valid-Installation $_ })
    if ($candidates.Count -eq 1) { return [IO.Path]::GetFullPath($candidates[0]) }
    if ($candidates.Count -gt 1) {
        throw ('Several installations found: ' + ($candidates -join ', ') +
            '. Run again with -InstallRoot pointing at the active DubX folder.')
    }
    throw 'DubX installation not found. Pass -InstallRoot with the existing install directory.'
}

function Sha256([string]$file) {
    return (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Verify-InstalledEntry([IO.Compression.ZipArchive]$zip, [string]$relative) {
    $entry = $zip.GetEntry($relative.Replace('\','/'))
    if ($null -eq $entry) { throw "Release archive missing: $relative" }
    $installed = Join-Path $root $relative
    if (-not (Test-Path -LiteralPath $installed)) {
        throw "Updated install is missing: $installed"
    }
    $stream = $entry.Open()
    try {
        $hash = [System.Security.Cryptography.SHA256]::Create()
        try {
            $expected = -join ($hash.ComputeHash($stream) | ForEach-Object { $_.ToString('x2') })
        } finally { $hash.Dispose() }
    } finally { $stream.Dispose() }
    if ((Sha256 $installed) -ne $expected) {
        throw "Installed file does not match verified release: $relative"
    }
}

function Stop-InstallProcesses([string]$path) {
    # Never shut down unrelated programs: check their executable/command line.
    $all = @(Get-CimInstance Win32_Process)
    $prefix = $path.TrimEnd('\') + '\'
    $owned = @($all | Where-Object {
        $_.Name -in @('DubX.Launcher.exe','WorkBuddy2API.exe','python.exe','node.exe','DubX.Updater.exe') -and
        (
            ($_.ExecutablePath -and $_.ExecutablePath.StartsWith($prefix,[StringComparison]::OrdinalIgnoreCase)) -or
            ($_.CommandLine -and $_.CommandLine.IndexOf($prefix,[StringComparison]::OrdinalIgnoreCase) -ge 0 -and
             ($_.CommandLine -match 'uvicorn|standalone|DubX|WorkBuddy'))
        )
    })
    foreach ($process in $owned) {
        Report "Stopping $($process.Name) PID $($process.ProcessId) from current DubX installation"
        try {
            $native = Get-Process -Id $process.ProcessId -ErrorAction Stop
            if ($process.Name -eq 'DubX.Launcher.exe') {
                $null = $native.CloseMainWindow()
                if (-not $native.WaitForExit(12000)) { Stop-Process -Id $process.ProcessId -Force }
            } else {
                Stop-Process -Id $process.ProcessId -Force
            }
        } catch { }
    }
    Start-Sleep -Seconds 2
    foreach ($port in @(3000,8000)) {
        $connection = @(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue)
        foreach ($socket in $connection) {
            $process = Get-CimInstance Win32_Process -Filter "ProcessId=$($socket.OwningProcess)" -ErrorAction SilentlyContinue
            if ($process) {
                Report "Port $port remains occupied by PID $($socket.OwningProcess)."
                throw "Port $port is still busy. Close old DubX processes before retrying."
            }
        }
    }
}

New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null
try {
    $root = Find-InstallRoot
    $localVersionFile = Join-Path $root 'launcher\version.json'
    $localVersion = (Get-Content -LiteralPath $localVersionFile -Raw | ConvertFrom-Json).version
    Report "Existing installation: $root"
    Report "Current launcher version: $localVersion"
    if ($CheckOnly) {
        $castFile = Join-Path $root 'backend\app\voice_cast.pyc'
        Report "Voice casting module present: $(Test-Path -LiteralPath $castFile)"
        Report "No changes made (CheckOnly mode)."
        return
    }

    $manifestPath = Join-Path $WorkDir 'manifest.json'
    Report "Downloading official release manifest..."
    Invoke-WebRequest -Uri "$ReleaseBase/manifest.json" -OutFile $manifestPath -UseBasicParsing -TimeoutSec 60
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    if ($manifest.version -ne $TargetVersion) { throw "Expected $TargetVersion, got $($manifest.version)" }
    if ($manifest.sha256 -notmatch '^[a-fA-F0-9]{64}$') { throw 'Invalid release SHA256.' }
    $packageUri = [Uri]$manifest.package_url
    if ($packageUri.Scheme -ne 'https' -or
        $packageUri.AbsoluteUri -ne "$ReleaseBase/youdub-$TargetVersion.zip") {
        throw 'Unexpected package URL in release manifest.'
    }
    $zipPath = Join-Path $WorkDir "youdub-$TargetVersion.zip"
    if (-not (Test-Path -LiteralPath $zipPath) -or
        (Sha256 $zipPath) -ne $manifest.sha256.ToLowerInvariant()) {
        Report "Downloading signed-off release package (~331 MB)..."
        $partial = $zipPath + '.partial'
        Remove-Item -LiteralPath $partial -Force -ErrorAction SilentlyContinue
        Invoke-WebRequest -Uri $packageUri.AbsoluteUri -OutFile $partial -UseBasicParsing -TimeoutSec 900
        if ((Sha256 $partial) -ne $manifest.sha256.ToLowerInvariant()) {
            throw 'Downloaded archive failed SHA256 verification; no installation changes were made.'
        }
        Move-Item -LiteralPath $partial -Destination $zipPath -Force
    }
    Report "Release package SHA256 verified."

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [IO.Compression.ZipFile]::OpenRead($zipPath)
    try {
        foreach ($relative in @('launcher/DubX.Updater.exe','backend/app/voice_cast.pyc',
                               'launcher/version.json','apps/web/.next/standalone/server.js')) {
            if ($null -eq $zip.GetEntry($relative)) { throw "Incomplete release: $relative" }
        }
        $updaterFile = Join-Path $WorkDir 'DubX.Updater-086-repair.exe'
        $entry = $zip.GetEntry('launcher/DubX.Updater.exe')
        if (Test-Path -LiteralPath $updaterFile) { Remove-Item -LiteralPath $updaterFile -Force }
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entry,$updaterFile)
    } finally { $zip.Dispose() }

    Report 'Stopping only DubX services from the identified install directory...'
    Stop-InstallProcesses $root

    $launch = Join-Path $root 'launcher\DubX.Launcher.exe'
    $arguments = '--pid 2147483647 --root "{0}" --archive "{1}" --sha256 {2} --apply' -f $root, $zipPath, $manifest.sha256
    if (-not $NoRestart) { $arguments += (' --launcher "{0}"' -f $launch) }
    Report 'Applying transactional updater; this may also validate Python dependencies...'
    $process = Start-Process -FilePath $updaterFile -ArgumentList $arguments -PassThru -NoNewWindow
    # Wait only for the updater itself: its child launcher stays open after success.
    $process.WaitForExit()
    if ($process.ExitCode -ne 0) {
        throw "Updater failed with exit code $($process.ExitCode). See $LogPath and $root\.runtime\launcher\updater.log"
    }

    $zip = [IO.Compression.ZipFile]::OpenRead($zipPath)
    try {
        foreach ($relative in @('launcher/version.json','backend/app/voice_cast.pyc',
                                'backend/app/parody_qa.pyc',
                                'apps/web/.next/standalone/server.js',
                                'apps/web/.next/standalone/.next/BUILD_ID')) {
            Verify-InstalledEntry $zip $relative
        }
    } finally { $zip.Dispose() }
    $afterVersion = (Get-Content -LiteralPath $localVersionFile -Raw | ConvertFrom-Json).version
    if ($afterVersion -ne $TargetVersion) { throw "Installed version $afterVersion does not match $TargetVersion" }
    Report "SUCCESS: DubX $TargetVersion installed. Verified launcher + dubbing backend + production web assets."
    Report "Private keys, settings, task database and user videos were not overwritten."
    Report 'Close any old browser tab. Reopen http://127.0.0.1:3000 and use Ctrl+F5.'
} catch {
    Report "ERROR: $($_.Exception.Message)"
    throw
}
