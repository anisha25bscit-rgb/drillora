# Drillora

Drillora is an offline-first Flutter companion app for emergency and rescue drills. It helps people learn what to do before, during, and after emergencies with concise explanations, step-by-step checklists, and quick-reference summaries.

The app ships with six sample drills and 30 checklist items. All content is bundled locally, and bookmarks and checklist progress are saved on the device with `shared_preferences`; no backend or network connection is required.

## Features

- **Welcome screen** with the Drillora introduction and an **Explore Drills** entry point.
- **Topic browser** with:
  - Live search across drill titles, summaries, categories, and phases.
  - Category filter chips for `All`, `Fire Safety`, `Health`, `Natural Hazard`, `Preparedness`, and `Weather Hazard`.
  - Status filters for `All`, `Bookmarked`, `In Progress`, and `Completed`.
  - Summary counts for total, bookmarked, in-progress, and completed drills.
  - Drill cards grouped into sorted `In Progress`, `Not Started`, and `Completed` sections.
  - Per-drill progress badges, bookmark star toggles, pull-to-refresh, and friendly empty states.
- **Topic detail screen** with phase/category badges, overview, explanation, examples, key points, progress summary, bookmark toggle, and actions to open the checklist or quick reference.
- **Interactive drill checklist** with phase-grouped steps, animated progress, `Mark all` and `Reset` actions, and protection against accidental rapid double taps.
- **Quick Reference screen** highlighting the topic summary and essential key points.
- **Bookmark and progress sync** across the topic list, topic detail, checklist, and bookmarks filter through a shared `AppState`.
- **Local persistence** that restores saved bookmarks and checklist progress before the first frame, serializes writes, and degrades gracefully if storage is unavailable.
- **Responsive, overflow-safe UI** with long-title handling, progress animations, and Material-based theming.

## Included drills

| Drill | Phase | Category |
| --- | --- | --- |
| Earthquake | During | Natural Hazard |
| Fire | Before | Fire Safety |
| Flood | After | Natural Hazard |
| Cyclone | Before | Weather Hazard |
| Medical Emergency | During | Health |
| Evacuation Drill | During | Preparedness |

> Drillora provides general preparedness guidance for practice and learning. Always follow local emergency services, workplace safety procedures, and official instructions during a real emergency.

## Tech stack

- Flutter and Dart
- `material_ui` widgets and theming
- `shared_preferences` for local persistence
- `flutter_test` and `flutter_lints` for tests and static analysis

## Getting started

### Requirements

- Flutter SDK with Dart `>=3.4.0` (verified locally with Flutter `3.50.3` and Dart `3.14.3`)
- Google Chrome for web development

### Run the app

From the repository root:

```bash
cd drillora_app
flutter pub get
flutter run -d chrome
```

If Chrome is not listed as a device, run `flutter devices` to check available devices or `flutter config --enable-web` to enable web support.

### Run checks

```bash
flutter analyze
flutter test
```

The test suite currently contains 13 test files and 54 tests covering models, state, progress utilities, storage, every screen, navigation, bookmarks, and the end-to-end flow. The final verified run completed with no analyzer issues and all 54 tests passing.

## Project structure

```text
drillora_app/
├── lib/
│   ├── main.dart                  # Startup, storage hydration, and navigation
│   ├── data/                      # Sample drills and checklist items
│   ├── models/                    # DrillTopic and ChecklistItem models
│   ├── screens/                   # Welcome, list, detail, checklist, reference
│   ├── state/                     # Shared AppState for bookmarks and progress
│   ├── theme/                     # App-wide colors and theme
│   ├── utils/                     # Progress helpers and StorageService
│   └── widgets/                   # Bookmark button, progress badge, empty state
├── test/                          # Unit, widget, and integration-style flow tests
├── pubspec.yaml
└── analysis_options.yaml
```

## Data and persistence

- Sample topics live in `lib/data/sample_topics.dart`.
- Sample checklist items live in `lib/data/sample_checklists.dart`.
- `StorageService` stores bookmarks under `drillora_bookmarks` and checklist progress under `drillora_checklists`.
- `main()` loads persisted state before `runApp`, and `DrilloraApp` unbinds storage when disposed.

## Documentation

See the [Prompt Usage Report](../PROMPT_USAGE_REPORT.md) for the completed prompt history, commit mapping, verification results, and quota evidence note.
