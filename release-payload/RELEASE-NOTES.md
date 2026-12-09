## DubX 0.6.3 - Windows x64

Installation reliability update, including the latest dubbing features.

- Native EXE installer prepares Python, Node.js, shared FFmpeg and dependencies without running PowerShell scripts or changing execution policies.
- The package includes smoke-python-runtime.py, model preparation and native WorkBuddy connection scripts. Required files are verified before installation and during release packaging.
- The runtime smoke check tests actual audio decoding through TorchCodec/FFmpeg.
- WorkBuddy connection no longer requires PowerShell.
- Tencent Hy4 Flash is selectable alongside DeepSeek for translation, review and timing repair.
- API keys can be revealed and copied in local settings.

### Installation

Download DubX-Bootstrapper.exe from this release and verify its SHA-256 using SHA256SUMS.txt. Run it normally; leave GitHub token blank. Follow any system approval prompts. Do not change execution policy or disable security software. If the earlier 0.6.2 installation is incomplete, choose a new empty directory and preserve the previous directory. Working installations should use the Launcher updater.

### Verified

Native package validation (including rejection of an incomplete package), Python imports and actual audio decoding, extracted backend and web startup, updater preservation of dummy data, and frontend tests passed. A full installation with freshly downloaded system dependencies and model weights on an independent clean PC has not yet been verified. The EXE is unsigned. Your own WorkBuddy and Fish Audio credentials are required.

The distribution contains compiled application code and licensed third-party components, no developer account credentials or private runtime data.