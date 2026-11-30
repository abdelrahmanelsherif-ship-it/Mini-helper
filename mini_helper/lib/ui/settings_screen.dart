import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../services/classroom_service.dart';
import '../services/notification_service.dart';
import '../services/storage.dart';
import 'theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _ical = TextEditingController();
  GoogleSignInAccount? _account;
  List<int> _reminders = [];
  static const _options = [1440, 720, 180, 60, 15];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _ical.text = await Storage.icalUrl();
    _reminders = await Storage.reminders();
    try {
      _account = await ClassroomService.current();
    } catch (_) {}
    if (mounted) setState(() {});
  }

  Future<void> _signIn() async {
    try {
      final a = await ClassroomService.signIn();
      setState(() => _account = a);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Sign-in failed: $e')));
    }
  }

  Future<void> _toggleReminder(int m, bool on) async {
    setState(() => on ? _reminders.add(m) : _reminders.remove(m));
    await Storage.setReminders(_reminders);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const _Heading('Google Classroom'),
          if (_account == null)
            FilledButton(onPressed: _signIn, child: const Text('Connect Google account'))
          else
            Row(children: [
              Expanded(child: Text(_account!.email)),
              TextButton(
                onPressed: () async {
                  await ClassroomService.signOut();
                  setState(() => _account = null);
                },
                child: const Text('Disconnect'),
              ),
            ]),
          const SizedBox(height: 28),
          const _Heading('Moodle calendar link'),
          const Text(
              'In Moodle open Calendar, then Import or export calendars, Export calendar, and copy the URL.',
              style: TextStyle(color: Palette.muted, fontSize: 13)),
          const SizedBox(height: 10),
          TextField(
            controller: _ical,
            minLines: 2,
            maxLines: 3,
            decoration: const InputDecoration(
                border: OutlineInputBorder(), hintText: 'https://...'),
            onChanged: (v) => Storage.setIcalUrl(v),
          ),
          const SizedBox(height: 28),
          const _Heading('Remind me before the deadline'),
          Wrap(
            spacing: 8,
            children: [
              for (final m in _options)
                FilterChip(
                  label: Text(NotificationService.label(m)),
                  selected: _reminders.contains(m),
                  onSelected: (on) => _toggleReminder(m, on),
                ),
            ],
          ),
          const SizedBox(height: 28),
          OutlinedButton(
            onPressed: NotificationService.showTest,
            child: const Text('Send a test notification'),
          ),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;
  const _Heading(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      );
}
