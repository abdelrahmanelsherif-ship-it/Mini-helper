import 'package:http/http.dart' as http;
import '../models/task.dart';

/// Reads Moodle's "Export calendar" private link (an .ics feed).
/// Moodle: Calendar > Import or export calendars > Export calendar >
/// "Upcoming events" (or "Recent and next 60 days") > Get calendar URL.
class MoodleIcal {
  static Future<List<Task>> fetch(String url) async {
    final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 25));
    if (res.statusCode != 200) {
      throw Exception('Moodle calendar link returned ${res.statusCode}');
    }
    return parse(res.body);
  }

  static List<Task> parse(String ics) {
    // Unfold wrapped lines (continuations start with a space or tab).
    final text = ics.replaceAll('\r\n', '\n').replaceAll(RegExp(r'\n[ \t]'), '');
    final tasks = <Task>[];
    final blocks = text.split('BEGIN:VEVENT').skip(1);

    for (final b in blocks) {
      final body = b.split('END:VEVENT').first;
      final props = <String, String>{};
      for (final line in body.split('\n')) {
        final i = line.indexOf(':');
        if (i < 0) continue;
        final key = line.substring(0, i).split(';').first.toUpperCase();
        props.putIfAbsent(key, () => line.substring(i + 1));
      }
      final start = props['DTSTART'];
      final uid = props['UID'];
      if (start == null || uid == null) continue;
      final due = _parseDate(start);
      if (due == null) continue;

      tasks.add(Task(
        id: 'moodle:$uid',
        source: TaskSource.moodle,
        title: _unescape(props['SUMMARY'] ?? 'Untitled'),
        course: _unescape(props['CATEGORIES'] ?? 'Moodle'),
        due: due,
      ));
    }
    return tasks;
  }

  static DateTime? _parseDate(String v) {
    final m = RegExp(r'^(\d{4})(\d{2})(\d{2})(?:T(\d{2})(\d{2})(\d{2})(Z)?)?$')
        .firstMatch(v.trim());
    if (m == null) return null;
    final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
    final h = int.parse(m[4] ?? '23'), mi = int.parse(m[5] ?? '59');
    final s = int.parse(m[6] ?? '0');
    return m[7] == 'Z'
        ? DateTime.utc(y, mo, d, h, mi, s).toLocal()
        : DateTime(y, mo, d, h, mi, s);
  }

  static String _unescape(String s) => s
      .replaceAll(r'\n', ' ')
      .replaceAll(r'\,', ',')
      .replaceAll(r'\;', ';')
      .replaceAll(r'\\', r'\');
}
