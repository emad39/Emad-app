import 'package:hive_flutter/hive_flutter.dart';
import '../models/reminder.dart';
import '../models/reminder_adapter.dart';

/// Handles all local persistence for reminders using Hive.
///
/// Hive is a fast, pure-Dart, offline key-value database — no native
/// dependencies, no internet required. This service is the single
/// source of truth for reading/writing reminders to disk.
class StorageService {
  static const String _boxName = 'remindersBox';

  StorageService._internal();
  static final StorageService instance = StorageService._internal();

  late Box<Reminder> _box;

  /// Must be called once, before runApp(), from main().
  Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ReminderAdapter());
    }

    _box = await Hive.openBox<Reminder>(_boxName);
  }

  /// Returns all reminders, soonest first.
  List<Reminder> getAllReminders() {
    final reminders = _box.values.toList();
    reminders.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return reminders;
  }

  Future<void> addReminder(Reminder reminder) async {
    await _box.put(reminder.id, reminder);
  }

  Future<void> updateReminder(Reminder reminder) async {
    await _box.put(reminder.id, reminder);
  }

  Future<void> deleteReminder(String id) async {
    await _box.delete(id);
  }

  Reminder? getReminder(String id) => _box.get(id);
}
