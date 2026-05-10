import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:alarm/alarm.dart';
import 'package:permission_handler/permission_handler.dart';

import 'screens/home_screen.dart';
import 'screens/alarm_ringing_screen.dart';
import 'utils/settings_manager.dart';

bool _isAlarmScreenShowing = false;

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Alarm.init();
  await SettingsManager.init();

  runApp(const StudioTimerApp());
}

class StudioTimerApp extends StatefulWidget {
  const StudioTimerApp({super.key});

  @override
  State<StudioTimerApp> createState() => _StudioTimerAppState();
}

class _StudioTimerAppState extends State<StudioTimerApp> {
  StreamSubscription<AlarmSettings>? subscription;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
    _checkActiveAlarms();
    
    subscription = Alarm.ringStream.stream.listen((alarmSettings) async {
      // With global ringtones, we don't need to manually stop older alarms
      // or worry about overlap. If multiple finish, they share the same sound.
      _navigateToAlarmScreen();
    });
  }

  Future<void> _checkPermissions() async {
    await Permission.notification.request();
    if (await Permission.scheduleExactAlarm.isDenied) {
      await Permission.scheduleExactAlarm.request();
    }
    if (await Permission.ignoreBatteryOptimizations.isDenied) {
      await Permission.ignoreBatteryOptimizations.request();
    }
    if (await Permission.systemAlertWindow.isDenied) {
      await Permission.systemAlertWindow.request();
    }
  }

  Future<void> _checkActiveAlarms() async {
    final alarms = await Alarm.getAlarms();
    for (final alarm in alarms) {
      if (await Alarm.isRinging(alarm.id)) {
        _navigateToAlarmScreen();
        break; // Only navigate for the first ringing alarm found
      }
    }
  }

  void _navigateToAlarmScreen() async {
    if (_isAlarmScreenShowing) return;
    _isAlarmScreenShowing = true;
    
    await navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (context) => const AlarmRingingScreen(),
      ),
    );
    
    _isAlarmScreenShowing = false;
  }

  @override
  void dispose() {
    subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: SettingsManager.themeMode,
      builder: (context, mode, child) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          title: 'Studio Timer Pro',
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: ThemeData(
            brightness: Brightness.light,
            primaryColor: Colors.deepPurpleAccent,
            scaffoldBackgroundColor: const Color(0xFFF5F5F5),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              elevation: 1,
            ),
            textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: Colors.deepPurpleAccent,
            scaffoldBackgroundColor: const Color(0xFF121212),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1E1E1E),
              elevation: 0,
            ),
            textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
            useMaterial3: true,
          ),
          home: const HomeScreen(),
        );
      },
    );
  }
}