import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../models/task.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'deadlines',
      'Deadlines',
      channelDescription: 'Reminders before an assignment is due',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  static Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    final name = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(name));
    await _plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ));
    _ready = true;
  }

  static Future<void> askPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> showTest() =>
      _plugin.show(0, 'MINI HELPER', 'Reminders are working.', _details);

  static String label(int minutes) => minutes >= 1440
      ? '${minutes ~/ 1440} day${minutes ~/ 1440 > 1 ? 's' : ''}'
      : minutes >= 60
          ? '${minutes ~/ 60} hour${minutes ~/ 60 > 1 ? 's' : ''}'
          : '$minutes minutes';

  /// Clears old reminders and schedules new ones for every open task.
  static Future<void> rescheduleAll(
      List<Task> tasks, List<int> reminderMinutes) async {
    await _plugin.cancelAll();
    final now = DateTime.now();
    for (final t in tasks) {
      if (t.done) continue;
      for (final m in reminderMinutes) {
        final at = t.due.subtract(Duration(minutes: m));
        if (at.isBefore(now)) continue;
        await _plugin.zonedSchedule(
          '${t.id}|$m'.hashCode & 0x7fffffff,
          t.title,
          '${t.course}: due in ${label(m)} (${DateFormat('EEE d MMM, HH:mm').format(t.due)})',
          tz.TZDateTime.from(at, tz.local),
          _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }
}
