import 'package:flutter/material.dart';
import '../data/subjects_data.dart';
import '../models/subject.dart';
import 'chapters_screen.dart';
import 'classes_screen.dart';

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
        backgroundColor: const Color(0xFFF7F8FC),
        foregroundColor: const Color(0xFF1E2340),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Classes (YouTube playlists)',
            icon: const Icon(Icons.smart_display_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ClassesScreen()),
            ),
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF7F8FC),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: SubjectsData.subjects.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final subject = SubjectsData.subjects[index];
          return _SubjectTile(subject: subject);
        },
      ),
    );
  }
}

class _SubjectTile extends StatelessWidget {
  final Subject subject;

  const _SubjectTile({required this.subject});

  @override
  Widget build(BuildContext context) {
    final chapterCount = SubjectsData.chaptersBySubject[subject.id]?.length ?? 0;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ChaptersScreen(subject: subject)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: subject.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(subject.icon, color: subject.color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E2340),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$chapterCount chapters',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFFB0B4CC)),
            ],
          ),
        ),
      ),
    );
  }
}
