class Chapter {
  final String id;
  final String subjectId;
  final String name;
  final String? youtubeUrl;

  const Chapter({
    required this.id,
    required this.subjectId,
    required this.name,
    this.youtubeUrl,
  });
}
