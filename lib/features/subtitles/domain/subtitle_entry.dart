class SubtitleEntry {
  final Duration start;
  final Duration end;
  final String text;

  const SubtitleEntry({
    required this.start,
    required this.end,
    required this.text,
  });
}

class SubtitleFile {
  final String fileName;
  final List<SubtitleEntry> entries;

  const SubtitleFile({
    this.fileName = 'Untitled',
    required this.entries,
  });
}
