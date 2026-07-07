import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import '../providers/reminder_provider.dart';
import '../models/medicine_reminder.dart';

class ReminderListScreen extends ConsumerWidget {
  const ReminderListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ✅ Use the StateNotifierProvider directly
    final reminders = ref.watch(reminderNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Medicine Reminders'.tr()),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/add-reminder'),
          ),
        ],
      ),
      body: reminders.isEmpty
          ? Center(child: Text('No reminders set'.tr()))
          : ListView.builder(
        itemCount: reminders.length,
        itemBuilder: (context, index) {
          final reminder = reminders[index];
          return _ReminderTile(
            reminder: reminder,
            onToggle: () {
              // ✅ Use reminderNotifierProvider.notifier
              ref.read(reminderNotifierProvider.notifier).toggleActive(reminder.id);
            },
            onDelete: () {
              ref.read(reminderNotifierProvider.notifier).deleteReminder(reminder.id);
            },
          );
        },
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  final MedicineReminder reminder;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _ReminderTile({required this.reminder, required this.onToggle, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final time = '${reminder.hour.toString().padLeft(2, '0')}:${reminder.minute.toString().padLeft(2, '0')}';
    final days = reminder.daysOfWeek.map((d) => ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'][d-1]).join(' ');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: Icon(
          reminder.active ? Icons.notifications_active : Icons.notifications_off,
          color: reminder.active ? Colors.green : Colors.grey,
        ),
        title: Text(reminder.medicineName),
        subtitle: Text('$time  $days  ${reminder.dosage}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(reminder.active ? Icons.pause : Icons.play_arrow),
              onPressed: onToggle,
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}