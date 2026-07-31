import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../services/local_storage_service.dart';

enum _FocusMode { pomodoro, stopwatch }

class _SoundOption {
  final String label;
  final String asset; // relative to assets/, e.g. 'sounds/rain.mp3'

  const _SoundOption(this.label, this.asset);
}

const _soundOptions = [
  _SoundOption('Rain', 'sounds/rain.mp3'),
  _SoundOption('White noise', 'sounds/white_noise.mp3'),
  _SoundOption('Cafe', 'sounds/cafe.mp3'),
];

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  final _storage = LocalStorageService();
  _FocusMode _mode = _FocusMode.pomodoro;

  // Pomodoro state
  static const int _workSeconds = 25 * 60;
  static const int _breakSeconds = 5 * 60;
  int _pomodoroSecondsLeft = _workSeconds;
  bool _onBreak = false;
  Timer? _pomodoroTimer;
  bool _pomodoroRunning = false;

  // Stopwatch state
  int _stopwatchSeconds = 0;
  Timer? _stopwatchTimer;
  bool _stopwatchRunning = false;

  // Background sound state
  final _player = AudioPlayer();
  _SoundOption? _selectedSound;
  bool _soundPlaying = false;

  @override
  void dispose() {
    _pomodoroTimer?.cancel();
    _stopwatchTimer?.cancel();
    _player.dispose();
    super.dispose();
  }

  // ---------- Pomodoro ----------

  void _togglePomodoro() {
    if (_pomodoroRunning) {
      _pomodoroTimer?.cancel();
      setState(() => _pomodoroRunning = false);
    } else {
      setState(() => _pomodoroRunning = true);
      _pomodoroTimer = Timer.periodic(const Duration(seconds: 1), (_) => _tickPomodoro());
    }
  }

  void _tickPomodoro() async {
    if (_pomodoroSecondsLeft <= 1) {
      // Session (work or break) finished.
      final wasWork = !_onBreak;
      _pomodoroTimer?.cancel();

      if (wasWork) {
        await _storage.addStudyMinutes((_workSeconds / 60).round());
        await _storage.incrementPomodoroSessionCount();
      }

      if (!mounted) return;
      setState(() {
        _onBreak = !_onBreak;
        _pomodoroSecondsLeft = _onBreak ? _breakSeconds : _workSeconds;
        _pomodoroRunning = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(wasWork
              ? 'Focus session done — take a 5 min break.'
              : 'Break over — ready for another focus session.'),
        ),
      );
      return;
    }
    setState(() => _pomodoroSecondsLeft--);
  }

  void _resetPomodoro() {
    _pomodoroTimer?.cancel();
    setState(() {
      _pomodoroRunning = false;
      _onBreak = false;
      _pomodoroSecondsLeft = _workSeconds;
    });
  }

  // ---------- Stopwatch ----------

  void _toggleStopwatch() {
    if (_stopwatchRunning) {
      _stopwatchTimer?.cancel();
      setState(() => _stopwatchRunning = false);
    } else {
      setState(() => _stopwatchRunning = true);
      _stopwatchTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => setState(() => _stopwatchSeconds++),
      );
    }
  }

  Future<void> _stopAndSaveStopwatch() async {
    _stopwatchTimer?.cancel();
    final minutes = (_stopwatchSeconds / 60).round();
    if (minutes > 0) {
      await _storage.addStudyMinutes(minutes);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved $minutes min to today\'s study time.')),
        );
      }
    }
    setState(() {
      _stopwatchRunning = false;
      _stopwatchSeconds = 0;
    });
  }

  // ---------- Background sound ----------

  Future<void> _toggleSound(_SoundOption option) async {
    try {
      if (_soundPlaying && _selectedSound?.asset == option.asset) {
        await _player.stop();
        setState(() => _soundPlaying = false);
        return;
      }
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.play(AssetSource(option.asset));
      setState(() {
        _selectedSound = option;
        _soundPlaying = true;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sound file missing — add it to assets/sounds/ to enable this.'),
        ),
      );
    }
  }

  // ---------- UI ----------

  String _formatMMSS(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus'),
        backgroundColor: const Color(0xFFF7F8FC),
        foregroundColor: const Color(0xFF1E2340),
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF7F8FC),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            SegmentedButton<_FocusMode>(
              segments: const [
                ButtonSegment(value: _FocusMode.pomodoro, label: Text('Pomodoro')),
                ButtonSegment(value: _FocusMode.stopwatch, label: Text('Stopwatch')),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
            const SizedBox(height: 40),
            if (_mode == _FocusMode.pomodoro) _buildPomodoro() else _buildStopwatch(),
            const SizedBox(height: 40),
            _buildSoundSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildPomodoro() {
    return Column(
      children: [
        Text(
          _onBreak ? 'Break' : 'Focus',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _onBreak ? Colors.green.shade600 : const Color(0xFF3E64FF),
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _formatMMSS(_pomodoroSecondsLeft),
          style: const TextStyle(
            fontSize: 56,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E2340),
          ),
        ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _RoundButton(
              icon: _pomodoroRunning ? Icons.pause : Icons.play_arrow,
              onTap: _togglePomodoro,
              filled: true,
            ),
            const SizedBox(width: 20),
            _RoundButton(icon: Icons.refresh, onTap: _resetPomodoro),
          ],
        ),
      ],
    );
  }

  Widget _buildStopwatch() {
    return Column(
      children: [
        Text(
          _formatMMSS(_stopwatchSeconds),
          style: const TextStyle(
            fontSize: 56,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E2340),
          ),
        ),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _RoundButton(
              icon: _stopwatchRunning ? Icons.pause : Icons.play_arrow,
              onTap: _toggleStopwatch,
              filled: true,
            ),
            const SizedBox(width: 20),
            _RoundButton(icon: Icons.stop, onTap: _stopAndSaveStopwatch),
          ],
        ),
      ],
    );
  }

  Widget _buildSoundSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Background sound (optional)',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _soundOptions.map((option) {
            final isActive = _soundPlaying && _selectedSound?.asset == option.asset;
            return ChoiceChip(
              label: Text(option.label),
              selected: isActive,
              onSelected: (_) => _toggleSound(option),
              selectedColor: const Color(0xFF3E64FF),
              labelStyle: TextStyle(color: isActive ? Colors.white : const Color(0xFF1E2340)),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  const _RoundButton({required this.icon, required this.onTap, this.filled = false});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? const Color(0xFF3E64FF) : Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Icon(
            icon,
            size: 30,
            color: filled ? Colors.white : const Color(0xFF1E2340),
          ),
        ),
      ),
    );
  }
}
