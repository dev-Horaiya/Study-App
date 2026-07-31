import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';

class HeatmapScreen extends StatefulWidget {
  const HeatmapScreen({super.key});

  @override
  State<HeatmapScreen> createState() => _HeatmapScreenState();
}

class _HeatmapScreenState extends State<HeatmapScreen> {
  final _storage = LocalStorageService();
  Map<String, int> _history = {};
  bool _loading = true;

  static const int _weeksToShow = 26; // ~6 months, fits nicely on a phone

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final history = await _storage.getStudyHistory();
    if (!mounted) return;
    setState(() {
      _history = history;
      _loading = false;
    });
  }

  /// Returns the list of weeks (each a list of 7 DateTime, Sun..Sat) to show,
  /// ending on the most recent Saturday-aligned week containing today.
  List<List<DateTime>> _buildWeeks() {
    final today = DateTime.now();
    final todayMidnight = DateTime(today.year, today.month, today.day);
    // Weekday: Mon=1..Sun=7. We want Sunday-start columns.
    final daysSinceSunday = todayMidnight.weekday % 7;
    final currentWeekStart = todayMidnight.subtract(Duration(days: daysSinceSunday));

    final weeks = <List<DateTime>>[];
    for (int w = _weeksToShow - 1; w >= 0; w--) {
      final weekStart = currentWeekStart.subtract(Duration(days: 7 * w));
      weeks.add(List.generate(7, (i) => weekStart.add(Duration(days: i))));
    }
    return weeks;
  }

  Color _colorForMinutes(int minutes) {
    if (minutes <= 0) return const Color(0xFFE9EBF5);
    if (minutes < 30) return const Color(0xFFC7D2FE);
    if (minutes < 60) return const Color(0xFF93A5FA);
    if (minutes < 120) return const Color(0xFF5C74E8);
    return const Color(0xFF2E3FC7);
  }

  int _currentStreak() {
    int streak = 0;
    var day = DateTime.now();
    while (true) {
      final key = LocalStorageService.dateKeyFor(day);
      final minutes = _history[key] ?? 0;
      if (minutes <= 0) break;
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final weeks = _buildWeeks();
    final totalMinutes = _history.values.fold<int>(0, (a, b) => a + b);
    final activeDays = _history.values.where((m) => m > 0).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Heatmap'),
        backgroundColor: const Color(0xFFF7F8FC),
        foregroundColor: const Color(0xFF1E2340),
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF7F8FC),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                _StatChip(label: 'Streak', value: '${_currentStreak()} days'),
                const SizedBox(width: 10),
                _StatChip(label: 'Active days', value: '$activeDays'),
                const SizedBox(width: 10),
                _StatChip(label: 'Total', value: '${(totalMinutes / 60).toStringAsFixed(1)}h'),
              ],
            ),
            const SizedBox(height: 24),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: weeks.map((week) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Column(
                          children: week.map((day) {
                            final isFuture = day.isAfter(DateTime.now());
                            final minutes = _history[LocalStorageService.dateKeyFor(day)] ?? 0;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Tooltip(
                                message:
                                    '${day.year}-${day.month}-${day.day}: ${minutes}m',
                                child: Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: isFuture
                                        ? Colors.transparent
                                        : _colorForMinutes(minutes),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text('Less', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                const SizedBox(width: 6),
                ...[0, 15, 45, 90, 150].map(
                  (m) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _colorForMinutes(m),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text('More', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E2340),
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}
