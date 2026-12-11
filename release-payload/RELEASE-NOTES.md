# DubX 0.8.8 - Mixed English + Chinese -> Russian dubbing

- New: English + Chinese -> Russian (mixed-ru) from YouTube, Bilibili and local video.
- Automatically detect original EN/ZH per bounded speech window, not per whole film.
- Keep detected language on each source cue; preserve speaker identities across language switches.
- Use existing Whisper and Silero VAD models; optional Qwen3-ASR checks each cue independently and reports language conflicts.
- DeepSeek produces one coherent idiomatic Russian story from the two input languages.
- Existing fictional parody redubs, Fish S3, optional character voice casting, user Fish library IDs, subtitles, original ambience and elastic speech timing remain available.
- Chinese -> Russian, English -> Russian and other translation modes remain unchanged; default stays Chinese -> Russian.
- Real 52-second mixed video smoke test: Chinese -> English -> Chinese -> English; 16 translated lines, 4 detected voices, 15 Fish TTS units, 0 overlaps, 0 TTS spoken-text disagreements; one unusually short cue triggered an emergency 1.53x speech fit, reported by QA.
- Installer regression passed from v0.6.0; preserves existing user database, .env, private API keys, OAuth settings, videos, local models and virtualenv.

To use: select 'English + Chinese -> Russian (auto-detect)' in the translation direction dropdown.
Only the new mixed mode activates multilingual source detection; original language-specific workflows are unchanged.
