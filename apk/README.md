# apk/

Release APKs are copied here after a local build. Binary artifacts are ignored by Git; only this README is tracked. Keep built files for local testing or manual distribution.

## Android SDK prerequisites

- Flutter SDK (Dart `^3.14.3`)
- JDK 17
- Android SDK with accepted licenses and these packages:
  - `platform-tools`
  - `platforms;android-37.0`
  - `build-tools;36.0.0`
  - `ndk;28.2.13676358`

### Minimal command-line tools setup (if the Android SDK is missing)

1. Download the Android command-line tools and extract them to `<sdk>\cmdline-tools\latest` (the `latest` folder must contain `bin`, `lib`, and `source.properties`).
2. Install the required packages and point Flutter at the SDK:

```powershell
$sdk = "D:\Android\Sdk"  # replace with your SDK path
& "$sdk\cmdline-tools\latest\bin\sdkmanager.bat" "platform-tools" "platforms;android-37.0" "build-tools;36.0.0" "ndk;28.2.13676358"
flutter config --android-sdk "$sdk"
flutter doctor --android-licenses
flutter doctor
```

On macOS/Linux use `sdkmanager` instead of `sdkmanager.bat`. If Gradle reports missing licenses, run `flutter doctor --android-licenses` and accept them.

## Build and copy the APK

From the repository root:

```powershell
cd drillora_app
flutter pub get
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\Drillora-1.0.0.apk
```

The release build is written to `drillora_app\build\app\outputs\flutter-apk\app-release.apk` (about 32 MB) and copied to `apk\Drillora-1.0.0.apk`. Release builds currently use the Flutter debug signing config; configure a production keystore before publishing to a store.

## Install on a device

From the repository root with a connected device:

```powershell
adb install -r apk\Drillora-1.0.0.apk
```

Alternatively, run `flutter install` from `drillora_app/`.

## Git push instructions

Only commit source and documentation changes. Do not commit `drillora_app/android/local.properties` or generated `.apk`/`.aab` files.

This repository uses the commit progression workflow: create the primary commit, prepend the paired `docs(changelog): record progression for <hash>` commit, then push both commits. From the repository root:

```powershell
git status
git diff --check
git add <files>
git commit -m "<message>"
git push -u origin HEAD
git log --oneline -3
git status
```

If `git push` fails with `403` / permission denied, authenticate with a GitHub account that has write access to the `origin` repository or ask a maintainer to grant access. Never force-push.
