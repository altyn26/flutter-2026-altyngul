# users_api

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Quality checklist

```
$ flutter analyze
Analyzing users_api...
No issues found! (ran in 3.5s)
$ dart format .
Formatted 37 files (0 changed) in 0.28 seconds.
$ flutter test
00:02 +10: All tests passed!
$ tool/check_layers.sh
(nothing)
```


## How to run

```bash
# 1. defaults: local env, public host
flutter run

# 2. no network: two fake users, nothing leaves the phone
flutter run --dart-define=USE_FAKES=true

# 3. local environment from a file
flutter run --dart-define-from-file=env/local.json

# 4. production release APK
flutter build apk --release --dart-define-from-file=env/prod.json
```

## Pre-release checklist — v1.0.1 (2)

### Identity and version
- [x] applicationId / bundle id is final, reverse-domain — `kz.altyngul.users` (build.gradle.kts)
- [x] version: name bumped if users should notice; +N bumped always — `1.0.0+1` → `1.0.1+2`
- [x] app name and icon are yours, not "lab2" and the Flutter logo — `Users`, screenshot_icon.png
- [x] splash configured for Android 12+ — `flutter_native_splash` with `android_12` block

### Code and config
- [x] flutter analyze: 0; dart format: clean; flutter test: green — see Quality checklist above
- [x] no print(); logs gated by kDebugMode — `git grep -n "print(" -- lib/` prints nothing
- [x] no secrets in code or repo; env file gitignored — `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints nothing
- [x] permissions: only what you use; iOS usage strings written — INTERNET, CAMERA; `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`
- [x] https only; timeout on every request — `Uri.https` + 10 s timeout in `ApiClient`

### Build and test
- [x] release build with the production --dart-define — `--dart-define-from-file=env/prod.json`; About shows `prod`
- [x] --obfuscate + --split-debug-info; symbols archived with the build — `releases/1.0.1+2/symbols/`
- [ ] installed from the APK on a real phone, on mobile data — PENDING
- [x] first launch, offline launch, a denied permission, rotate — checked on the release APK installed from the file
- [x] About shows the right version and host — screenshot_about_release_emulator.png