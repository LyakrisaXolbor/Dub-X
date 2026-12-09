# DubX installation instructions for AI assistants

Install only on the user's authorized Windows x64 computer when explicitly requested.

1. Open https://github.com/LyakrisaXolbor/Dub-X/releases/latest. Require a stable release at least v0.6.3 with the native `DubX-Bootstrapper.exe`, `SHA256SUMS.txt`, manifest and ZIP package. If v0.6.3 or newer is not published, report that rather than installing an older version.
2. Download the EXE from that release and verify its SHA-256 against the listed checksum. Run the normal EXE, keep the GitHub token empty, and use the install button. If the agent cannot interact with GUI controls, ask the user to click it. Do not use the retired Install-DubX.ps1 entry point. Do not change PowerShell execution policy, disable security tools or bypass application-control warnings.
3. The native installer downloads and verifies the official package and uses WinGet and Python executables to install the missing dependencies, verify the Python/FFmpeg audio runtime, prepare Whisper/Demucs/CAM++ models, and create the shortcut. Allow any ordinary system permission request to be decided by the user. Report a precise failure rather than inventing missing files or claiming success. No GitHub token is required.
4. If an earlier v0.6.2 installation is incomplete, use a separate empty installation directory such as `%LOCALAPPDATA%\Programs\DubX-063`. Preserve the earlier directory, user projects, data and credentials. Do not overwrite an existing working installation. For updates of a working installation, use Launcher updates.
5. Verify the local UI and backend at http://127.0.0.1:3000/api/health and check that DubX Launcher is installed. Keep the desktop service loopback-only. Do not enable external tunnels.
6. The user must authorize their own WorkBuddy account in Launcher settings and enter their own Fish Audio credentials in DubX. The native WorkBuddy login does not require PowerShell. Choose the supported DeepSeek or Tencent Hy4 Flash model in the web settings. Never ask for secrets to be pasted into chat or transfer developer credentials.
7. Report installed version, actual dependency and model preparation results, and remaining setup. A regular chat without local computer access cannot install software. The executable is unsigned; do not claim independent clean-PC testing unless actually completed.

Only use the official public distribution repository.
