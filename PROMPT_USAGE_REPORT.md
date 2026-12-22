# Prompt Usage Report

## Project

- **Application:** Drillora (`drillora_app`)
- **Repository:** `mobile-application`
- **Branch:** `master`
- **Documentation scope:** Prompt 23 (README and prompt usage report), Prompt 24 (Android build and Git push documentation), and Prompt 25 (phone usability polish and GitHub Actions APK delivery)

## Completed prompts

Prompts 1 to 22 were completed sequentially, with one implementation commit per prompt. Prompt 23 added the README and this report. Prompt 24 added Android platform scaffolding, verified the release APK build, and expanded the README with Android setup and Git push instructions. Prompt 25 added phone-friendly layout improvements, mobile viewport tests, and a GitHub Actions workflow that builds the APK and publishes it on version tags.

| Prompt | Completed work | Commit | Status |
| --- | --- | --- | --- |
| 1 | Scaffold the Drillora Flutter app with entry point, theme, and models | `81660b4` | Complete |
| 2 | Add sample disaster drill topics | `e883ea8` | Complete |
| 3 | Add sample checklists | `3a4d968` | Complete |
| 4 | Add `AppState` for bookmarks and checklist progress | `7212291` | Complete |
| 5 | Persist bookmarks and checklist progress | `1ec6667` | Complete |
| 6 | Add progress utility functions | `b3aa757` | Complete |
| 7 | Add welcome screen | `72e6efa` | Complete |
| 8 | Add topic list screen | `e582445` | Complete |
| 9 | Add topic detail screen | `0367465` | Complete |
| 10 | Wire screen navigation | `3104201` | Complete |
| 11 | Add search and category filters | `25892ef` | Complete |
| 12 | Add interactive drill checklist screen | `c87a0ad` | Complete |
| 13 | Wire checklist from topic detail | `bed76df` | Complete |
| 14 | Add quick reference screen | `cd16ac8` | Complete |
| 15 | Add bookmark toggle UI | `e5fe690` | Complete |
| 16 | Add progress indicators | `35940d8` | Complete |
| 17 | Group topics into sections | `c1f0196` | Complete |
| 18 | Add summary counts and status filters | `989478e` | Complete |
| 19 | Add empty states and UI polish | `28ed824` | Complete |
| 20 | Resolve top 3 bugs: storage robustness, text overflow, and rapid double taps | `81dffed` | Complete |
| 21 | Add progress utility tests | `aaf7334` | Complete |
| 22 | Integrate app state, persistence, and final end-to-end flow | `83d877b` | Complete |
| 23 | Add README and prompt usage report | `e0a552a` | Complete |
| 24 | Add Android scaffolding, verify release APK build, and document Android setup and Git push | `0dafd7f` | Complete |
| 25 | Add phone usability polish, mobile viewport tests, and GitHub Actions APK build and release delivery | `9edd914` | Complete |

## Verification evidence

- **Commit history:** `git log --oneline` shows 22 implementation commits from `81660b4` through `83d877b` (one per prompt for Prompts 1 to 22), documentation commit `e0a552a` for Prompt 23, the Android/docs commit `0dafd7f` for Prompt 24, and phone usability/CI commit `9edd914` for Prompt 25.
- **Static analysis:** `flutter analyze` completed with `No issues found!` after Prompt 22, after adding the Android platform files in Prompt 24, and after the Prompt 25 mobile layout and workflow changes.
- **Automated tests:** `flutter test` passed all 54 tests across 13 test files after Prompt 22 and Prompt 24. After Prompt 25, all 57 tests across 14 test files passed, including the new `drillora_app/test/mobile_layout_test.dart`.
- **Prompt 23 scope:** Documentation only; no runtime Dart code or test behavior was changed.
- **Prompt 24 build verification:** `flutter build apk --release` succeeded with Android SDK at `D:\Android\Sdk`, JDK 17.0.21.1, NDK 28.2.13676358, CMake 3.22.1, and Platform 36. The generated artifact was `build/app/outputs/flutter-apk/app-release.apk` (about 47 MB; release template uses debug signing). Android toolchain setup and Git push instructions were added to `drillora_app/README.md`.
- **Prompt 25 mobile usability:** The welcome screen now scrolls safely on short displays, status and category filters use compact horizontal scroll strips so drill cards stay visible on phones, `pubspec.yaml` is version `1.0.0+1`, and `pubspec.lock` is committed for reproducible builds. New tests verify the welcome scroll at 320x360, horizontal filter scrolling at 360x640, and core screens at 360x640 with 1.3x text scaling.
- **Prompt 25 GitHub Actions APK delivery:** Workflow `.github/workflows/build-apk.yml` uses JDK 17 and Flutter 3.50.3, runs dependency install, analyze, test, and release APK build, then uploads the `drillora-release-apk` artifact and publishes version tags as GitHub Releases. The master push run <https://github.com/anisha25bscit-rgb/drillora/actions/runs/51001019446> succeeded and produced artifact `drillora-release-apk` (23,267,119 bytes, 90-day retention). Tag `v1.0.0` run <https://github.com/anisha25bscit-rgb/drillora/actions/runs/51002455474> succeeded and created release <https://github.com/anisha25bscit-rgb/drillora/releases/tag/v1.0.0> with asset `drillora-v1.0.0.apk` (49,154,315 bytes) at <https://github.com/anisha25bscit-rgb/drillora/releases/download/v1.0.0/drillora-v1.0.0.apk>.

## Quota evidence note

All prompts 1 to 25 were completed in sequence without being skipped or interrupted by a quota limit. This repository does not contain an exported AI-provider quota dashboard, token ledger, or billing record, so no external usage telemetry is reproduced or fabricated here. The evidence of completion is the repository itself: the sequential one-commit-per-prompt history for Prompts 1 to 22 (`81660b4` through `83d877b`), commits `e0a552a`, `0dafd7f`, and `9edd914` for documentation, Android/build support, and GitHub Actions APK delivery, the verified final state of a clean analyzer run with all 57 tests passing across 14 test files, the successful release APK build recorded above, and the successful GitHub Actions APK build and v1.0.0 release. If an instructor or reviewer requires provider-side quota screenshots, those should be attached separately from the AI tool's account dashboard.
