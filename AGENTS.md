# DubX installation instructions for AI assistants

Install only on the user's authorized Windows x64 computer, when explicitly requested.

1. Read the official latest release at https://github.com/LyakrisaXolbor/Dub-X/releases/latest. Check that the release is stable and has `manifest.json`, `SHA256SUMS.txt`, `Install-DubX.ps1`, the ZIP package and `DubX-Bootstrapper.exe`.
2. Download `Install-DubX.ps1` from that release and verify its SHA-256 against `SHA256SUMS.txt`. Inspect the script before running it. Run the provided script using PowerShell (for example, `powershell.exe -NoProfile -File .\Install-DubX.ps1`). The default installation directory is `%LOCALAPPDATA%\Programs\DubX`. Do not bypass OS security policy or disable security software; use the native bootstrapper or request the user's authorization if needed. No GitHub token is required.
3. The script downloads the official package, verifies its SHA-256, installs missing system and Python dependencies, prepares Whisper, Demucs and CAM++, creates the shortcut and starts the launcher. Allow the installer to finish; report errors accurately. Do not overwrite an existing working installation. For existing installs, use Launcher updates. A partially completed scripted installation can be retried using the same installer.
4. Verify the local UI and backend at http://127.0.0.1:3000/api/health and check that DubX Launcher is installed. The application's desktop service must remain loopback-only; do not enable external tunnels.
5. The user must enter their own Fish Audio credentials and authorize WorkBuddy, or configure a supported DeepSeek provider. Never ask the user to paste keys or tokens into chat, or transfer developer credentials. Report that account authorization remains necessary if it has not been completed.
6. Report the installed version, actual dependency and model preparation results, and any remaining setup. Do not claim a full fresh-PC installation was verified unless it was actually completed. A chat without access to the user's computer cannot install software.

Only use the official public distribution repository. The native EXE is not code-signed. The initial release passed a smoke test with an existing Python environment; an independent clean Windows installation remains unverified.
