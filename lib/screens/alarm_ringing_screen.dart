import 'package:flutter/material.dart';
import 'package:alarm/alarm.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AlarmRingingScreen extends StatelessWidget {
  final AlarmSettings alarmSettings;
  const AlarmRingingScreen({super.key, required this.alarmSettings});

  void _stopAlarm(BuildContext context) async {
    await Alarm.stop(alarmSettings.id);
    
    final prefs = await SharedPreferences.getInstance();
    final studioName = alarmSettings.notificationSettings.body;
    await prefs.remove('waktuSelesai_$studioName');
    await prefs.remove('waktuMulai_$studioName');
    
    if (context.mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final studioName = alarmSettings.notificationSettings.body;
    return Scaffold(
      backgroundColor: Colors.red.shade900,
      body: SafeArea(
        child: GestureDetector(
          onVerticalDragUpdate: (details) {
            if (details.primaryDelta! < -20) {
              _stopAlarm(context);
            }
          },
          child: Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.transparent,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.alarm_on, size: 100, color: Colors.white),
                const SizedBox(height: 30),
                Text(
                  'WAKTU HABIS:',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                    color: Colors.white70,
                  ),
                ),
                Text(
                  studioName,
                  style: GoogleFonts.poppins(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 80),
                const Icon(Icons.keyboard_double_arrow_up, size: 50, color: Colors.white54),
                const SizedBox(height: 10),
                Text(
                  'SWIPE UP TO DISMISS',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white54,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
