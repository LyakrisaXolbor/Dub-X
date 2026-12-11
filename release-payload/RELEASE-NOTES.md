# DubX 0.8.7 - English to Russian dubbing

- New: English -> Russian (en-ru) from YouTube URLs and uploaded MP4/MOV.
- English Whisper + optional Qwen3-ASR transcription audit, Nemotron/CAM++ speaker verification.
- Context-aware Russian DeepSeek translation with English-idiom, sarcasm, pronoun, profanity and pacing guidance.
- Supported: fictional parody dubbing, Fish S3, optional voice-casting pause, per-role Fish library IDs, subtitles, background preservation and elastic timing.
- Existing Chinese -> Russian and Chinese -> English remain unchanged.
- Complete English -> Russian 41-second automated smoke test passed: 8 translated/voiced lines, no cross-talk or source-language fallback, no speech-text mismatch.
- Launcher and updater preserve each user's .env, API keys, app settings, local DB, video projects and model downloads.

To use: choose English -> Russian in the Direction dropdown when starting a task.
The default direction remains Chinese -> Russian to preserve existing workflows.
API keys and account credentials are not distributed. Fan custom prompts are local per user.
