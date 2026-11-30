import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

/// Everything MINI HELPER remembers on the phone.
class Storage {
  static const defaultReminders = [1440, 180, 60]; // minutes before due

  static Future<SharedPreferences> get _p async {
    final p = await SharedPreferences.getInstance();
    await p.reload(); // background isolate may have written newer data
    return p;
  }

  static Future<String> icalUrl() async => (await _p).getString('ical') ?? '';
  static Future<void> setIcalUrl(String v) async =>
      (await _p).setString('ical', v.trim());

  static Future<Set<String>> doneIds() async =>
      ((await _p).getStringList('done') ?? []).toSet();

  static Future<void> setDone(String id, bool done) async {
    final p = await _p;
    final s = (p.getStringList('done') ?? []).toSet();
    done ? s.add(id) : s.remove(id);
    await p.setStringList('done', s.toList());
  }

  static Future<List<int>> reminders() async {
    final l = (await _p).getStringList('reminders');
    return l == null ? defaultReminders : l.map(int.parse).toList();
  }

  static Future<void> setReminders(List<int> mins) async =>
      (await _p).setStringList('reminders', mins.map((e) => '$e').toList());

  static Future<List<Task>> cachedTasks() async {
    final raw = (await _p).getString('tasks');
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Task.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> cacheTasks(List<Task> t) async => (await _p)
      .setString('tasks', jsonEncode(t.map((e) => e.toJson()).toList()));

  static Future<DateTime?> lastSync() async {
    final s = (await _p).getString('lastSync');
    return s == null ? null : DateTime.parse(s);
  }

  static Future<void> setLastSync(DateTime d) async =>
      (await _p).setString('lastSync', d.toIso8601String());
}
