import '../domain/subtitle_entry.dart';

class SubtitleConverter {
  String convertToWebVtt(SubtitleFile file) {
    final buffer = StringBuffer();
    buffer.writeln('WEBVTT');
    buffer.writeln();

    for (final entry in file.entries) {
      final start = _formatDuration(entry.start);
      final end = _formatDuration(entry.end);
      
      buffer.writeln('$start --> $end');
      buffer.writeln(entry.text);
      buffer.writeln();
    }

    return buffer.toString();
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    final milliseconds = (duration.inMilliseconds % 1000).toString().padLeft(3, '0');

    return '$hours:$minutes:$seconds.$milliseconds';
  }
}
