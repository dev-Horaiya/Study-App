import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/subjects_data.dart';
import '../models/subject.dart';
import '../models/chapter.dart';

class ClassesScreen extends StatelessWidget {
  const ClassesScreen({super.key});

  Future<void> _openPlaylist(BuildContext context, Subject subject, Chapter chapter) async {
    final uri = chapter.youtubeUrl != null
        ? Uri.parse(chapter.youtubeUrl!)
        : Uri.parse(
            'https://www.youtube.com/results?search_query=${Uri.encodeComponent('${subject.name} ${chapter.name} HSC')}',
          );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open YouTube.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Classes'),
        backgroundColor: const Color(0xFFF7F8FC),
        foregroundColor: const Color(0xFF1E2340),
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF7F8FC),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: SubjectsData.subjects.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final subject = SubjectsData.subjects[index];
            final chapters = SubjectsData.chaptersBySubject[subject.id] ?? [];

            return Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: subject.color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(subject.icon, color: subject.color, size: 20),
                  ),
                  title: Text(
                    subject.name,
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1E2340)),
                  ),
                  subtitle: Text('${chapters.length} chapters', style: const TextStyle(fontSize: 12)),
                  children: chapters.map((chapter) {
                    return ListTile(
                      title: Text(chapter.name, style: const TextStyle(fontSize: 14)),
                      trailing: TextButton.icon(
                        onPressed: () => _openPlaylist(context, subject, chapter),
                        icon: const Icon(Icons.play_arrow_rounded, size: 18),
                        label: const Text('Watch Playlist'),
                        style: TextButton.styleFrom(foregroundColor: Colors.red.shade400),
                      ),
                    );
                  }).toList(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
