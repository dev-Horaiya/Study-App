import 'dart:async';
import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _storage = LocalStorageService();
  final _controller = TextEditingController();
  Timer? _debounce;

  Map<String, String> _pastNotes = {};
  bool _loading = true;
  bool _saved = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final today = await _storage.getNoteFor(DateTime.now());
    final all = await _storage.getAllNotes();
    all.remove(LocalStorageService.dateKeyFor(DateTime.now()));
    if (!mounted) return;
    setState(() {
      _controller.text = today;
      _pastNotes = all;
      _loading = false;
    });
  }

  void _onChanged(String value) {
    setState(() => _saved = false);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      await _storage.setNoteFor(DateTime.now(), value);
      if (mounted) setState(() => _saved = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sortedDates = _pastNotes.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        backgroundColor: const Color(0xFFF7F8FC),
        foregroundColor: const Color(0xFF1E2340),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                _saved ? 'Saved' : 'Saving…',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ),
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF7F8FC),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    "Today's thoughts",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(14),
                    child: TextField(
                      controller: _controller,
                      onChanged: _onChanged,
                      maxLines: 8,
                      minLines: 5,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'What did you study, how did it go, what to fix tomorrow…',
                      ),
                      style: const TextStyle(fontSize: 15, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (sortedDates.isNotEmpty) ...[
                    Text(
                      'Past entries',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...sortedDates.map((key) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  key,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF3E64FF),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _pastNotes[key] ?? '',
                                  style: const TextStyle(fontSize: 14, height: 1.4),
                                ),
                              ],
                            ),
                          ),
                        )),
                  ],
                ],
              ),
            ),
    );
  }
}
