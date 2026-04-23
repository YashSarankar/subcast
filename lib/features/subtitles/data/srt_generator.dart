import '../domain/subtitle_entry.dart';

class SrtGenerator {
  String generateSrt(List<SubtitleEntry> subtitles) {
    final buffer = StringBuffer();

    for (int i = 0; i < subtitles.length; i++) {
      final entry = subtitles[i];
      final index = i + 1;
      
      final start = _formatDuration(entry.start);
      final end = _formatDuration(entry.end);

      buffer.writeln(index);
      buffer.writeln('$start --> $end');
      buffer.writeln(entry.text);
      buffer.writeln(); // Blank line between entries
    }

    return buffer.toString().trimRight();
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final milliseconds = (d.inMilliseconds % 1000).toString().padLeft(3, '0');

    return '$hours:$minutes:$seconds,$milliseconds';
  }
}
