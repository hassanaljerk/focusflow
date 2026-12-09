# AGENTS.md — FocusFlow working notes

This file is for an agent picking the project up cold. `CLAUDE.md` is an identical copy.

## Project path

```
/storage/emulated/0/Download/focusflow_ui/FocusFlow-package/focusflow
```
(Inside proot Ubuntu it is bind-mounted, see "Environment".)

Chosen because it is the newest of four copies found under `~/storage/downloads/focusflow_ui`
(pubspec mtime 2026-12-09 12:13; the others are 2026-12-08 23:26 and contain duplicate
`main(1).dart` / `README(1).md` files).

## Folder structure

```
pubspec.yaml            name: focusflow, sdk >=3.2.0 <4.0.0, deps: flutter_localizations, shared_preferences
lib/main.dart           FocusFlowApp (MaterialApp, themes, locale) + Shell (gradient + floating nav)
lib/core/palette.dart   Palette ThemeExtension (light/dark), brandGradient/brandShadow/cardShadow,
                        uiText/displayText, buildTheme
lib/core/strings.dart   S: every user-facing string in ar + en, Arabic-Indic digits, plurals
lib/core/app_state.dart Task, ReviewItem, FocusTimer (ChangeNotifier), AppState (ChangeNotifier), AppScope
lib/core/widgets.dart   Pressable, Surface, Tag, CountBadge, IconBtn, ScreenTitle,
                        PillButton, Segmented, CheckDot, ProgressRing, motion(), isRtl()
lib/core/art.dart       code-drawn art: CalendarClockArt, ClockArt (CustomPainter, palette-aware)
lib/screens/home_screen.dart     header (theme + language), FocusDial (60 ticks), task pill, controls
lib/screens/tasks_screen.dart    filters Segmented, reorderable list, add field
lib/screens/review_screen.dart   banner, pinned interval bar, due/upcoming/all tabs, cards, smart timer
lib/screens/history_screen.dart  week/month/year, record card, stats, bar chart, progress + checklist
assets/fonts/           IBM Plex Sans Arabic (300..700) + ReemKufi-Variable + OFL licenses
assets/images/          Fluent 3D emoji PNGs + LICENSE files. NOT referenced by lib/ and NOT
                        bundled (removed from pubspec assets); kept on disk, never delete.
                        All UI art is drawn in code (`lib/core/art.dart`, Material icons).
design/reference.png    OWNER-ONLY reference image. Never read, analyze, move, rename, delete,
                        never add to pubspec assets, never load in the app.
test/                   widget tests (T5)
```

## Design spec (authoritative — do not look at design/reference.png)

- Arabic-first, RTL; English second. Light: lilac paper `#F6F3FB`, white surfaces, brand `#5B3FD9`.
  Dark: midnight `#0B0A14`, surfaces `#13111F`, brand `#8B72FF`.
- Visual language (merged from the first project, 2026-12-09): lavender top-to-bottom screen
  gradient (`bgTop` → `bgBottom`), 22 px cards with a soft brand-tinted shadow plus a hairline
  border, gradient brand buttons (`brand` → `brandAlt`) with a coloured shadow, floating rounded
  bottom nav. One brand family; pill buttons.
- **No bitmap images in the UI** (owner instruction, 2026-12-09): the calendar+clock, the small
  clock and every decorative badge are drawn with `CustomPainter` (`lib/core/art.dart`) or Material
  icons; `assets/images/` is no longer declared in `pubspec.yaml`. A widget test asserts that no
  `Image` widget exists on any tab.
- Home: round dial with a continuous progress arc (rounded caps, brand gradient, soft glow) that
  fills as time passes; big timer digits in the centre in IBM Plex Light with tabular Western
  numerals (`29:54`, `FontFeature.tabularFigures()`) so they never jitter. Task pill below, then a
  single row of circular controls: Reset — Play/Pause — Skip. Top bar: sun-moon theme toggle on one
  side, language toggle on the other.
- Review: the 1 → 3 → 7 → 14 → 30 day schedule is a fixed bar under the title (outside the
  scrolling list) and the cards are sorted by interval.
- Fonts: IBM Plex Sans Arabic for UI (family `Plex`), Reem Kufi for headings (family `Kufi`).
  Arabic-Indic digits in Arabic, **except the timer readout**, which uses Western tabular digits
  in both languages (owner request, 2026-12-09).
