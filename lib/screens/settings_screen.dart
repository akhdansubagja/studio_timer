import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../utils/settings_manager.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _studioController = TextEditingController();

  void _showAddStudioDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Tambah Studio'),
          content: TextField(
            controller: _studioController,
            decoration: const InputDecoration(
              hintText: 'Nama Studio (e.g. Studio 5)',
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_studioController.text.isNotEmpty) {
                  SettingsManager.addStudio(_studioController.text);
                  _studioController.clear();
                  Navigator.pop(context);
                }
              },
              child: const Text('Tambah'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _studioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Theme Toggle
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ValueListenableBuilder<ThemeMode>(
              valueListenable: SettingsManager.themeMode,
              builder: (context, mode, child) {
                return SwitchListTile(
                  title: const Text('Mode Gelap (Dark Mode)', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('Aktifkan tema gelap untuk aplikasi'),
                  value: mode == ThemeMode.dark,
                  onChanged: (val) {
                    SettingsManager.toggleTheme(val);
                  },
                  secondary: const Icon(Icons.dark_mode),
                );
              },
            ),
          ),
          // Global Ringtone Setting
          const Text(
            'Nada Dering Global',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ValueListenableBuilder<String?>(
              valueListenable: SettingsManager.globalRingtonePath,
              builder: (context, path, child) {
                return ListTile(
                  leading: const Icon(Icons.music_note, color: Colors.deepPurpleAccent),
                  title: Text(path != null ? path.split('/').last : 'Pilih Nada Dering Default'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    FilePickerResult? result = await FilePicker.pickFiles(type: FileType.audio);
                    if (result != null && result.files.single.path != null) {
                      SettingsManager.setGlobalRingtone(result.files.single.path!);
                    }
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          
          // Studios List Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Daftar Studio',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle, color: Colors.deepPurpleAccent),
                onPressed: _showAddStudioDialog,
              )
            ],
          ),
          const SizedBox(height: 8),

          // Studios List
          ValueListenableBuilder<List<String>>(
            valueListenable: SettingsManager.studios,
            builder: (context, studiosList, child) {
              if (studiosList.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Belum ada studio ditambahkan.', textAlign: TextAlign.center),
                );
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: studiosList.length,
                itemBuilder: (context, index) {
                  final studio = studiosList[index];
                  return Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.music_note, color: Colors.deepPurpleAccent),
                      title: Text(studio, style: const TextStyle(fontWeight: FontWeight.w600)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Hapus Studio?'),
                              content: Text('Apakah Anda yakin ingin menghapus $studio? Timer yang sedang berjalan untuk studio ini juga akan dibatalkan.'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Batal'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    SettingsManager.removeStudio(studio);
                                    Navigator.pop(context);
                                  },
                                  child: const Text('Hapus', style: TextStyle(color: Colors.redAccent)),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
