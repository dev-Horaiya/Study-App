import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// All persistence for the app goes through this class.
/// Everything is stored on-device via SharedPreferences — no network calls,
/// no accounts, no cloud sync.
class LocalStorageService {
  static const _keyUserName = 'user_name';
  static const _keyDailyGoalMinutes = 'daily_goal_minutes';
  static const _keyStudyHistory = 'study_minutes_history';

  static const int defaultDailyGoalMinutes = 240; // 4 hours

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<String> getUserName() async {
    final prefs = await _prefs;
    return prefs.getString(_keyUserName) ?? 'Student';
  }

  Future<void> setUserName(String name) async {
    final prefs = await _prefs;
    await prefs.setString(_keyUserName, name);
  }

  // ---- Profile photo ----

  static const _keyPhotoPath = 'profile_photo_path';

  Future<String?> getPhotoPath() async {
    final prefs = await _prefs;
    return prefs.getString(_keyPhotoPath);
  }

  Future<void> setPhotoPath(String? path) async {
    final prefs = await _prefs;
    if (path == null) {
      await prefs.remove(_keyPhotoPath);
    } else {
      await prefs.setString(_keyPhotoPath, path);
    }
  }

  /// date-key ('YYYY-MM-DD', zero-padded) -> minutes studied that day.
  /// Public so the Heatmap screen can read full history directly.
  Future<Map<String, int>> getStudyHistory() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyStudyHistory);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
  }

  Future<void> _saveHistory(Map<String, int> history) async {
    final prefs = await _prefs;
    await prefs.setString(_keyStudyHistory, jsonEncode(history));
  }

  Future<int> getTodayStudyMinutes() async {
    final history = await getStudyHistory();
    return history[dateKeyFor(DateTime.now())] ?? 0;
  }

  Future<void> addStudyMinutes(int minutes) async {
    final history = await getStudyHistory();
    final key = dateKeyFor(DateTime.now());
    history[key] = (history[key] ?? 0) + minutes;
    await _saveHistory(history);
  }

  Future<int> getDailyGoalMinutes() async {
    final prefs = await _prefs;
    return prefs.getInt(_keyDailyGoalMinutes) ?? defaultDailyGoalMinutes;
  }

  Future<void> setDailyGoalMinutes(int minutes) async {
    final prefs = await _prefs;
    await prefs.setInt(_keyDailyGoalMinutes, minutes);
  }

  /// Zero-padded 'YYYY-MM-DD' key, used consistently for all history lookups.
  static String dateKeyFor(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  // ---- Notes (journal) ----

  static const _keyNotes = 'notes_history';

  Future<Map<String, String>> getAllNotes() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyNotes);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k, v as String));
  }

  Future<String> getNoteFor(DateTime date) async {
    final notes = await getAllNotes();
    return notes[dateKeyFor(date)] ?? '';
  }

  Future<void> setNoteFor(DateTime date, String text) async {
    final prefs = await _prefs;
    final notes = await getAllNotes();
    final key = dateKeyFor(date);
    if (text.trim().isEmpty) {
      notes.remove(key);
    } else {
      notes[key] = text;
    }
    await prefs.setString(_keyNotes, jsonEncode(notes));
  }

  // ---- Stats (used by Profile achievements) ----

  Future<int> getCompletedChapterCount() async {
    final prefs = await _prefs;
    final keys = prefs.getKeys().where((k) => k.startsWith('chapter_done_'));
    var count = 0;
    for (final key in keys) {
      if (prefs.getBool(key) == true) count++;
    }
    return count;
  }

  Future<int> getCurrentStreak() async {
    final history = await getStudyHistory();
    var streak = 0;
    var day = DateTime.now();
    while ((history[dateKeyFor(day)] ?? 0) > 0) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  // ---- Chapter progress (Subjects screen) ----

  Future<bool> isChapterDone(String chapterId) async {
    final prefs = await _prefs;
    return prefs.getBool('chapter_done_$chapterId') ?? false;
  }

  Future<void> setChapterDone(String chapterId, bool done) async {
    final prefs = await _prefs;
    await prefs.setBool('chapter_done_$chapterId', done);
  }

  Future<double> getChapterHours(String chapterId) async {
    final prefs = await _prefs;
    return prefs.getDouble('chapter_hours_$chapterId') ?? 0.0;
  }

  Future<void> setChapterHours(String chapterId, double hours) async {
    final prefs = await _prefs;
    await prefs.setDouble('chapter_hours_$chapterId', hours);
  }

  // ---- Pomodoro session count (Achievements) ----

  static const _keyPomodoroCount = 'pomodoro_sessions_completed';

  Future<int> getPomodoroSessionCount() async {
    final prefs = await _prefs;
    return prefs.getInt(_keyPomodoroCount) ?? 0;
  }

  Future<void> incrementPomodoroSessionCount() async {
    final prefs = await _prefs;
    final current = prefs.getInt(_keyPomodoroCount) ?? 0;
    await prefs.setInt(_keyPomodoroCount, current + 1);
  }

  // ---- Subject completion (Achievements) ----

  /// A subject is "complete" when every chapter id passed in is marked done.
  Future<bool> isSubjectComplete(List<String> chapterIds) async {
    if (chapterIds.isEmpty) return false;
    final prefs = await _prefs;
    for (final id in chapterIds) {
      if (prefs.getBool('chapter_done_$id') != true) return false;
    }
    return true;
  }

  Future<int> getCompletedSubjectCount(Map<String, List<String>> chapterIdsBySubject) async {
    var count = 0;
    for (final ids in chapterIdsBySubject.values) {
      if (await isSubjectComplete(ids)) count++;
    }
    return count;
  }

  // ---- Settings: dark mode ----

  static const _keyDarkMode = 'dark_mode_enabled';

  Future<bool> getDarkMode() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyDarkMode) ?? false;
  }

  Future<void> setDarkMode(bool enabled) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyDarkMode, enabled);
  }

  // ---- Settings: study reminder ----

  static const _keyReminderEnabled = 'reminder_enabled';
  static const _keyReminderHour = 'reminder_hour';
  static const _keyReminderMinute = 'reminder_minute';

  Future<bool> getReminderEnabled() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyReminderEnabled) ?? false;
  }

  Future<void> setReminderEnabled(bool enabled) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyReminderEnabled, enabled);
  }

  /// Returns (hour, minute) in 24h format. Defaults to 20:00 (8:00 PM).
  Future<List<int>> getReminderTime() async {
    final prefs = await _prefs;
    final hour = prefs.getInt(_keyReminderHour) ?? 20;
    final minute = prefs.getInt(_keyReminderMinute) ?? 0;
    return [hour, minute];
  }

  Future<void> setReminderTime(int hour, int minute) async {
    final prefs = await _prefs;
    await prefs.setInt(_keyReminderHour, hour);
    await prefs.setInt(_keyReminderMinute, minute);
  }

  // ---- Export / Import / Reset (Settings) ----

  /// Dumps every stored key/value into a plain map, suitable for
  /// jsonEncode. Values are the raw SharedPreferences primitives.
  Future<Map<String, Object?>> exportAllData() async {
    final prefs = await _prefs;
    final result = <String, Object?>{};
    for (final key in prefs.getKeys()) {
      result[key] = prefs.get(key);
    }
    return result;
  }

  /// Restores key/values previously produced by [exportAllData]. Existing
  /// data is overwritten key-by-key; keys not present in [data] are left
  /// untouched.
  Future<void> importAllData(Map<String, dynamic> data) async {
    final prefs = await _prefs;
    for (final entry in data.entries) {
      final value = entry.value;
      if (value is bool) {
        await prefs.setBool(entry.key, value);
      } else if (value is int) {
        await prefs.setInt(entry.key, value);
      } else if (value is double) {
        await prefs.setDouble(entry.key, value);
      } else if (value is String) {
        await prefs.setString(entry.key, value);
      } else if (value is List) {
        await prefs.setStringList(entry.key, value.map((e) => e.toString()).toList());
      }
    }
  }

  /// Wipes every key this app has ever written. Irreversible.
  Future<void> resetAllProgress() async {
    final prefs = await _prefs;
    await prefs.clear();
  }
}
