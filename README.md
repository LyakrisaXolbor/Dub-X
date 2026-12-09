# DubX

AI-powered video dubbing for Windows 10/11 x64.

**[Download the latest DubX release](https://github.com/LyakrisaXolbor/Dub-X/releases/latest)**

## Установка

1. Скачайте `DubX-Bootstrapper.exe` из последнего релиза и запустите его. Поле GitHub token оставьте пустым.
2. Установщик подготовит Python 3.12, Node.js, FFmpeg, PyTorch, Whisper, Demucs и CAM++. Будет создан ярлык DubX Launcher.
3. В настройках DubX подключите собственный Fish Audio и авторизуйте WorkBuddy/DeepSeek. После этого можно обрабатывать видео.

Для установки через ИИ-агента с доступом к вашему компьютеру достаточно попросить: «Установи DubX из https://github.com/LyakrisaXolbor/Dub-X по инструкции AGENTS.md». Агент может использовать [Install-DubX.ps1](Install-DubX.ps1).

Обновления доступны через лаунчер без GitHub-токена. Настройки и проекты сохраняются.

## Installation (English)

Download the native bootstrapper from Releases, or follow [AGENTS.md](AGENTS.md) for AI-assisted installation. Internet access, Windows x64, and sufficient disk space for model downloads are required. NVIDIA CUDA acceleration is recommended; CPU fallback is supported. Your own Fish Audio credentials and WorkBuddy/DeepSeek authorization are needed.

## Verification and limitations

v0.6.2 passed an extracted-package runtime smoke test with an existing Python runtime, and an updater preservation test. A full installation on a separate clean Windows PC has not yet been verified. The native EXE is unsigned. Do not disable Windows security tools or bypass security warnings.

The release contains the compiled application and licensed third-party components, not developer account credentials or personal data. The development repository is separate.
