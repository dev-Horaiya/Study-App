import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../data/subjects_data.dart';
import '../models/subject.dart';
import '../services/local_storage_service.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _storage = LocalStorageService();
  bool _loading = true;

  Map<String, double> _hoursBySubject = {};
  int _todayMinutes = 0;
  int _weekMinutes = 0;
  int _monthMinutes = 0;
  int _totalMinutes = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // Hours studied per subject = sum of that subject's chapter hours.
    final hoursBySubject = <String, double>{};
    for (final subject in SubjectsData.subjects) {
      final chapters = SubjectsData.chaptersBySubject[subject.id] ?? [];
      double total = 0;
      for (final chapter in chapters) {
        total += await _storage.getChapterHours(chapter.id);
      }
      hoursBySubject[subject.id] = total;
    }

    final history = await _storage.getStudyHistory();
    final today = DateTime.now();
    final todayKey = LocalStorageService.dateKeyFor(today);
    int weekMinutes = 0;
    int monthMinutes = 0;
    int totalMinutes = 0;
    for (final entry in history.entries) {
      totalMinutes += entry.value;
    }
    for (int i = 0; i < 7; i++) {
      final key = LocalStorageService.dateKeyFor(today.subtract(Duration(days: i)));
      weekMinutes += history[key] ?? 0;
    }
    for (int i = 0; i < 30; i++) {
      final key = LocalStorageService.dateKeyFor(today.subtract(Duration(days: i)));
      monthMinutes += history[key] ?? 0;
    }

    if (!mounted) return;
    setState(() {
      _hoursBySubject = hoursBySubject;
      _todayMinutes = history[todayKey] ?? 0;
      _weekMinutes = weekMinutes;
      _monthMinutes = monthMinutes;
      _totalMinutes = totalMinutes;
      _loading = false;
    });
  }

  String _fmt(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '${m}m';
    return '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final totalSubjectHours = _hoursBySubject.values.fold<double>(0, (a, b) => a + b);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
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
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.8,
                    children: [
                      _StatCard(label: "Today", value: _fmt(_todayMinutes)),
                      _StatCard(label: 'This week', value: _fmt(_weekMinutes)),
                      _StatCard(label: 'This month', value: _fmt(_monthMinutes)),
                      _StatCard(label: 'Total', value: _fmt(_totalMinutes)),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Study time by subject',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 16),
                  if (totalSubjectHours <= 0)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: Text(
                        'Log hours on the Subjects screen to see your breakdown here.',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 220,
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 2,
                                centerSpaceRadius: 40,
                                sections: SubjectsData.subjects.map((subject) {
                                  final hours = _hoursBySubject[subject.id] ?? 0;
                                  final pct = totalSubjectHours == 0 ? 0 : hours / totalSubjectHours * 100;
                                  return PieChartSectionData(
                                    value: hours <= 0 ? 0.0001 : hours,
                                    color: subject.color,
                                    title: hours > 0 ? '${pct.round()}%' : '',
                                    radius: 70,
                                    titleStyle: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 14,
                            runSpacing: 8,
                            children: SubjectsData.subjects.map((subject) {
                              final hours = _hoursBySubject[subject.id] ?? 0;
                              return _LegendItem(subject: subject, hours: hours);
                            }).toList(),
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

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E2340))),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Subject subject;
  final double hours;

  const _LegendItem({required this.subject, required this.hours});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: subject.color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '${subject.name} · ${hours.toStringAsFixed(1)}h',
          style: const TextStyle(fontSize: 12, color: Color(0xFF1E2340)),
        ),
      ],
    );
  }
}
