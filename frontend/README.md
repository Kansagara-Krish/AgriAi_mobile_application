# AgriAI Flutter frontend

The Flutter client provides AgriAI's farmer dashboard, leaf diagnosis, soil assessment, advisory tools, history, and Farm Planner.

## Run the app

From this directory:

```powershell
flutter pub get
flutter gen-l10n
flutter run
```

For a browser preview, run `flutter run -d chrome --web-port=8080`.

## Farm Planner reminders

Farmers can save field-check, pest-check, irrigation, and custom reminders with a crop label and due date/time. Reminders are stored on the current device and remain available even when location access is denied. The app asks for Android notification permission when a notification is first requested. If permission is enabled, Android can show a reminder while AgriAI is closed and restore its scheduled alerts after a device restart.

Notification text follows the selected English, Gujarati, or Hindi language when scheduled. Alerts use Android's configured notification sound and vibration. Delivery is battery-aware and may be delayed by Android battery saver or device-specific background restrictions. Reminders are local to the device and do not sync to another phone. Live weather alerts while the app is closed are not part of this release.

## Build a release APK

```powershell
flutter pub get
flutter gen-l10n
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.
