import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../services/notification_service.dart';
import '../services/storage.dart';
import '../services/sync_service.dart';
import 'settings_screen.dart';
import 'theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> _tasks = [];
  bool _loading = true;
  DateTime? _last;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    await NotificationService.askPermission();
    final done = await Storage.doneIds();
    final cached = await Storage.cachedTasks();
    _last = await Storage.lastSync();
    setState(() {
      _tasks = cached.map((t) => t.copyWith(done: done.contains(t.id))).toList();
      _loading = false;
    });
    await _refresh();
  }

  Future<void> _refresh() async {
    final r = await SyncService.sync();
    if (!mounted) return;
    setState(() {
      _tasks = r.tasks;
      _last = DateTime.now();
    });
    if (r.errors.isNotEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(r.errors.first)));
    }
  }

  Future<void> _toggle(Task t) async {
    await Storage.setDone(t.id, !t.done);
    setState(() {
      _tasks = _tasks
          .map((x) => x.id == t.id ? x.copyWith(done: !t.done) : x)
          .toList();
    });
    await SyncService.reschedule(_tasks);
  }

  Map<String, List<Task>> _groups() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final g = <String, List<Task>>{
      'Late': [], 'Today': [], 'Tomorrow': [], 'This week': [], 'Later': [],
    };
    for (final t in _tasks.where((t) => !t.done)) {
      final d = DateTime(t.due.year, t.due.month, t.due.day);
      final days = d.difference(today).inDays;
      if (t.due.isBefore(now)) {
        g['Late']!.add(t);
      } else if (days == 0) {
        g['Today']!.add(t);
      } else if (days == 1) {
        g['Tomorrow']!.add(t);
      } else if (days < 7) {
        g['This week']!.add(t);
      } else {
        g['Later']!.add(t);
      }
    }
    g.removeWhere((_, v) => v.isEmpty);
    return g;
  }

  @override
  Widget build(BuildContext context) {
    final groups = _groups();
    return Scaffold(
      appBar: AppBar(
        title: Text('MINI HELPER',
            style: GoogleFonts.bricolageGrotesque(
                fontWeight: FontWeight.w800, letterSpacing: 0.5)),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Settings',
            onPressed: () async {
              await Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()));
              _refresh();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: groups.isEmpty
                  ? ListView(children: const [_Empty()])
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                      children: [
                        for (final e in groups.entries) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 20, 0, 8),
                            child: Text(e.key,
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: e.key == 'Late' || e.key == 'Today'
                                        ? Palette.signal
                                        : Palette.muted)),
                          ),
                          for (final t in e.value)
                            _TaskTile(task: t, onDone: () => _toggle(t)),
                        ],
                        if (_last != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 28),
                            child: Center(
                              child: Text(
                                  'Updated ${DateFormat('EEE HH:mm').format(_last!)}',
                                  style: const TextStyle(
                                      color: Palette.muted, fontSize: 12)),
                            ),
                          ),
                      ],
                    ),
            ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onDone;
  const _TaskTile({required this.task, required this.onDone});

  String _left() {
    final d = task.due.difference(DateTime.now());
    if (d.isNegative) return 'late';
    if (d.inMinutes < 60) return '${d.inMinutes}m';
    if (d.inHours < 24) return '${d.inHours}h';
    return '${d.inDays}d';
  }

  @override
  Widget build(BuildContext context) {
    final urgent = task.due.difference(DateTime.now()).inHours < 24;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Palette.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 68,
            child: Center(
              child: Text(_left(),
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: urgent ? Palette.signal : Palette.ink)),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Row(children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                          color: Palette.forCourse(task.course),
                          shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                          '${task.course}  ·  ${DateFormat('EEE d MMM, HH:mm').format(task.due)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12.5, color: Palette.muted)),
                    ),
                  ]),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Mark as done',
            icon: const Icon(Icons.check_circle_outline),
            onPressed: onDone,
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.fromLTRB(32, 120, 32, 0),
        child: Column(children: [
          Text('Nothing due',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          SizedBox(height: 8),
          Text(
              'Connect Google Classroom or paste your Moodle calendar link in Settings, then pull down to refresh.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Palette.muted)),
        ]),
      );
}
