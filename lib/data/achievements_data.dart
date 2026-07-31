import 'package:flutter/material.dart';

/// Snapshot of the numbers achievements are computed from. Built once per
/// screen load from LocalStorageService — no achievement definition below
/// reads storage directly.
class AchievementStats {
  final int streakDays;
  final int completedChapters;
  final int totalMinutes;
  final int notesWritten;
  final int completedSubjects;
  final bool physicsComplete;
  final int pomodoroSessions;

  const AchievementStats({
    required this.streakDays,
    required this.completedChapters,
    required this.totalMinutes,
    required this.notesWritten,
    required this.completedSubjects,
    required this.physicsComplete,
    required this.pomodoroSessions,
  });

  static const empty = AchievementStats(
    streakDays: 0,
    completedChapters: 0,
    totalMinutes: 0,
    notesWritten: 0,
    completedSubjects: 0,
    physicsComplete: false,
    pomodoroSessions: 0,
  );
}

/// A single achievement definition. [target] and [progressValue] share the
/// same unit (days, minutes, chapters, sessions, or 0/1 for one-off goals),
/// so the Achievements screen can render a progress bar for locked ones.
class Achievement {
  final String title;
  final String description;
  final IconData icon;
  final num target;
  final num Function(AchievementStats stats) progressValue;

  const Achievement({
    required this.title,
    required this.description,
    required this.icon,
    required this.target,
    required this.progressValue,
  });

  bool isUnlocked(AchievementStats stats) => progressValue(stats) >= target;

  double progressFraction(AchievementStats stats) {
    if (target <= 0) return 1;
    return (progressValue(stats) / target).clamp(0, 1).toDouble();
  }
}

final List<Achievement> allAchievements = [
  Achievement(
    title: 'First Study Session',
    description: 'Log your first study session',
    icon: Icons.emoji_events,
    target: 1,
    progressValue: (s) => s.totalMinutes > 0 ? 1 : 0,
  ),
  Achievement(
    title: '3-Day Streak',
    description: 'Study 3 days in a row',
    icon: Icons.local_fire_department,
    target: 3,
    progressValue: (s) => s.streakDays,
  ),
  Achievement(
    title: '7-Day Streak',
    description: 'Study 7 days in a row',
    icon: Icons.whatshot,
    target: 7,
    progressValue: (s) => s.streakDays,
  ),
  Achievement(
    title: 'Chapter Closer',
    description: 'Complete 5 chapters',
    icon: Icons.check_circle,
    target: 5,
    progressValue: (s) => s.completedChapters,
  ),
  Achievement(
    title: 'Syllabus Slayer',
    description: 'Complete 25 chapters',
    icon: Icons.military_tech,
    target: 25,
    progressValue: (s) => s.completedChapters,
  ),
  Achievement(
    title: '25 Hours Studied',
    description: 'Reach 25 total hours studied',
    icon: Icons.bolt,
    target: 25 * 60,
    progressValue: (s) => s.totalMinutes,
  ),
  Achievement(
    title: '100 Hours Studied',
    description: 'Reach 100 total hours studied',
    icon: Icons.workspace_premium,
    target: 100 * 60,
    progressValue: (s) => s.totalMinutes,
  ),
  Achievement(
    title: 'Complete First Subject',
    description: 'Finish every chapter in one subject',
    icon: Icons.menu_book,
    target: 1,
    progressValue: (s) => s.completedSubjects > 0 ? 1 : 0,
  ),
  Achievement(
    title: 'Complete Physics',
    description: 'Finish every Physics chapter',
    icon: Icons.gps_fixed,
    target: 1,
    progressValue: (s) => s.physicsComplete ? 1 : 0,
  ),
  Achievement(
    title: 'Complete 100 Pomodoro Sessions',
    description: 'Finish 100 focus sessions',
    icon: Icons.military_tech,
    target: 100,
    progressValue: (s) => s.pomodoroSessions,
  ),
  Achievement(
    title: 'Reflective Mind',
    description: 'Write 5 journal entries',
    icon: Icons.edit_note,
    target: 5,
    progressValue: (s) => s.notesWritten,
  ),
];
