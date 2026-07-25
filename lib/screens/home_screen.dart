import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/reminder.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/reminder_card.dart';
import '../widgets/reminder_form.dart';
import 'add_edit_reminder_screen.dart';

/// The app's single main screen: an "add reminder" form at the top and
/// the live list of saved reminders below it, with pull-to-refresh-free
/// instant updates since everything is local (Hive).
class HomeScreen extends StatefulWidget {
  final ThemeController themeController;

  const HomeScreen({super.key, required this.themeController});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storage = StorageService.instance;
  final NotificationService _notifications = NotificationService.instance;
  final Uuid _uuid = const Uuid();

  late List<Reminder> _reminders;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _reminders = _storage.getAllReminders();
    });
  }

  Future<void> _saveNewReminder(String text, DateTime dateTime) async {
    final reminder = Reminder(id: _uuid.v4(), text: text, dateTime: dateTime);

    await _storage.addReminder(reminder);
    await _notifications.scheduleNotification(reminder);

    _refresh();

    if (!mounted) return;
    // 7. Confirmation message after saving.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: const Text('Reminder saved ✅'),
        action: SnackBarAction(label: 'OK', onPressed: () {}),
      ),
    );
  }

  Future<void> _editReminder(Reminder reminder) async {
    final updated = await Navigator.of(context).push<Reminder>(
      MaterialPageRoute(
        builder: (_) => AddEditReminderScreen(reminder: reminder),
      ),
    );

    if (updated != null) {
      await _storage.updateReminder(updated);
      await _notifications.rescheduleNotification(updated);
      _refresh();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reminder updated ✅')),
      );
    }
  }

  Future<void> _deleteReminder(Reminder reminder) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete reminder?'),
        content: Text('"${reminder.text}" will be removed permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _notifications.cancelNotification(reminder);
      await _storage.deleteReminder(reminder.id);
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple Reminder'),
        actions: [
          ValueListenableBuilder<ThemeMode>(
            valueListenable: widget.themeController,
            builder: (context, mode, _) => IconButton(
              tooltip: 'Toggle dark mode',
              icon: Icon(
                mode == ThemeMode.dark
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
              ),
              onPressed: widget.themeController.toggle,
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // ---- Add-reminder form ----
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ReminderForm(onSave: _saveNewReminder),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'Your Reminders',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // ---- Reminder list ----
          if (_reminders.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyState(theme: theme),
            )
          else
            SliverList.builder(
              itemCount: _reminders.length,
              itemBuilder: (context, index) {
                final reminder = _reminders[index];
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: ReminderCard(
                    key: ValueKey(reminder.id),
                    reminder: reminder,
                    onEdit: () => _editReminder(reminder),
                    onDelete: () => _deleteReminder(reminder),
                  ),
                );
              },
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final ThemeData theme;
  const _EmptyState({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_none_rounded,
                size: 64, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text(
              'No reminders yet.\nAdd one above to get started!',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
          ],
        ),
      ),
    );
  }
}
