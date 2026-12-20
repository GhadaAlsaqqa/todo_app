import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/models/task.dart';
import '../../domain/logic/notification_scheduler.dart';

class NotificationService implements NotificationScheduler {
  final FlutterLocalNotificationsPlugin plugin;

  bool _initialized = false;

  NotificationService(this.plugin);

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    final timeZone =
        await FlutterTimezone.getLocalTimezone();

    tz.setLocalLocation(tz.getLocation(timeZone));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      ),
    );

    await plugin.initialize(settings);

    _initialized = true;
  }

  @override
  Future<String?> schedule(Task task) async {
    await initialize();

    final android = plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (android == null) {
      throw StateError('Android notifications unavailable');
    }

    final enabled = await android.areNotificationsEnabled();

    if (enabled == false) {
      final granted =
          await android.requestNotificationsPermission();

      if (granted != true) {
        throw StateError('Notification permission denied');
      }
    }

    var exact =
        await android.canScheduleExactNotifications() ?? false;

    if (!exact) {
      await android.requestExactAlarmsPermission();

      exact =
          await android.canScheduleExactNotifications() ?? false;
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'task_reminders',
        'Task Reminders',
        channelDescription: 'Reminders for scheduled tasks',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await plugin.zonedSchedule(
      task.id,
      task.title,
      task.description?.isNotEmpty == true
          ? task.description
          : 'It is time for your task!',
      tz.TZDateTime.from(task.scheduledAt, tz.local),
      details,
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );

    return exact
        ? null
        : 'Reminder scheduled, but it may be delayed.';
  }

  @override
  Future<void> cancel(int id) async {
    await initialize();
    await plugin.cancel(id);
  }
}
