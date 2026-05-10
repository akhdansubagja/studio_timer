import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'timer_screen.dart';
import 'settings_screen.dart';
import '../utils/settings_manager.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, DateTime> _activeTimers = {};
  Timer? _uiTimer;

  @override
  void initState() {
    super.initState();
    _loadActiveTimers();
    // Update the UI every second to reflect countdowns
    _uiTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_activeTimers.isNotEmpty && mounted) {
        setState(() {}); // trigger rebuild to update remaining times
      }
    });
  }

  @override
  void dispose() {
    _uiTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadActiveTimers() async {
    final prefs = await SharedPreferences.getInstance();
    final newTimers = <String, DateTime>{};
    
    // We only need to check the studios that are currently configured
    for (final studio in SettingsManager.studios.value) {
      final endTimeStr = prefs.getString('waktuSelesai_$studio');
      if (endTimeStr != null) {
        final endTime = DateTime.parse(endTimeStr);
        if (endTime.isAfter(DateTime.now())) {
          newTimers[studio] = endTime;
        }
      }
    }
    
    if (mounted) {
      setState(() {
        _activeTimers = newTimers;
      });
    }
  }

  String _formatDuration(Duration duration) {
    if (duration.isNegative) return "00:00:00";
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Studio', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              ).then((_) {
                // Reload active timers in case a studio was deleted
                _loadActiveTimers();
              });
            },
          )
        ],
      ),
      body: ValueListenableBuilder<List<String>>(
        valueListenable: SettingsManager.studios,
        builder: (context, studios, child) {
          if (studios.isEmpty) {
            return const Center(child: Text('Belum ada studio. Silakan tambahkan di Pengaturan.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: studios.length,
            itemBuilder: (context, index) {
              final studio = studios[index];
              final endTime = _activeTimers[studio];
              final now = DateTime.now();
              final hasActiveTimer = endTime != null && endTime.isAfter(now);
              
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TimerScreen(studioName: studio),
                      ),
                    ).then((_) {
                      _loadActiveTimers();
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.deepPurpleAccent.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.music_note, size: 30, color: Colors.deepPurpleAccent),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                studio,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              if (hasActiveTimer)
                                Row(
                                  children: [
                                    const Icon(Icons.timer, size: 16, color: Colors.green),
                                    const SizedBox(width: 4),
                                    Text(
                                      _formatDuration(endTime.difference(now)),
                                      style: const TextStyle(
                                        color: Colors.green, 
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                )
                              else
                                Text(
                                  'Tersedia',
                                  style: TextStyle(
                                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}