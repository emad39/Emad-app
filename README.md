# Simple Reminder

An offline-first Flutter reminder app with Material 3 design and exact,
high-priority local notifications (Android).

## Features

- Large text field to write any reminder
- Native date & time picker
- "Save Reminder" button with a confirmation snackbar
- 100% offline storage using **Hive**
- Exact local notifications via **flutter_local_notifications** + **timezone**
  - Title: `Reminder`, body: your reminder text
  - Default notification sound + vibration, high priority
  - Tapping the notification opens the app
  - Notifications survive app close **and** device reboot
- Full reminder list with **Edit** and **Delete** (swipe-to-delete too)
- Dark mode toggle, Material 3, smooth animations

## Project structure

```
lib/
  main.dart                        # App entry point, wires services + theme
  models/
    reminder.dart                  # Reminder data model
    reminder_adapter.dart          # Hand-written Hive TypeAdapter
  services/
    storage_service.dart           # Hive CRUD wrapper
    notification_service.dart      # Scheduling, permissions, channel setup
  screens/
    home_screen.dart               # Add form + reminder list
    add_edit_reminder_screen.dart  # Edit screen
  widgets/
    reminder_form.dart             # Shared text field + date/time + save
    reminder_card.dart             # List item with edit/delete
  theme/
    app_theme.dart                 # Material 3 light/dark theme + toggler
android/
  app/src/main/AndroidManifest.xml # Permissions + notification receivers
  app/build.gradle                 # minSdk 23, desugaring for notifications
```

## Prerequisites

- Flutter SDK (latest stable — 3.22+): https://docs.flutter.dev/get-started/install
- Android Studio or VS Code with the Flutter/Dart extensions
- An Android device or emulator running **Android 8.0 (API 26)** or higher
  (minSdk is set to 23, but exact-alarm behavior is best on 26+)

## Step-by-step: run the app

1. **Unzip the project** and open the `simple_reminder` folder in your
   editor (Android Studio / VS Code).

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Add your own app icon (optional).** The project references
   `@mipmap/ic_launcher`. If you don't add custom icons, generate the
   default Flutter ones with:

   ```bash
   flutter create . --platforms=android
   ```

   (Safe to run — it only regenerates the platform scaffolding/icons
   that are missing, it will not overwrite your `lib/` code.)

4. **Connect a device or start an emulator**, then run:

   ```bash
   flutter run
   ```

5. **Grant permissions when prompted** on first launch:
   - "Allow Simple Reminder to send notifications" → **Allow**
   - On some OEM devices/Android 12+, you may also be asked to allow
     "Alarms & reminders" (exact alarms) — enable it so reminders fire
     at the exact chosen time.

6. **Create a reminder**: type your text, tap the date field to pick a
   date & time, then tap **Save Reminder**. You'll see a confirmation
   snackbar and the reminder will appear in the list below.

7. **Test it**: set a reminder ~1 minute in the future, then either
   leave the app open, background it, or fully close it — the
   notification will still appear in the status bar at the scheduled
   time, with sound + vibration, titled "Reminder".

8. **Build a release APK** when you're ready to install it directly:

   ```bash
   flutter build apk --release
   ```

   The APK will be at `build/app/outputs/flutter-apk/app-release.apk`.

## Notes on notification reliability

- The app uses `AndroidScheduleMode.exactAllowWhileIdle`, which asks
  Android to fire the notification at the exact time even while the
  device is in Doze/idle mode.
- `ScheduledNotificationBootReceiver` is registered in the manifest so
  previously-scheduled notifications are re-armed after the phone
  reboots.
- Some manufacturers (Xiaomi, Huawei, Oppo, etc.) apply aggressive
  battery optimization that can delay alarms — if reminders feel late
  on such a device, ask the user to disable battery optimization for
  this app in system settings.

## Customizing

- **App name / package id**: currently `com.example.simple_reminder`.
  To change it, update `applicationId` in `android/app/build.gradle`,
  the Kotlin package folder path, and `android:label` in
  `AndroidManifest.xml`.
- **Theme color**: change `_seedColor` in `lib/theme/app_theme.dart`.
- **Notification channel name/description**: edit the `_channel`
  constant in `lib/services/notification_service.dart`.
