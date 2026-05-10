import 'dart:async';
import 'package:flutter/material.dart';
import 'package:alarm/alarm.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/settings_manager.dart';

class AlarmRingingScreen extends StatefulWidget {
  const AlarmRingingScreen({super.key});

  @override
  State<AlarmRingingScreen> createState() => _AlarmRingingScreenState();
}

class _AlarmRingingScreenState extends State<AlarmRingingScreen> {
  List<String> _finishedStudios = [];
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _pollFinishedStudios();
    _pollingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _pollFinishedStudios();
    });
  }

  Future<void> _pollFinishedStudios() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final finished = <String>[];
    
    for (final studio in SettingsManager.studios.value) {
      final endTimeStr = prefs.getString('waktuSelesai_$studio');
      if (endTimeStr != null) {
        final endTime = DateTime.parse(endTimeStr);
        // If end time is in the past, or very close (with a small buffer), it's finished
        if (endTime.isBefore(now) || endTime.isAtSameMomentAs(now)) {
          finished.add(studio);
        }
      }
    }
    
    if (mounted) {
      setState(() {
        _finishedStudios = finished;
      });
    }
  }

  void _stopAlarms() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Stop all finished studios and clear their timer data (but keep ringtone config)
    for (final studio in _finishedStudios) {
      final id = studio.hashCode.abs();
      await Alarm.stop(id);
      await prefs.remove('waktuMulai_$studio');
      await prefs.remove('waktuSelesai_$studio');
    }
    
    // As a fail-safe, stop any other currently ringing alarms
    final alarms = await Alarm.getAlarms();
    for (final a in alarms) {
      if (await Alarm.isRinging(a.id)) {
        await Alarm.stop(a.id);
      }
    }
    
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade900,
      body: SafeArea(
        child: GestureDetector(
          onVerticalDragUpdate: (details) {
            if (details.primaryDelta! < -20) {
              _stopAlarms();
            }
          },
          child: Container(
            width: double.infinity,
            color: Colors.transparent, // Important for gesture detection across the whole screen
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.alarm,
                  size: 100,
                  color: Colors.white,
                ),
                const SizedBox(height: 20),
                const Text(
                  'WAKTU HABIS',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 20),
                if (_finishedStudios.isEmpty)
                  const CircularProgressIndicator(color: Colors.white)
                else
                  ..._finishedStudios.map((studio) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      studio,
                      style: const TextStyle(
                        fontSize: 24,
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )),
                const Spacer(),
                const Icon(
                  Icons.keyboard_double_arrow_up,
                  size: 50,
                  color: Colors.white54,
                ),
                const SizedBox(height: 10),
                const Text(
                  'SWIPE UP UNTUK BERHENTI',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white54,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
