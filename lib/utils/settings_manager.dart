import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsManager {
  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.dark);
  static final ValueNotifier<List<String>> studios = ValueNotifier([
    'Studio 1 (Acoustic)', 
    'Studio 2 (Band)', 
    'Studio 3 (Vocal)', 
    'Studio 4 (Podcast)'
  ]);
  static final ValueNotifier<String?> globalRingtonePath = ValueNotifier(null);

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    
    final isDark = prefs.getBool('isDark') ?? true;
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;

    final savedStudios = prefs.getStringList('studios');
    if (savedStudios != null && savedStudios.isNotEmpty) {
      studios.value = savedStudios;
    }
    
    globalRingtonePath.value = prefs.getString('global_ringtone');
  }

  static Future<void> toggleTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDark', isDark);
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> addStudio(String name) async {
    if (name.trim().isEmpty) return;
    
    final newStudios = List<String>.from(studios.value)..add(name.trim());
    studios.value = newStudios;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('studios', newStudios);
  }

  static Future<void> removeStudio(String name) async {
    final newStudios = List<String>.from(studios.value)..remove(name);
    studios.value = newStudios;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('studios', newStudios);
    
    // Clear active timers related to this studio
    await prefs.remove('waktuMulai_$name');
    await prefs.remove('waktuSelesai_$name');
  }

  static Future<void> setGlobalRingtone(String path) async {
    globalRingtonePath.value = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('global_ringtone', path);
  }
}
