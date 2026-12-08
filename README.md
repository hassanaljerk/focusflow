# FocusFlow Flutter UI starter

## Contents
- `main.dart`: Single-file Flutter UI prototype with Home, Tasks, Review, History, Dark Mode and Light Mode.

## How to try it
1. Create a Flutter project or use your existing Flutter project.
2. Copy `main.dart` into `lib/main.dart` (make a backup of your existing file first).
3. Run `flutter run`.

## Important integration notes
This is a UI starter/prototype, not a production-ready replacement for your existing app.
- Sample tasks and history statistics are in-memory demo data.
- The timer runs locally while the app is open.
- Completing a task adds it to the demo Review list.
- The Review button opens the Home timer in Review Mode.
- Persist tasks, timer sessions, review stages, and schedules using your existing database/repositories.
- Implement real date-based Due Today / Upcoming / Overdue filtering in your existing state-management architecture.
- Adapt widgets to your existing app rather than blindly replacing existing project files.
- `withValues(alpha: ...)` requires a recent Flutter version. If your Flutter SDK is older, replace it with `withOpacity(...)`.
