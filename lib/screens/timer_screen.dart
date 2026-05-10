import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:alarm/alarm.dart';
import 'package:file_picker/file_picker.dart';

class TimerScreen extends StatefulWidget {
  final String studioName;
  const TimerScreen({super.key, required this.studioName});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  Timer? _timer;
  Duration _remainingTime = Duration.zero;
  bool _isActive = false;
  
  DateTime? _startTime;
  DateTime? _endTime;
  String? _customRingtonePath;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final startTimeStr = prefs.getString('waktuMulai_${widget.studioName}');
    final endTimeStr = prefs.getString('waktuSelesai_${widget.studioName}');
    _customRingtonePath = prefs.getString('ringtone_${widget.studioName}');

    if (startTimeStr != null && endTimeStr != null) {
      _startTime = DateTime.parse(startTimeStr);
      _endTime = DateTime.parse(endTimeStr);
      
      final now = DateTime.now();
      if (_endTime!.isAfter(now)) {
        setState(() {
          _remainingTime = _endTime!.difference(now);
        });
        _startTimer();
      } else {
        final id = widget.studioName.hashCode.abs();
        final isRinging = await Alarm.isRinging(id);
        if (!isRinging) {
          _stopTimerAndClear();
        } else {
          setState(() {
            _remainingTime = Duration.zero;
            _isActive = true;
          });
        }
      }
    }
  }

  void _startTimer() {
    _isActive = true;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_endTime != null) {
        final now = DateTime.now();
        if (_endTime!.isAfter(now)) {
          setState(() {
            _remainingTime = _endTime!.difference(now);
          });
        } else {
          _timer?.cancel();
          setState(() {
            _remainingTime = Duration.zero;
          });
        }
      }
    });
  }

  Future<void> _stopTimerAndClear() async {
    _timer?.cancel();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('waktuMulai_${widget.studioName}');
    await prefs.remove('waktuSelesai_${widget.studioName}');
    
    final id = widget.studioName.hashCode.abs();
    await Alarm.stop(id);
    
    setState(() {
      _isActive = false;
      _remainingTime = Duration.zero;
      _startTime = null;
      _endTime = null;
    });
  }

  Future<void> _addTime(int minutes) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    
    if (!_isActive || _endTime == null) {
      _startTime = now;
      _endTime = now.add(Duration(minutes: minutes));
    } else {
      _endTime = _endTime!.add(Duration(minutes: minutes));
    }
    
    await prefs.setString('waktuMulai_${widget.studioName}', _startTime!.toIso8601String());
    await prefs.setString('waktuSelesai_${widget.studioName}', _endTime!.toIso8601String());
    
    setState(() {
      _remainingTime = _endTime!.difference(now);
    });
    
    if (!_isActive) {
      _startTimer();
    }
    
    _scheduleAlarm();
  }

  void _scheduleAlarm() async {
    if (_endTime == null) return;
    
    final id = widget.studioName.hashCode.abs();
    
    final alarmSettings = AlarmSettings(
      id: id,
      dateTime: _endTime!,
      assetAudioPath: _customRingtonePath ?? 'assets/alarm.mp3',
      loopAudio: true,
      vibrate: true,
      volumeSettings: const VolumeSettings.fixed(volume: 0.8),
      notificationSettings: NotificationSettings(
        title: 'Studio Timer',
        body: widget.studioName,
      ),
    );
    
    await Alarm.set(alarmSettings: alarmSettings);
  }

  Future<void> _pickRingtone() async {
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.audio,
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _customRingtonePath = result.files.single.path;
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('ringtone_${widget.studioName}', _customRingtonePath!);
      
      // Reschedule if active
      if (_isActive) {
        _scheduleAlarm();
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nada dering berhasil diubah')),
        );
      }
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String hours = twoDigits(duration.inHours);
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  String _formatTime(DateTime? time) {
    if (time == null) return "--:--";
    return DateFormat('HH:mm').format(time);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.studioName)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20),
          child: Column(
            children: [
              // Area Display Waktu
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 30),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _isActive ? Colors.deepPurpleAccent : Colors.grey.shade800,
                    width: 2,
                  ),
                  boxShadow: _isActive
                      ? [BoxShadow(color: Colors.deepPurpleAccent.withOpacity(0.3), blurRadius: 20, spreadRadius: 5)]
                      : [],
                ),
                child: Column(
                  children: [
                    Text(
                      _isActive ? 'WAKTU TERSISA' : 'TIMER MATI',
                      style: TextStyle(
                        fontSize: 14,
                        letterSpacing: 2,
                        color: _isActive ? Colors.deepPurpleAccent : Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _formatDuration(_remainingTime),
                      style: GoogleFonts.robotoMono(
                        fontSize: 60,
                        fontWeight: FontWeight.bold,
                        color: _remainingTime.inMinutes < 5 && _isActive ? Colors.redAccent : Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            Text('Jam Dimulai', style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(_formatTime(_startTime), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          ],
                        ),
                        Column(
                          children: [
                            Text('Jam Berakhir', style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(_formatTime(_endTime), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          ],
                        ),
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Tombol Tambah Waktu
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildAddButton('+1 Menit', () => _addTime(1)),
                  _buildAddButton('+1 Jam', () => _addTime(60)),
                ],
              ),
              const SizedBox(height: 20),
              
              OutlinedButton.icon(
                onPressed: _pickRingtone,
                icon: const Icon(Icons.music_note),
                label: Text(
                  _customRingtonePath != null 
                      ? _customRingtonePath!.split('/').last 
                      : 'Pilih Nada Dering',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.deepPurpleAccent,
                  side: const BorderSide(color: Colors.deepPurpleAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),

              const Spacer(),

              // Tombol Hapus Timer (Hanya muncul jika aktif)
              if (_isActive || _remainingTime.inSeconds > 0)
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: _stopTimerAndClear,
                    icon: const Icon(Icons.stop_circle_outlined, size: 28),
                    label: const Text('HAPUS TIMER', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade800,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Widget helper untuk tombol
  Widget _buildAddButton(String text, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.deepPurpleAccent,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
    );
  }
}