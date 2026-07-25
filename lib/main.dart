import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

/// Global navigator key so the notification-tap handler can navigate
/// to the Home screen even if it fires while the app is backgrounded.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  // Required before calling any plugin code (Hive, notifications) pre-runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Local, offline storage.
  await StorageService.instance.init();

  // 2. Local notifications (timezone db, channel, permissions).
  await NotificationService.instance.init(
    onNotificationTap: (payload) {
      // Tapping the notification simply brings the app to the Home
      // screen (it's already the root, so this is mostly a no-op hook
      // kept here for clarity / future deep-linking to a specific
      // reminder using `payload`, which holds the reminder's id).
      navigatorKey.currentState?.popUntil((route) => route.isFirst);
    },
  );

  runApp(SimpleReminderApp());
}

class SimpleReminderApp extends StatelessWidget {
  SimpleReminderApp({super.key});

  final ThemeController _themeController = ThemeController();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: _themeController,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Simple Reminder',
          debugShowCheckedModeBanner: false,
          navigatorKey: navigatorKey,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          home: HomeScreen(themeController: _themeController),
        );
      },
    );
  }
}
