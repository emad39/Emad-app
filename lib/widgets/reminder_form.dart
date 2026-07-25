import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Shared form used by both the "add" section on the Home screen and the
/// "edit" screen. Encapsulates the big text field, date & time pickers,
/// and the Save button so the logic lives in exactly one place.
class ReminderForm extends StatefulWidget {
  final String initialText;
  final DateTime? initialDateTime;
  final String saveButtonLabel;
  final void Function(String text, DateTime dateTime) onSave;

  const ReminderForm({
    super.key,
    this.initialText = '',
    this.initialDateTime,
    this.saveButtonLabel = 'Save Reminder',
    required this.onSave,
  });

  @override
  State<ReminderForm> createState() => _ReminderFormState();
}

class _ReminderFormState extends State<ReminderForm> {
  late final TextEditingController _controller;
  DateTime? _selectedDateTime;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
    _selectedDateTime = widget.initialDateTime;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final initialDate = _selectedDateTime ?? now.add(const Duration(minutes: 5));

    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: initialDate.isBefore(now) ? now : initialDate,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );
    if (date == null || !mounted) return;

    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );
    if (time == null) return;

    setState(() {
      _selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _handleSave() {
    final text = _controller.text.trim();

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a reminder first.')),
      );
      return;
    }
    if (_selectedDateTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose a date & time.')),
      );
      return;
    }
    if (_selectedDateTime!.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose a time in the future.')),
      );
      return;
    }

    widget.onSave(text, _selectedDateTime!);

    // Clear the form after a successful add (edit screens pop, so this
    // only visibly matters on the Home screen's inline "add" form).
    _controller.clear();
    setState(() => _selectedDateTime = null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String dateLabel = _selectedDateTime == null
        ? 'Choose date & time'
        : DateFormat('EEE, MMM d, yyyy • h:mm a').format(_selectedDateTime!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Large text field for the reminder text.
        TextField(
          controller: _controller,
          maxLines: 3,
          minLines: 2,
          textCapitalization: TextCapitalization.sentences,
          style: theme.textTheme.titleMedium,
          decoration: const InputDecoration(
            hintText: 'e.g. "Drink water." or "Study HTML."',
            prefixIcon: Padding(
              padding: EdgeInsets.only(bottom: 40),
              child: Icon(Icons.edit_note_rounded),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // 2. Date & time picker trigger.
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: _pickDateTime,
          child: InputDecorator(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.event_outlined),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    dateLabel,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: _selectedDateTime == null
                          ? theme.colorScheme.outline
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 3. Save button.
        ElevatedButton.icon(
          onPressed: _handleSave,
          icon: const Icon(Icons.alarm_add_rounded),
          label: Text(widget.saveButtonLabel),
        ),
      ],
    );
  }
}
