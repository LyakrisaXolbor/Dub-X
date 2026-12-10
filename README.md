# DubX

AI-powered video dubbing for Windows 10/11 x64.

**[Download the latest DubX release](https://github.com/LyakrisaXolbor/Dub-X/releases/latest)**

## Что нового в v0.7.0

- Независимая проверка полноты речи через Silero VAD: DubX ищет участки, которые пропустил Whisper, и по возможности восстанавливает их уже установленной моделью Whisper Large V3.
- Защита оригинального фонового звука от незапланированного возвращения китайских голосов в дубляж.
- Перевод с учётом говорящих, контекста и длительности фраз. Дополнительная проверка точности запускается только для подозрительных реплик.
- Диагностика качества на странице задачи: пропуски речи, сомнительные места перевода и слишком сильное ускорение озвучки.

Готовые видео из старых задач не изменяются автоматически. Для использования новых алгоритмов необходима новая обработка. Дополнительные ASR-модели Qwen3-ASR и FireRedASR2, разделение DBS и экспериментальный анализ эмоций **не включены по умолчанию**: их стабильность в Windows пока не подтверждена.

**Обновление с 0.6.4:** откройте лаунчер, завершите активные задачи, нажмите «Проверить обновления» и подтвердите установку. Для новой зависимости Silero VAD требуется доступ к интернету. Ключи, история, модели, видео и Python-окружение должны сохраняться. Обновление проверено на отдельной тестовой установке со старыми файлами, но не на каждом пользовательском компьютере.

## Установка (v0.6.3 и новее)

1. Скачайте `DubX-Bootstrapper.exe` из последнего стабильного релиза версии 0.6.3 или новее. Сверьте SHA-256 по `SHA256SUMS.txt`. Если опубликована только более старая версия, не используйте её для новой установки.
2. Запустите EXE и нажмите «Установить DubX». GitHub token оставьте пустым. Установщик использует обычные программы Windows, WinGet и Python, без запуска PowerShell-скриптов и без изменения политики ExecutionPolicy.
3. Установщик проверит Python 3.12 x64, Node.js, shared FFmpeg, PyTorch, декодирование аудио и подготовку моделей Whisper, Demucs, CAM++. В конце создаст ярлык и откроет DubX.
4. Для подключения WorkBuddy откройте настройки лаунчера и авторизуйте собственный аккаунт. В веб-интерфейсе выберите DeepSeek или Tencent Hy4 Flash и добавьте собственный ключ Fish Audio.

Если установка 0.6.2 уже прервалась, выберите отдельную новую папку (например, `%LOCALAPPDATA%\Programs\DubX-063`), сохранив старые файлы. Не удаляйте существующие проекты, ключи или рабочую установку. Для обычных обновлений используйте лаунчер.

Для ИИ-агента: «Установи DubX из https://github.com/LyakrisaXolbor/Dub-X по инструкции AGENTS.md». Не требуется передавать архивы, GitHub-токены или чужие ключи.

## Обновление установленного DubX

Откройте DubX Launcher, дождитесь завершения активных задач, нажмите «Проверить обновления» и подтвердите установку новой версии. Повторно скачивать Bootstrapper или создавать новый каталог не нужно. Ключи, история задач, медиа, Python-окружение и модели сохраняются. При первом обновлении лаунчер может выполнить стандартную проверку Python-зависимостей.

В версии 0.6.4 и новее доступен адаптивный размер пакета перевода. Если в предыдущей версии был сохранён ручной лимит, выберите «Авто (до 150 реплик)» в веб-настройках. Фановый дубляж включается отдельно для каждой новой задачи.

## Installation (English)

Use the native bootstrapper from a stable release v0.6.3 or newer. Follow [AGENTS.md](AGENTS.md). PowerShell scripts are no longer required for the native installation and WorkBuddy connection. Internet access, Windows x64, WinGet, and sufficient disk space for model downloads are required. Respect Windows application-control policies and any administrator approval prompts.

## Verification and limitations

The native executable is unsigned. Do not disable Windows security tools or change the execution policy to install DubX. The package is checked against the installer requirements. A complete installation on a separate clean Windows PC has not yet been verified. Your own provider authorization is required.

The distribution contains compiled application code and licensed third-party components, not developer account credentials or personal data.
