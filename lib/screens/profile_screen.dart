import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../services/local_storage_service.dart';
import '../data/achievements_data.dart';
import '../data/subjects_data.dart';
import 'achievements_screen.dart';
import 'analytics_screen.dart';
import 'classes_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _storage = LocalStorageService();
  final _nameController = TextEditingController();
  final _picker = ImagePicker();

  String? _photoPath;
  AchievementStats _stats = AchievementStats.empty;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final name = await _storage.getUserName();
    final photo = await _storage.getPhotoPath();
    final streak = await _storage.getCurrentStreak();
    final completedChapters = await _storage.getCompletedChapterCount();
    final history = await _storage.getStudyHistory();
    final notes = await _storage.getAllNotes();
    final totalMinutes = history.values.fold<int>(0, (a, b) => a + b);
    final pomodoroSessions = await _storage.getPomodoroSessionCount();

    final chapterIdsBySubject = {
      for (final subject in SubjectsData.subjects)
        subject.id: (SubjectsData.chaptersBySubject[subject.id] ?? [])
            .map((c) => c.id)
            .toList(),
    };
    final completedSubjects = await _storage.getCompletedSubjectCount(chapterIdsBySubject);
    final physicsComplete = await _storage.isSubjectComplete(chapterIdsBySubject['physics'] ?? []);

    if (!mounted) return;
    setState(() {
      _nameController.text = name;
      _photoPath = photo;
      _stats = AchievementStats(
        streakDays: streak,
        completedChapters: completedChapters,
        totalMinutes: totalMinutes,
        notesWritten: notes.length,
        completedSubjects: completedSubjects,
        physicsComplete: physicsComplete,
        pomodoroSessions: pomodoroSessions,
      );
      _loading = false;
    });
  }

  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final picked = await _picker.pickImage(source: source, imageQuality: 80);
    if (picked == null) return;

    // Copy into the app's own local documents directory so the file
    // persists even if the picker's temp/cache copy gets cleared.
    final docsDir = await getApplicationDocumentsDirectory();
    final savedPath = '${docsDir.path}/profile_photo.jpg';
    await File(picked.path).copy(savedPath);

    await _storage.setPhotoPath(savedPath);
    if (!mounted) return;
    setState(() => _photoPath = savedPath);
  }

  Future<void> _saveName(String value) async {
    await _storage.setUserName(value);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: const Color(0xFFF7F8FC),
        foregroundColor: const Color(0xFF1E2340),
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF7F8FC),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 52,
                      backgroundColor: const Color(0xFFE5E8F7),
                      backgroundImage: _photoPath != null ? FileImage(File(_photoPath!)) : null,
                      child: _photoPath == null
                          ? const Icon(Icons.person, size: 48, color: Color(0xFF8A8FA8))
                          : null,
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Color(0xFF3E64FF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.edit, size: 16, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: TextField(
                controller: _nameController,
                textAlign: TextAlign.center,
                onChanged: _saveName,
                decoration: const InputDecoration(border: InputBorder.none, hintText: 'Your name'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Achievements',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AchievementsScreen()),
                  ),
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: allAchievements.take(6).map((a) {
                final unlocked = a.isUnlocked(_stats);
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: unlocked ? Colors.white : Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(14),
                    border: unlocked ? Border.all(color: const Color(0xFF3E64FF), width: 1.2) : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        a.icon,
                        color: unlocked ? const Color(0xFF3E64FF) : Colors.grey.shade400,
                      ),
                      const Spacer(),
                      Text(
                        a.title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: unlocked ? const Color(0xFF1E2340) : Colors.grey.shade500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        a.description,
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.pie_chart, color: Color(0xFF3E64FF)),
                    title: const Text('Analytics'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.smart_display_outlined, color: Color(0xFF3E64FF)),
                    title: const Text('Classes'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ClassesScreen()),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.settings, color: Color(0xFF3E64FF)),
                    title: const Text('Settings'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