- Bottom nav: 4 tabs — Home, Tasks, Review (count badge), History.

## Rules

- Never use `letterSpacing` on Arabic text (breaks letter joining).
- Add packages only when truly needed (`shared_preferences` ok; vibration/notifications ok for T6).
- Every new user-facing string goes in `lib/core/strings.dart` in both Arabic and English.
- Do not delete assets or license files (`LICENSE-*.txt`, `OFL-*.txt`).
- Keep the structure: `lib/core` (palette, strings, app_state, widgets) and `lib/screens`.
- RTL: use `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`,
  `BorderRadiusDirectional`; no left/right for layout. Mirror only directional icons
  (back arrow, caret, send); never clock/check/play/brain/calendar. Numbers/times/percentages
  keep LTR order inside RTL. Ring/bar animations must progress sensibly in RTL.
- Touch targets >= 44x44, Semantics labels on icon-only buttons, colours only from `Palette`.
- Animations must respect `MediaQuery.disableAnimations` (use `motion(context, ms)`).

## Commands

**Owner instruction (2026-12-09): do not install or download Flutter / the Android SDK in
Termux.** Everything is checked on GitHub runners. Local commands below are history only.

```bash
# local (no Flutter installed): only these are meaningful
git status && git push origin main
node ~/fflogs/balance.js lib      # crude brace/paren sanity check
```

On GitHub (`.github/workflows/build-apk.yml`, two jobs):
```bash
flutter create --platforms=android,web --project-name focusflow /tmp/scaffold
cp -r /tmp/scaffold/android /tmp/scaffold/web . && rm -f test/widget_test.dart
flutter pub get
flutter analyze
flutter test
flutter build apk --release     # artifact: focusflow-apk
flutter build web --release     # job "web", artifact: focusflow-web
```

Watch a run from Termux (already authenticated with `gh`):
```bash
gh run list --limit 5
gh run watch <run-id>
gh run view <run-id> --log-failed
```

Historical: a proot Ubuntu guest with the arm64 Dart SDK was prepared (see Environment notes) but
the 733 MB Flutter archive never finished downloading at 20–150 KB/s.

## Getting the APK (no local Android SDK needed)

`.github/workflows/build-apk.yml` builds `app-release.apk` on every push and on demand.

1. Create an empty repository on GitHub (no README, no .gitignore).
2. From the project folder:
   ```bash
   git remote add origin https://github.com/<user>/<repo>.git
   git branch -M main
   git push -u origin main
   ```
   (Termux: `gh auth login` or a personal access token as the password.)
3. Open the repo → **Actions** → *Build APK* → the run for your push.
4. When it is green, open the run → **Artifacts** → download `focusflow-apk`
   (a zip containing `app-release.apk`). Sideload it on the phone.
5. To rebuild without pushing: **Actions → Build APK → Run workflow**.

The workflow runs `flutter create --platforms=android,web .` first, because the repo has no
`android/` folder yet; that only generates the missing platform scaffolding.

Local alternative (needs an Android SDK + Java 17, not available in this proot):
`flutter build apk --release`.

## Environment notes

- Host: Termux on Android 14, aarch64, 7.4 GB RAM (~2.7 GB available). No system `flutter`/`dart`.
- `which` is not installed in Termux — use `command -v`.
- `/tmp` is NOT writable in Termux (`drwxrwx--x shell shell`); use `$TMPDIR` or `~/fflogs`.
- Network: Termux/Ubuntu mirrors deliver ~7–100 KB/s; `storage.googleapis.com` reached
  ~480 KB/s when it was the only transfer. Download big files one at a time, resume with
  `curl -C -`, and reconnect every ~90 s (`~/dl.sh` does exactly that).
- `git` refuses the project folder ("dubious ownership") because it is on shared storage;
  `git config --global --add safe.directory <project>` fixes it.
