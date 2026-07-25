import 'package:flutter/material.dart';
import '../models/reminder.dart';
import '../widgets/reminder_form.dart';

/// Full-screen editor for an existing [Reminder]. Reuses [ReminderForm]
/// so the field/validation logic isn't duplicated from the Home screen.
/// On save, pops back to Home with the updated Reminder object; Home is
/// responsible for persisting it and rescheduling the notification.
class AddEditReminderScreen extends StatelessWidget {
  final Reminder reminder;

  const AddEditReminderScreen({super.key, required this.reminder});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Reminder')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ReminderForm(
          initialText: reminder.text,
          initialDateTime: reminder.dateTime,
          saveButtonLabel: 'Update Reminder',
          onSave: (text, dateTime) {
            final updated = reminder.copyWith(text: text, dateTime: dateTime);
            Navigator.of(context).pop(updated);
          },
        ),
      ),
    );
  }
}
