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
- **Phone-friendly, overflow-safe UI** with a scrollable welcome layout, horizontally scrollable filter strips that keep drill cards visible, long-title handling, scalable text, progress animations, and Material-based theming.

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

- Flutter `>=3.47.0` with Dart `>=3.13.0` (verified locally with Flutter `3.50.3` and Dart `3.14.3`)
- Google Chrome for web development
- For local Android APK builds: Android SDK command-line tools, Android SDK packages listed below, and JDK 17 (verified with Temurin `17.0.21.1`). GitHub Actions APK builds need no local Android SDK or Android Studio.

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

The test suite currently contains 14 test files and 57 tests covering models, state, progress utilities, storage, every screen, navigation, bookmarks, mobile phone layouts, and the end-to-end flow. The final verified run completed with no analyzer issues and all 57 tests passing.

## Build and install the APK through GitHub (no Android Studio)

The root workflow [`.github/workflows/build-apk.yml`](../.github/workflows/build-apk.yml) builds the Android APK entirely on GitHub Actions. It installs JDK 17 and Flutter `3.50.3` on an Ubuntu runner, runs `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter build apk --release`, and uploads the APK as a workflow artifact.

### Download the APK

- Open the [Releases](https://github.com/anisha25bscit-rgb/drillora/releases) page and download the `drillora-v<version>.apk` attached to the latest release.
- Alternatively, open the repository's **Actions** tab, select the latest successful **Build Android APK** run, and download the `drillora-release-apk` artifact. The artifact is a zip file containing `app-release.apk` and is kept for 90 days.
- Copy the APK to an Android phone, allow installation from unknown sources if prompted, and open it to install. The generated Android project signs builds with the debug keystore, so Android may show an unknown-developer warning; configure a production keystore before publishing to an app store.

### Trigger a build or publish a new release

- Pushing to `master`, opening a pull request against `master`, or manually running **Build Android APK** from **Actions → Run workflow** builds and tests the APK.
- To publish a versioned release with the APK attached automatically:

```bash
git tag v1.0.0
git push origin v1.0.0
```

Tags beginning with `v` trigger the same build and create a GitHub Release with the renamed `drillora-v<version>.apk` asset.

## Build a release APK locally (optional)

### Requirements

- Android SDK containing `platform-tools`, Platform 36, Build-Tools 36.0.0, NDK `28.2.13676358`, and CMake `3.22.1`
- JDK 17 configured for Flutter
- Android SDK location configured with `flutter config --android-sdk` or `ANDROID_HOME` / `ANDROID_SDK_ROOT`

### Build

From the repository root:

```bash
cd drillora_app
flutter pub get
flutter build apk --release
```

The verified release artifact is written to `build/app/outputs/flutter-apk/app-release.apk` (about 47 MB). The repository's generated Android template signs release builds with the debug keystore; configure a production keystore before publishing to an app store.

If Flutter picks an incompatible JDK during the build (for example, a JDK 25 installation that fails while compiling plugin Java sources), point Flutter at JDK 17:

```bash
flutter config --jdk-dir "C:\Program Files\Eclipse Adoptium\jdk-17.0.21.10002-hotspot"
flutter doctor -v
```

### Install Android command-line tools if missing

1. Download the Android SDK command-line tools from <https://developer.android.com/studio#command-line-tools-only>.
2. Extract them so that `cmdline-tools/latest/bin/sdkmanager` (or `sdkmanager.bat` on Windows) exists inside the Android SDK directory.
3. Install the required packages and accept the licenses:

```bash
sdkmanager --sdk_root="C:\Users\<you>\AppData\Local\Android\sdk" "platform-tools" "platforms;android-36" "build-tools;36.0.0" "ndk;28.2.13676358" "cmake;3.22.1"
flutter config --android-sdk "C:\Users\<you>\AppData\Local\Android\sdk"
flutter doctor --android-licenses
flutter doctor -v
```

Accept each license prompt with `y`. If `sdkmanager` is not on `PATH`, invoke it from `cmdline-tools/latest/bin/`. Ensure `ANDROID_HOME` and `ANDROID_SDK_ROOT` point to the same SDK directory when building from a terminal.

## GitHub repository

The project is hosted at <https://github.com/anisha25bscit-rgb/drillora>. The local `origin` remote points to that repository and `master` tracks `origin/master`. Check the branch and remotes first:

```bash
git status
git branch --show-current
git remote -v
```

Push new commits to `master`:

```bash
git push
```

If you are starting from a fresh copy with no remote, add it and set the upstream:

```bash
git remote add origin https://github.com/anisha25bscit-rgb/drillora.git
git push -u origin master
```

If your remote uses `main` as the default branch, either rename the local branch or push directly to `main`:

```bash
git branch -M main
git push -u origin main
```

Use Git Credential Manager or SSH keys for authentication; never commit personal access tokens, keystores, or `key.properties` (keystores and `key.properties` are ignored by Git).

## Project structure

The root `.github/workflows/build-apk.yml` workflow builds, tests, and uploads the Android APK on GitHub Actions.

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
├── android/                       # Android runner and Gradle configuration for APK builds
├── pubspec.yaml
├── pubspec.lock                   # Committed dependency versions for reproducible builds
└── analysis_options.yaml
```

## Data and persistence

- Sample topics live in `lib/data/sample_topics.dart`.
- Sample checklist items live in `lib/data/sample_checklists.dart`.
- `StorageService` stores bookmarks under `drillora_bookmarks` and checklist progress under `drillora_checklists`.
- `main()` loads persisted state before `runApp`, and `DrilloraApp` unbinds storage when disposed.

## Documentation

See the [Prompt Usage Report](../PROMPT_USAGE_REPORT.md) for the completed prompt history, commit mapping, verification results, and quota evidence note.
