# Drillora

Drillora is an offline-first Flutter emergency-preparedness app that helps people learn and rehearse the right actions before, during, and after emergencies. It covers six sample drills — Earthquake, Fire, Flood, Cyclone, Medical Emergency, and Evacuation Drill — with clear explanations, real-world examples, key points, interactive checklists, and saved progress.

## Features

- **Six emergency drill topics** grouped by phase (Before, During, After) and category.
- **Topic discovery** with live search, category filter chips, and status filters (All, Bookmarked, In Progress, Completed).
- **Summary dashboard** showing total drills, bookmarks, in-progress/completed counts, and overall completion.
- **Topic details** with explanation, examples, key points, progress status, and progress bar.
- **Quick Reference** screen with a compact phase summary and numbered key points for fast review.
- **Interactive drill checklists** grouped by phase, with 44px+ tap targets, Mark all/Reset actions, smooth completion animations, and live progress updates.
- **Bookmarks** that stay in sync between the topic list and topic detail and persist across app restarts.
- **Local persistence** using `shared_preferences`, with resilient read/write handling and serialized saves.
- **Friendly empty states** for missing bookmarks, empty filters, no search matches, and unavailable drill lists.
- **Pull-to-refresh** on the topic list to reload saved state.
- **Consistent Material 3 dark theme** with reusable status and bookmark widgets.

## Requirements

- Flutter SDK with Dart `^3.14.3`
- A configured Flutter target, such as Chrome for web

## Run Locally

From this directory:

```powershell
cd drillora_app
flutter pub get
flutter run -d chrome
```

To run on a fixed port:

```powershell
flutter run -d chrome --web-port=8080
```

## Verify

```powershell
flutter analyze
flutter test
```

The test suite covers widgets, navigation, storage, progress utilities, checklists, bookmarks, filters, responsive lists, and the full end-to-end app flow (55 tests).

## Project Structure

```text
drillora_app/
  lib/
    data/        Sample drill topics and checklist items
    models/      DrillTopic and ChecklistItem models
    screens/     Welcome, topic list, topic detail, checklist, reference
    state/       AppState (bookmarks and checklist progress)
    theme/       AppColors and Material 3 dark theme
    utils/       Progress utilities and SharedPreferences storage
    widgets/     Reusable BookmarkButton and StatusBadge
    main.dart    App bootstrap and MaterialApp setup
  test/          Unit, widget, persistence, and full-flow tests
```

## Data and Persistence

Drillora ships with bundled sample data and does not require a backend or login. On startup, `AppStorage.loadAppState()` restores saved bookmarks and checklist progress from `shared_preferences` before the UI is shown. Changes are saved locally as they happen and survive app restarts.

## Documentation

- [Prompt Usage Report](../PROMPT_USAGE_REPORT.md) — completed prompt history and evidence notes.
- [Changelog](../CHANGELOG.md) — commit-by-commit progression entries.
