import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';
import '../services/quote_service.dart';
import '../widgets/progress_circle.dart';
import 'focus_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _storage = LocalStorageService();
  final _quoteService = QuoteService();

  String _userName = 'Student';
  int _studiedMinutes = 0;
  int _goalMinutes = LocalStorageService.defaultDailyGoalMinutes;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final name = await _storage.getUserName();
    final studied = await _storage.getTodayStudyMinutes();
    final goal = await _storage.getDailyGoalMinutes();
    if (!mounted) return;
    setState(() {
      _userName = name;
      _studiedMinutes = studied;
      _goalMinutes = goal;
      _loading = false;
    });
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                '${_greeting()}, $_userName',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E2340),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF1FC),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '"${_quoteService.getTodayQuote()}"',
                  style: const TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Color(0xFF4A4F6A),
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Center(
                child: ProgressCircle(
                  studiedMinutes: _studiedMinutes,
                  goalMinutes: _goalMinutes,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  "Today's study time",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _onStartStudy,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text(
                    'Start Study',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3E64FF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onStartStudy() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const FocusScreen()),
    );
    // Refresh today's total in case a session was logged on the Focus screen.
    _loadData();
  }
}
