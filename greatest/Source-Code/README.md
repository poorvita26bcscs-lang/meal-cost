# Meal Cost Calculator

A green-and-white Flutter app for calculating meal costs on Android and Chrome.
Enter ingredients with their price per selected unit and quantity used, edit or
remove entries, set servings, and include optional extra costs and tax. Results
show the total meal cost and cost per serving. Save calculations to local device
history; no server or Python backend is used.

## Run in VS Code

Open `Source-Code` as the Flutter project folder, then run:

```powershell
flutter pub get
flutter run -d chrome
```

For Android, select an emulator or connected device and run `flutter run`.

## Verify

```powershell
flutter analyze
flutter test
```

The only runtime package dependency is `shared_preferences`, used to keep saved
meal calculations on the device.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
