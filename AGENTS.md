# Installing DubX

This repository distributes Windows x64 releases of DubX. Install only at the user's request and on their authorized computer.

1. Open https://github.com/LyakrisaXolbor/Dub-X/releases/latest and confirm a published release exists. If it does not, report that distribution is not ready.
2. Read the release notes and manifest.json. Download the matching official ZIP and verify its SHA-256 against the manifest before extraction. Stop on mismatch. Never disable security software or bypass OS security warnings.
3. Extract into a temporary directory, inspect the included installation instructions, and use the provided installer. Do not copy existing developer files or credentials. Preserve existing user installations; use their launcher for upgrades.
4. Check Python 3.12, Node.js, FFmpeg and PyTorch installation results. Verify GPU compatibility, required model availability, and the launcher shortcut. If a dependency fails, report it rather than claiming success.
5. Verify the local UI and backend health at http://127.0.0.1:3000/api/health. Keep the desktop service bound to loopback. Do not enable external tunnels by default.
6. Ask the user to enter their own Fish Audio credentials and authorize WorkBuddy or configure a supported DeepSeek provider. Never request that secrets be pasted into chat.
7. Report verified results and any remaining setup. A regular chat without access to the user's computer cannot execute the installation.

Do not install from the private development repository or unrelated mirrors. Public release availability is not yet confirmed.
