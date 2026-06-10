# posts_offline

A Flutter app focused on offline-capable post handling and synchronization.

## Overview

- Offline-first architecture using Hive local storage.
- State management with Flutter Riverpod.
- Network handling with Dio and Connectivity Plus.
- Background sync support using WorkManager.
- Clean project structure with separate core and feature modules.

## Getting Started

1. Install Flutter SDK: https://flutter.dev/docs/get-started/install
2. Open the project in your IDE.
3. Fetch dependencies:
   ```
   flutter pub get
   ```
4. Generate code for Hive and JSON serialization:
   ```
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

## Build Commands

- Run on a connected device or emulator:
  ```
  flutter run
  ```

- Build Android APK:
  ```
  flutter build apk
  ```

- Build for iOS:
  ```
  flutter build ios
  ```

- Run tests:
  ```
  flutter test
  ```

## Notes

- The app is configured for Android and iOS.
- Use `flutter clean` if you need to reset generated outputs and rebuild.
