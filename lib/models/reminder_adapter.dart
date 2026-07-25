import 'package:hive/hive.dart';
import 'reminder.dart';

/// Hand-written Hive [TypeAdapter] for [Reminder].
///
/// Written manually instead of via `build_runner`/`hive_generator` so the
/// project compiles immediately without a code-generation step. If you
/// later add more fields, bump nothing here — just add a new field index
/// below (never reuse or reorder existing indices, or old stored data
/// will be misread).
class ReminderAdapter extends TypeAdapter<Reminder> {
  @override
  final int typeId = 0;

  @override
  Reminder read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Reminder(
      id: fields[0] as String,
      text: fields[1] as String,
      dateTime: fields[2] as DateTime,
      isNotified: fields[3] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, Reminder obj) {
    writer
      ..writeByte(4) // number of fields
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.text)
      ..writeByte(2)
      ..write(obj.dateTime)
      ..writeByte(3)
      ..write(obj.isNotified);
  }
}
