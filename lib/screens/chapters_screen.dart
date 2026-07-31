import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/subjects_data.dart';
import '../models/subject.dart';
import '../models/chapter.dart';
import '../services/local_storage_service.dart';

class ChaptersScreen extends StatefulWidget {
  final Subject subject;

  const ChaptersScreen({super.key, required this.subject});

  @override
  State<ChaptersScreen> createState() => _ChaptersScreenState();
}

class _ChaptersScreenState extends State<ChaptersScreen> {
  final _storage = LocalStorageService();
  late final List<Chapter> _chapters;

  final Map<String, bool> _done = {};
  final Map<String, double> _hours = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _chapters = SubjectsData.chaptersBySubject[widget.subject.id] ?? [];
    _loadState();
  }

  Future<void> _loadState() async {
    for (final chapter in _chapters) {
      _done[chapter.id] = await _storage.isChapterDone(chapter.id);
      _hours[chapter.id] = await _storage.getChapterHours(chapter.id);
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _toggleDone(Chapter chapter, bool value) async {
    setState(() => _done[chapter.id] = value);
    await _storage.setChapterDone(chapter.id, value);
  }

  Future<void> _editHours(Chapter chapter) async {
    final controller = TextEditingController(
      text: _hours[chapter.id]?.toString() ?? '0',
    );
    final result = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hours studied — ${chapter.name}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(hintText: 'e.g. 1.5'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = double.tryParse(controller.text) ?? 0;
              Navigator.pop(context, value);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null) {
      setState(() => _hours[chapter.id] = result);
      await _storage.setChapterHours(chapter.id, result);
    }
  }

  Future<void> _openYoutube(Chapter chapter) async {
    final query = Uri.encodeComponent('${widget.subject.name} ${chapter.name} HSC');
    final uri = Uri.parse('https://www.youtube.com/results?search_query=$query');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open YouTube — check internet/app availability.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subject.name),
        backgroundColor: const Color(0xFFF7F8FC),
        foregroundColor: const Color(0xFF1E2340),
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF7F8FC),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: _chapters.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final chapter = _chapters[index];
                final isDone = _done[chapter.id] ?? false;
                final hours = _hours[chapter.id] ?? 0.0;

                return Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Row(
                      children: [
                        Checkbox(
                          value: isDone,
                          activeColor: widget.subject.color,
                          onChanged: (v) => _toggleDone(chapter, v ?? false),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _editHours(chapter),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  chapter.name,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1E2340),
                                    decoration: isDone
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${hours.toStringAsFixed(hours.truncateToDouble() == hours ? 0 : 1)}h studied · tap to edit',
                                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _openYoutube(chapter),
                          icon: const Icon(Icons.smart_display_outlined),
                          color: Colors.red.shade400,
                          tooltip: 'YouTube playlist',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