- **proot**: `pkg install proot-distro` wants 661 MB (python/pip/tk/llvm) at ~7 KB/s, so only
  `proot` was installed and the rootfs extracted by hand:
  ```bash
  curl -L -o ubuntu-base.tar.gz \
    https://cdimage.ubuntu.com/ubuntu-base/releases/24.04/release/ubuntu-base-24.04.3-base-arm64.tar.gz
  mkdir -p ~/ubuntu && tar -xzf ubuntu-base.tar.gz -C ~/ubuntu --hard-dereference
  printf 'nameserver 1.1.1.1\nnameserver 8.8.8.8\n' > ~/ubuntu/etc/resolv.conf
  ```
  `--hard-dereference` is required (Android app storage forbids hardlinks); two hardlinks
  (`usr/bin/perl5.38.2`, `usr/bin/uncompress`) still fail — harmless.
- **proot exec fails without this**: Termux exports `LD_PRELOAD=libtermux-exec-ld-preload.so`,
  which does not exist inside the guest, so every `execve` returns ENOENT. `~/ubuntu.sh`
  unsets `LD_PRELOAD`/`LD_LIBRARY_PATH` before `exec proot`.
- Guest must run as fake root (`proot -0`) or `dpkg` refuses: "requested operation requires
  superuser privilege". `--link2symlink` is also passed.
- apt is restricted to `Components: main` (universe index is 15 MB at 7 KB/s); that still
  covers `curl git unzip xz-utils ca-certificates`. `openjdk-17-jdk` lives in universe, so
  local APK builds are not attempted.
- The project sits on FUSE shared storage (`/storage/emulated/0`): no symlinks, no exec bits,
  slow I/O. Flutter SDK itself is installed inside the Ubuntu rootfs (ext4).
- Storage already accessible (`~/storage/downloads` works), no `termux-setup-storage` needed.

## Verified (CI run 48322956643, branch `agent/focusflow-v2`, commit `b7fe716`)

Both jobs green on `ubuntu-latest` with Flutter **3.35.7**:

| step | result |
|---|---|
| `flutter analyze` | `No issues found! (ran in 10.9s)` |
| `flutter test` | `🎉 20 tests passed.` |
| `flutter build apk --release` | `✓ Built build/app/outputs/flutter-apk/app-release.apk (48.0MB)` |
| `flutter build web --release` | `✓ Built build/web` |
| artifacts | `focusflow-apk`, `focusflow-web` |

After merging into `main` (commit `15bd779`), run 48334559156 on `main` is also green: analyze
8.2 s, 20 tests, APK 48.0 MB, web built.

The APK dropped 48.9 → 48.0 MB once the PNG assets stopped being bundled (run 48307235079 → 48313306423).

## Why Flutter is pinned to 3.35.7

Stable 3.50.2 breaks this codebase twice over, both discovered from real CI logs:

1. `IconData` became `final`, so `phosphor_flutter 2.1.0` (latest) cannot compile:
   `Error: The class 'IconData' can't be extended outside of its library because it's a final class.`
   → the app now uses Material `Icons` and the `phosphor_flutter` dependency was removed
   (its license file stays, per the rules).
2. `package:flutter/material.dart` is deprecated in favour of `material_ui`, and `flutter analyze`
   exits non-zero on those infos (`13 issues found` → exit 1).

Migrating to `material_ui` would make the project unbuildable on 3.35 and below, so the workflow
pins `flutter-version: '3.35.7'` (still the stable channel, just reproducible). To move to 3.47+,
replace every `package:flutter/material.dart` import with `material_ui` and re-run CI.

## Progress log

### 2026-12-09
- Located project, `git init` + baseline commit `125fcee`, `.gitignore` with `build/`,
  `.dart_tool/`, `.flutter-plugins*`.
- Read every file in `lib/` and `pubspec.yaml`. Created `TASKS.md` and this file.
- Prepared a proot Ubuntu guest (arm64) and installed curl/git/unzip/xz there. The Flutter
  archive download (733 MB) reached 226 MB at 20–150 KB/s, then the owner redirected verification
  to GitHub Actions; the guest, the partial archive and the helper scripts were deleted afterwards.
- Code work: background-correct timer (end timestamp + injectable clock + lifecycle resync),
  `shared_preferences` persistence behind a `Store` seam, finish feedback (haptic, system sound,
  snackbar), Review filter on Tasks now means "due for review", RTL/layout fixes, 44 px targets,
  `onDanger` palette token instead of `Colors.white`, tests and CI workflow.
