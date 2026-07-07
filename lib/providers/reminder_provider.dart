import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/medicine_reminder.dart';
import '../services/database_helper.dart';
import '../services/notification_service.dart';
import 'auth_provider.dart';

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper();
});

// Optional FutureProvider – can be kept for other use cases
final reminderListProvider = FutureProvider<List<MedicineReminder>>((ref) async {
  final user = ref.watch(authStateProvider);
  if (user == null) return [];
  final db = ref.watch(databaseHelperProvider);
  return await db.getRemindersForUser(user.id);
});

// Main provider for reading and writing reminders
final reminderNotifierProvider = StateNotifierProvider<ReminderNotifier, List<MedicineReminder>>((ref) {
  return ReminderNotifier(ref);
});

class ReminderNotifier extends StateNotifier<List<MedicineReminder>> {
  final Ref ref;

  ReminderNotifier(this.ref) : super([]) {
    _loadReminders(); // auto-load on creation
  }

  Future<void> _loadReminders() async {
    final user = ref.read(authStateProvider);
    if (user == null) {
      state = [];
      return;
    }
    final db = ref.read(databaseHelperProvider);
    state = await db.getRemindersForUser(user.id);
  }

  Future<void> addReminder(MedicineReminder reminder) async {
    final db = ref.read(databaseHelperProvider);
    await db.insertReminder(reminder);
    await _loadReminders(); // refresh the list
    await NotificationService.scheduleReminder(reminder);
  }

  Future<void> deleteReminder(String id) async {
    final user = ref.read(authStateProvider);
    if (user == null) return;
    final db = ref.read(databaseHelperProvider);
    final reminder = state.firstWhere((r) => r.id == id);
    await NotificationService.cancelReminder(reminder);
    await db.deleteReminder(id);
    await _loadReminders();
  }

  Future<void> toggleActive(String id) async {
    final user = ref.read(authStateProvider);
    if (user == null) return;
    final db = ref.read(databaseHelperProvider);
    final reminder = state.firstWhere((r) => r.id == id);
    final updated = reminder.copyWith(active: !reminder.active);
    await db.updateReminder(updated);
    await _loadReminders();
    if (updated.active) {
      await NotificationService.scheduleReminder(updated);
    } else {
      await NotificationService.cancelReminder(reminder);
    }
  }

  // Manual refresh (optional)
  Future<void> refresh() async {
    await _loadReminders();
  }
}