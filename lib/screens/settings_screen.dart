import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';
import '../services/theme_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _storage = LocalStorageService();
  final _notifications = NotificationService();

  bool _darkMode = false;
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final darkMode = await _storage.getDarkMode();
    final reminderEnabled = await _storage.getReminderEnabled();
    final reminderTime = await _storage.getReminderTime();
    if (!mounted) return;
    setState(() {
      _darkMode = darkMode;
      _reminderEnabled = reminderEnabled;
      _reminderTime = TimeOfDay(hour: reminderTime[0], minute: reminderTime[1]);
      _loading = false;
    });
  }

  Future<void> _toggleDarkMode(bool value) async {
    setState(() => _darkMode = value);
    await ThemeController.instance.setDarkMode(value);
  }

  Future<void> _toggleReminder(bool value) async {
    setState(() => _reminderEnabled = value);
    await _storage.setReminderEnabled(value);
    if (value) {
      final granted = await _notifications.requestPermission();
      if (!granted) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification permission denied.')),
        );
        setState(() => _reminderEnabled = false);
        await _storage.setReminderEnabled(false);
        return;
      }
      await _notifications.scheduleDailyReminder(
        hour: _reminderTime.hour,
        minute: _reminderTime.minute,
      );
    } else {
      await _notifications.cancelReminder();
    }
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(context: context, initialTime: _reminderTime);
    if (picked == null) return;
    setState(() => _reminderTime = picked);
    await _storage.setReminderTime(picked.hour, picked.minute);
    if (_reminderEnabled) {
      await _notifications.scheduleDailyReminder(hour: picked.hour, minute: picked.minute);
    }
  }

  Future<void> _exportData() async {
    try {
      final data = await _storage.exportAllData();
      final docsDir = await getApplicationDocumentsDirectory();
      final file = File('${docsDir.path}/study_app_backup.json');
      await file.writeAsString(jsonEncode(data));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Exported to ${file.path}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }

  Future<void> _importData() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (result == null || result.files.single.path == null) return;

      final file = File(result.files.single.path!);
      final content = await file.readAsString();
      final data = jsonDecode(content) as Map<String, dynamic>;
      await _storage.importAllData(data);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data imported. Restart the app to see all changes.')),
      );
      _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Import failed: $e')),
      );
    }
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text(
          'This permanently deletes all subjects progress, study history, notes, '
          'achievements and settings on this device. This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await _notifications.cancelReminder();
    await _storage.resetAllProgress();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All progress reset. Restart the app to refresh every screen.')),
    );
    _load();
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Study App',
      applicationVersion: '1.0.0',
      applicationLegalese: 'Offline HSC study companion. No account, no cloud, no tracking.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFFF7F8FC),
        foregroundColor: const Color(0xFF1E2340),
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF7F8FC),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _SettingsGroup(
                    children: [
                      SwitchListTile(
                        title: const Text('Dark Mode'),
                        value: _darkMode,
                        onChanged: _toggleDarkMode,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SettingsGroup(
                    children: [
                      SwitchListTile(
                        title: const Text('Study Reminder Notification'),
                        subtitle: Text(_reminderEnabled
                            ? 'Daily at ${_reminderTime.format(context)}'
                            : 'Off'),
                        value: _reminderEnabled,
                        onChanged: _toggleReminder,
                      ),
                      if (_reminderEnabled) ...[
                        const Divider(height: 1),
                        ListTile(
                          title: const Text('Reminder time'),
                          trailing: Text(_reminderTime.format(context)),
                          onTap: _pickReminderTime,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SettingsGroup(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.upload_file),
                        title: const Text('Export Data'),
                        onTap: _exportData,
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.download),
                        title: const Text('Import Data'),
                        onTap: _importData,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SettingsGroup(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.delete_forever, color: Colors.red),
                        title: const Text('Reset All Progress', style: TextStyle(color: Colors.red)),
                        onTap: _confirmReset,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SettingsGroup(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.info_outline),
                        title: const Text('About App'),
                        onTap: _showAbout,
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;

  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