- Assets: every font/asset in `pubspec.yaml` exists; PNG and TTF magic bytes verified.
- Pushed to `agent/focusflow-v2` and iterated against real CI logs: fixed a shadowed constructor
  parameter (`timer.configure` on a nullable), `ReorderableListView.padding` needing `EdgeInsets`,
  the Phosphor/IconData breakage, an off-screen test surface, and two genuine overflows
  (`PillButton` labels, the review card's outer Row at 320 px).
- Final run: analyze clean, 16/16 tests, APK + web artifacts uploaded.

### 2026-12-09 (design merge, second pass)
- Owner asked to merge with the first project (`origin/main`), biased toward its design, with no
  new images, keeping every feature, plus a record number in History, review intervals pinned to
  the top of the Review screen, and review tasks sorted by interval.
- Checked `origin/main` first: 9 files, **no `pubspec.yaml`, no `assets/`, zero `Image.asset`
  usages** — it draws its illustrations in code. So "no new images" means the existing
  `assets/images/*` stay untouched; nothing was added or removed.
- Applied the first project's language in `palette.dart` (`bgTop`/`bgBottom`, `brandAlt`,
  `brandGradient`, `brandShadow`, `cardShadow`), `Surface` (22 px + soft shadow + hairline),
  `PillButton`/`IconBtn` (gradient + shadow), `Shell` (gradient behind every screen) and `_NavBar`
  (floating rounded card).
- Review: `_ScheduleCard` became `_IntervalBar`, rendered in a `Column` **outside** the scrolling
  `ListView`, and the list is sorted ascending by `ReviewItem.days`.
- History: `_RecordCard` shows the best day streak for the selected range above the stat tiles;
  bars got a brand gradient.
- Added two tests: ordering + pinned bar, and the record card per range (16 → 18 tests).

### 2026-12-09 (images removed, art restored)
- Owner: keep the design unchanged, remove the images, and bring back the code-drawn elements
  because they look better.
- `Asset3D` and every `Image.asset` call are gone; `assets/images/` was removed from the pubspec
  `assets:` list (files and licenses stay on disk untouched, so the APK no longer carries them).
- New `lib/core/art.dart`: `CalendarClockArt` (port of the first project's `CalendarClockPainter`,
  now palette-aware so it works in dark mode) and `ClockArt`. Used in the Review header/banner,
  the smart-timer card and the History header. Stat tiles use tinted icon discs; the theme toggle
  uses sun/moon Material icons.
- Added a test that walks all four tabs and asserts `find.byType(Image)` is empty (18 → 19 tests).

### 2026-12-09 (timer screen refresh)
- Owner forwarded a design note: continuous rounded progress ring with gradient/glow, cleaner
  thinner timer digits with tabular Western numerals, and one row of circular controls with a
  merged Play/Pause in the centre plus Reset and Skip.
- `DialPainter` now paints a track circle + a swept `SweepGradient` arc with `StrokeCap.round`,
  a blurred glow underneath and the breathing inner halo. The 60 tick marks are gone.
- Timer digits: `Plex` Light 300 at 66 px, `FontFeature.tabularFigures()`, LTR — `30:00` in both
  locales (the only place Western digits are used in Arabic; everything else stays Arabic-Indic).
  The dial caption now reads "Focusing" while the timer runs.
- `_Controls` is a single `Row` of `_RoundButton`s: Reset (56) — Play/Pause (84, gradient) — Skip
  (56), each with a small label so the text finders and accessibility keep working.
- `AppState.skip()` moves to the next unfinished task (wrapping, skipping completed ones) and
  resets the timer; new string `s.skip`.
- New test: skip selects the next unfinished task and resets the duration (19 → 20 tests).

## UNVERIFIED

- Visual fidelity: no screen and no browser here, so layout/colour judgement comes from code and
  from the widget tests only (no RenderFlex overflow at 320 px / textScaler 1.3 in both locales
  and both themes).
- Runtime behaviour on a real Android device (haptics, system sound, `shared_preferences`
  round-trip after a real restart) — the APK is built but not installed here.

## Merge status

PR #1 merged into `main` on 2026-12-09 (merge commit `15bd779`). The workflow now runs on `main`:
run 48334559156 is green (analyze 8.2 s, 20 tests, APK 48.0 MB, web built). The first project's
`build_apk.yml` / `web_preview.yml` are gone with the old tree; only `build-apk.yml` remains.
