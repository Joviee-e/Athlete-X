# VESIT - Athlete Tracker

This repository contains a Flutter app in `athlete_tracker/`.

## Prerequisites

- Flutter SDK (3.22+ recommended)
- Dart SDK (comes with Flutter)
- Android Studio or VS Code with Flutter extension
- An Android/iOS emulator or a physical device

## Run the app

```bash
cd athlete_tracker
flutter pub get
flutter run
```

## Run on a specific platform

```bash
cd athlete_tracker
flutter devices
flutter run -d <device_id>
```

Examples:

- `flutter run -d chrome` (Web)
- `flutter run -d windows` (Windows desktop)

## Run tests

```bash
cd athlete_tracker
flutter test
```

## Build release APK (Android)

```bash
cd athlete_tracker
flutter build apk --release
```

## Notes

- The app can stream mock data when a BLE device is not connected, so you can run and explore the UI without hardware.
- If setup fails, run `flutter doctor` and fix the reported issues.
