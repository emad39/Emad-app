import 'package:hive/hive.dart';

/// Core data model representing a single reminder.
///
/// Extends [HiveObject] so each instance automatically gets `save()`
/// and `delete()` helpers once it has been added to a Hive box.
class Reminder extends HiveObject {
  /// Unique identifier. Also used as the local-notification id source
  /// (hashed down to a 32-bit int) so we can cancel/update the exact
  /// notification tied to this reminder.
  String id;

  /// The reminder text written by the user, e.g. "Drink water."
  String text;

  /// The exact date & time the reminder should fire.
  DateTime dateTime;

  /// Whether the scheduled notification has already fired.
  /// Kept mainly so the UI can (optionally) show a "past" state.
  bool isNotified;

  Reminder({
    required this.id,
    required this.text,
    required this.dateTime,
    this.isNotified = false,
  });

  /// Returns a stable 32-bit integer derived from [id].
  /// flutter_local_notifications requires an `int` notification id,
  /// while Hive/UUID keys are strings — this bridges the two.
  int get notificationId => id.hashCode & 0x7FFFFFFF;

  /// True if the reminder's date/time is already in the past.
  bool get isPast => dateTime.isBefore(DateTime.now());

  Reminder copyWith({
    String? text,
    DateTime? dateTime,
    bool? isNotified,
  }) {
    return Reminder(
      id: id,
      text: text ?? this.text,
      dateTime: dateTime ?? this.dateTime,
      isNotified: isNotified ?? this.isNotified,
    );
  }
}
