import 'package:flutter/material.dart';
import 'package:workmanager/workmanager.dart';
import 'services/notification_service.dart';
import 'services/sync_service.dart';
import 'ui/home_screen.dart';
import 'ui/theme.dart';

/// Runs in the background roughly every hour (Android decides the exact time).
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, input) async {
    try {
      await NotificationService.init();
      await SyncService.sync();
      return true;
    } catch (_) {
      return false;
    }
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
  await Workmanager().registerPeriodicTask(
    'mini-helper-sync',
    'sync',
    frequency: const Duration(hours: 1),
    existingWorkPolicy: ExistingWorkPolicy.keep,
    constraints: Constraints(networkType: NetworkType.connected),
  );
  runApp(const MiniHelperApp());
}

class MiniHelperApp extends StatelessWidget {
  const MiniHelperApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'MINI HELPER',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const HomeScreen(),
      );
}
