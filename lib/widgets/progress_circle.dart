import 'package:flutter/material.dart';

class ProgressCircle extends StatelessWidget {
  final int studiedMinutes;
  final int goalMinutes;
  final double size;

  const ProgressCircle({
    super.key,
    required this.studiedMinutes,
    required this.goalMinutes,
    this.size = 180,
  });

  @override
  Widget build(BuildContext context) {
    final progress =
        goalMinutes == 0 ? 0.0 : (studiedMinutes / goalMinutes).clamp(0.0, 1.0);
    final hours = studiedMinutes ~/ 60;
    final minutes = studiedMinutes % 60;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 12,
              backgroundColor: const Color(0xFFE5E8F7),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF3E64FF)),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E2340),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${(progress * 100).round()}% of goal',
                style: const TextStyle(fontSize: 12, color: Color(0xFF8A8FA8)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
