# DubX 0.8.9 - Stop, Resume, Delete task controls

- New: Stop, Resume and Delete buttons on the main task history and on every task detail page.
- Stop queued tasks immediately. Stop running tasks safely by requesting an interruption, showing Stopping until the worker has truly acknowledged the request.
- Resume a stopped task from the interrupted stage. All completed stages, translations, model caches and already synthesized Fish TTS segments remain reusable.
- Delete a task and its generated files and history only after confirmation; active jobs cannot be deleted while running or stopping.
- Hardens races: interrupted tasks never finish as succeeded, queued work is claimed before deletion, no deletion outside workfolder, protected symlinks.
- Handles restart while a stop request was pending. Keeps manual stage handling and voice casting intact.
- No new Python dependencies. All languages and voice quality from v0.8.8 are preserved.
- Regression tests: 572 backend tests (excluding unrelated locally modified WorkBuddy bridge tests); 16 frontend tests; release updater check on isolated v0.6.0 install.
- Native launcher and FFmpeg/Demucs, Fish S3, subtitles, DeepSeek and user settings are unchanged. No user keys, videos or private WorkBuddy files are in the update.
- IMPORTANT: Stop is cooperative, not an unsafe process kill. In a long blocking GPU or network call, the running stage may finish its current call before the worker fully stops.

Click Stop, wait for the state Stopped, then either Resume or Delete. A paused voice-casting task can also be deleted, or can continue normally using the voice-cast confirmation.
