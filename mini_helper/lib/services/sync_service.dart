import '../models/task.dart';
import 'classroom_service.dart';
import 'moodle_ical.dart';
import 'notification_service.dart';
import 'storage.dart';

class SyncResult {
  final List<Task> tasks;
  final List<String> errors;
  SyncResult(this.tasks, this.errors);
}

class SyncService {
  /// Pulls both sources, merges, saves, and reschedules reminders.
  /// If a source fails (no internet, etc.) its last known tasks are kept.
  static Future<SyncResult> sync() async {
    final cached = await Storage.cachedTasks();
    final errors = <String>[];
    final all = <Task>[];

    try {
      all.addAll(await ClassroomService.fetchTasks());
    } catch (e) {
      errors.add('Google Classroom: $e');
      all.addAll(cached.where((t) => t.source == TaskSource.classroom));
    }

    final url = await Storage.icalUrl();
    if (url.isNotEmpty) {
      try {
        all.addAll(await MoodleIcal.fetch(url));
      } catch (e) {
        errors.add('Moodle: $e');
        all.addAll(cached.where((t) => t.source == TaskSource.moodle));
      }
    }

    final done = await Storage.doneIds();
    final cutoff = DateTime.now().subtract(const Duration(days: 3));
    final tasks = all
        .where((t) => t.due.isAfter(cutoff))
        .map((t) => t.copyWith(done: done.contains(t.id)))
        .toList()
      ..sort((a, b) => a.due.compareTo(b.due));

    await Storage.cacheTasks(tasks);
    await Storage.setLastSync(DateTime.now());
    await NotificationService.rescheduleAll(tasks, await Storage.reminders());
    return SyncResult(tasks, errors);
  }

  /// Quick path after ticking a task: no network, just redo reminders.
  static Future<void> reschedule(List<Task> tasks) async =>
      NotificationService.rescheduleAll(tasks, await Storage.reminders());
}
