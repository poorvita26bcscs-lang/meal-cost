# MealCost

MealCost is an offline Flutter app for estimating the cost of a recipe and each
serving. Add ingredients and their recipe-use costs, set servings, then include
optional extras and tax for a complete breakdown. Save calculations locally,
review or delete them from History, and use the built-in guide for costing tips.

## Run

```powershell
flutter pub get
flutter run -d chrome
```

For Android, run `flutter run` with an emulator or device connected. Build an
Android release with `flutter build apk --release`.

## Verify

```powershell
flutter analyze
flutter test
```

Saved meal history is stored on the device using shared preferences; the app
does not require an account or network connection.
