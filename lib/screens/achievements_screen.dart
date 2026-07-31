import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';
import '../data/achievements_data.dart';
import '../data/subjects_data.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  final _storage = LocalStorageService();
  AchievementStats _stats = AchievementStats.empty;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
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

  @override
  Widget build(BuildContext context) {
    final unlockedCount = allAchievements.where((a) => a.isUnlocked(_stats)).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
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
                  Text(
                    '$unlockedCount / ${allAchievements.length} unlocked',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 16),
                  ...allAchievements.map((a) {
                    final unlocked = a.isUnlocked(_stats);
                    final progress = a.progressFraction(_stats);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: unlocked ? Border.all(color: const Color(0xFF3E64FF), width: 1.2) : null,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: unlocked
                                  ? const Color(0xFF3E64FF).withOpacity(0.12)
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              a.icon,
                              color: unlocked ? const Color(0xFF3E64FF) : Colors.grey.shade400,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        a.title,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: unlocked ? const Color(0xFF1E2340) : Colors.grey.shade600,
                                        ),
                                      ),
                                    ),
                                    if (unlocked)
                                      const Icon(Icons.check_circle, color: Color(0xFF3E64FF), size: 20),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  a.description,
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                                ),
                                if (!unlocked) ...[
                                  const SizedBox(height: 10),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: progress,
                                      minHeight: 6,
                                      backgroundColor: const Color(0xFFE9EBF5),
                                      valueColor: const AlwaysStoppedAnimation(Color(0xFF93A5FA)),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${(progress * 100).round()}%',
                                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }
}
