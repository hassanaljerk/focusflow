# FocusFlow — Task Tracker

Project: `/storage/emulated/0/Download/focusflow_ui/FocusFlow-package/focusflow`
Legend: `[ ]` todo · `[~]` in progress · `[x]` done

- [x] T1 Environment — **changed by owner**: no local Flutter/Android SDK. Verification moved to
      GitHub Actions runners. (proot Ubuntu + arm64 Dart was set up and worked, but the 733 MB
      SDK download at 20–150 KB/s made local builds impractical.)
- [~] T2 Analysis — code adapted + assets verified on disk; `flutter analyze` runs in CI
- [~] T3 Build web — `flutter build web --release` runs in the `web` CI job
- [x] T4 Layout & RTL review by reading code (directional APIs, mirroring, LTR digits, 44px
      targets, Semantics, RTL-aware bars) + 320px @1.3 widget test
- [x] T5 Logic & tests written (`test/app_test.dart`, `test/layout_test.dart`); run in CI
- [x] T6 Completion — persistence (`Store`/`PrefsStore`), finish feedback (haptic + sound +
      snackbar), background-correct timer from a stored end timestamp
- [x] T7 Polish check vs Design spec (dark `_dark` images used through `Asset3D`)
- [x] T8 APK via GitHub Actions (`.github/workflows/build-apk.yml`) + docs
- [ ] T9 Final report — after the first green run

## Decisions log

- 2026-12-09: Chose `FocusFlow-package/focusflow` as project root — newest of 4 copies (pubspec
  mtime 12:13 vs 23:26 previous day) and the only one without duplicate `main(1).dart` /
  `README(1).md` junk.
- 2026-12-09: Timer derives the remaining time from a stored end timestamp (`_endsAt`) instead of
  decrementing ticks; the clock is injectable so tests advance time without waiting.
- 2026-12-09: Persistence goes through a small `Store` interface (`MemoryStore` in tests,
  `PrefsStore` over `shared_preferences` in the app) so widget tests need no platform channels.
- 2026-12-09: Review filter on Tasks now lists tasks whose name matches a review that is due today
  (previously it showed completed tasks, which contradicted the label).
- 2026-12-09: Ring and dial sweep clockwise in both directions; a clock-like sweep is the sensible
  reading order for a timer, and the icon/label pair carries the direction. Bars grow bottom-up and
  the row order flips with `Directionality`, so the chart reads right-to-left in Arabic.
- 2026-12-09: Phosphor 2.1.0 icons are `IconData` subclasses (`PhosphorFlatIconData extends
  PhosphorIconData extends IconData`) — verified against the published package archive, so the
  `(IconData, IconData, String, int)` nav tuples are valid.
- 2026-12-09 (owner instruction): do not download Flutter or the Android SDK in Termux. All
  analysis, tests, web build and APK build happen on GitHub runners.
