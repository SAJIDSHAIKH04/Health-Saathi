import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import '../models/medicine_reminder.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tzdata.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _plugin.initialize(initSettings);
  }

  static Future<void> scheduleReminder(MedicineReminder reminder) async {
    final scheduledTime = _nextScheduleTime(
      hour: reminder.hour,
      minute: reminder.minute,
      daysOfWeek: reminder.daysOfWeek,
    );
    if (scheduledTime == null) return;

    const androidDetails = AndroidNotificationDetails(
      'medicine_reminder_channel',
      'Medicine Reminders',
      channelDescription: 'Reminders to take your medicines',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    await _plugin.zonedSchedule(
      reminder.id.hashCode,
      'Time to take ${reminder.medicineName}',
      '${reminder.dosage} – ${reminder.note ?? ''}',
      scheduledTime,
      details,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      androidAllowWhileIdle: true,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancelReminder(MedicineReminder reminder) async {
    await _plugin.cancel(reminder.id.hashCode);
  }

  static tz.TZDateTime? _nextScheduleTime({
    required int hour,
    required int minute,
    required List<int> daysOfWeek,
  }) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    // If time passed today, find next matching weekday
    if (scheduled.isBefore(now)) {
      for (int daysForward = 1; daysForward <= 7; daysForward++) {
        final candidate = scheduled.add(Duration(days: daysForward));
        if (daysOfWeek.contains(candidate.weekday)) {
          scheduled = candidate;
          break;
        }
      }
    } else {
      if (!daysOfWeek.contains(scheduled.weekday)) {
        for (int daysForward = 1; daysForward <= 7; daysForward++) {
          final candidate = scheduled.add(Duration(days: daysForward));
          if (daysOfWeek.contains(candidate.weekday)) {
            scheduled = candidate;
            break;
          }
        }
      }
    }
    return scheduled;
  }
}