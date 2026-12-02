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