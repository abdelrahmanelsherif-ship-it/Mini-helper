import 'dart:convert';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import '../models/task.dart';

class ClassroomService {
  static final _gsi = GoogleSignIn(scopes: const [
    'https://www.googleapis.com/auth/classroom.courses.readonly',
    'https://www.googleapis.com/auth/classroom.coursework.me.readonly',
  ]);

  static Future<GoogleSignInAccount?> signIn() => _gsi.signIn();
  static Future<void> signOut() => _gsi.signOut();

  /// Works in the background too, once the user has signed in once.
  static Future<GoogleSignInAccount?> current() async =>
      _gsi.currentUser ?? await _gsi.signInSilently();

  static const _base = 'https://classroom.googleapis.com/v1';

  /// Returns pending assignments that have a due date.
  /// Returns an empty list if the user is not signed in.
  static Future<List<Task>> fetchTasks() async {
    final acc = await current();
    if (acc == null) return [];
    final headers = await acc.authHeaders;

    Future<Map<String, dynamic>> get(String path) async {
      final r = await http
          .get(Uri.parse('$_base$path'), headers: headers)
          .timeout(const Duration(seconds: 25));
      if (r.statusCode != 200) {
        throw Exception('Classroom API ${r.statusCode}');
      }
      return jsonDecode(r.body) as Map<String, dynamic>;
    }

    final courses =
        ((await get('/courses?courseStates=ACTIVE&studentId=me'))['courses']
                as List?) ??
            [];
    final out = <Task>[];

    for (final c in courses) {
      final cid = c['id'] as String;
      final cname = (c['name'] as String?) ?? 'Classroom';

      final work =
          ((await get('/courses/$cid/courseWork?pageSize=100'))['courseWork']
                  as List?) ??
              [];
      final subs = ((await get(
                  '/courses/$cid/courseWork/-/studentSubmissions?userId=me&pageSize=100'))[
              'studentSubmissions'] as List?) ??
          [];
      final stateById = {
        for (final s in subs) s['courseWorkId'] as String: s['state'] as String
      };

      for (final w in work) {
        final d = w['dueDate'] as Map<String, dynamic>?;
        if (d == null) continue; // no deadline, nothing to remind about
        final t = (w['dueTime'] as Map<String, dynamic>?) ?? {};
        final due = DateTime.utc(
          d['year'] as int,
          d['month'] as int,
          d['day'] as int,
          (t['hours'] as int?) ?? 23,
          (t['minutes'] as int?) ?? 59,
        ).toLocal();

        final state = stateById[w['id']] ?? 'NEW';
        if (state == 'TURNED_IN' || state == 'RETURNED') continue;

        out.add(Task(
          id: 'classroom:$cid:${w['id']}',
          source: TaskSource.classroom,
          title: (w['title'] as String?) ?? 'Untitled',
          course: cname,
          due: due,
        ));
      }
    }
    return out;
  }
}
