# FocusFlow — Task Tracker

Project: `/storage/emulated/0/Download/focusflow_ui/FocusFlow-package/focusflow`
Legend: `[ ]` todo · `[~]` in progress · `[x]` done

- [~] T1 Environment (proot Ubuntu + Flutter stable, web target)
- [ ] T2 Analysis (`flutter pub get`, `flutter analyze`, assets/fonts exist)
- [ ] T3 Build + run on web (build web, serve 8080, curl 200)
- [ ] T4 Layout & RTL review (directional APIs, mirroring, LTR digits, 44px targets, Semantics, 320px @1.3 text scale test)
- [ ] T5 Logic & tests (timer, tasks, review→home, theme/lang, ar/en × light/dark)
- [ ] T6 Completion (shared_preferences persistence, finish feedback, background-correct timer via end timestamp)
- [ ] T7 Polish check vs Design spec (dark `_dark` images)
- [ ] T8 APK via GitHub Actions workflow + docs
- [ ] T9 Final report (re-run analyze + tests, update docs)

## Decisions log

- 2026-12-09: Chose `FocusFlow-package/focusflow` as project root — newest of 4 copies (pubspec mtime 12:13 vs 23:26 previous day) and the only one without duplicate `main(1).dart` / `README(1).md` junk.
- 2026-12-09: Termux mirrors download at ~7–10 KB/s while `storage.googleapis.com` gives ~200 KB/s, so the Flutter SDK is fetched as the official linux archive instead of `git clone` (github.com/codeload returned 0 bytes in 25 s). The archive is x64, so `bin/cache/dart-sdk` is deleted and the flutter tool re-fetches the arm64 Dart SDK itself.
- 2026-12-09: `pkg install proot-distro` wanted 661 MB (python/pip/tk/llvm) at 7 KB/s, so only `proot` was installed (3 small packages) and the official `ubuntu-base-24.04.3-base-arm64` rootfs was extracted by hand.
- 2026-12-09: Rootfs extraction needed `--hard-dereference`; two hardlinks (`perl5.38.2`, `uncompress`) still fail on Android app storage — harmless, `perl` and `gunzip` exist.
- 2026-12-09: **proot could not exec any guest binary** until `LD_PRELOAD` was cleared: Termux exports `libtermux-exec-ld-preload.so`, which is invisible inside the guest. `~/ubuntu.sh` unsets `LD_PRELOAD`/`LD_LIBRARY_PATH` before `exec proot`.
- 2026-12-09: Timer rewritten to derive the remaining time from a stored end timestamp (`_endsAt`) instead of decrementing ticks, with an injectable clock so tests can advance time without waiting.
- 2026-12-09: Persistence goes through a small `Store` interface (`MemoryStore` for tests, `PrefsStore` over `shared_preferences` for the app) so widget tests need no platform channels.
