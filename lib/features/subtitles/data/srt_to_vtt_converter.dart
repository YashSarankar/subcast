import 'dart:io';
import '../domain/subtitle_entry.dart';

class SrtToVttConverter {
  /// Converts a [SubtitleFile] model directly to a WebVTT string.
  String convertToVtt(SubtitleFile file) {
    final buffer = StringBuffer();
    buffer.writeln('WEBVTT');
    buffer.writeln();

    for (final entry in file.entries) {
      final start = _formatDurationForVtt(entry.start);
      final end = _formatDurationForVtt(entry.end);
      
      buffer.writeln('$start --> $end');
      buffer.writeln(entry.text);
      buffer.writeln();
    }

    return buffer.toString().trimRight();
  }

  /// Formats duration to HH:mm:ss.SSS (Note the DOT for VTT)
  String _formatDurationForVtt(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final milliseconds = (d.inMilliseconds % 1000).toString().padLeft(3, '0');

    return '$hours:$minutes:$seconds.$milliseconds';
  }

  /// Helper to save VTT content to a temporary file for Chromecast hosting.
  Future<File> saveAsTempVtt(String content, String path) async {
    final file = File(path);
    return await file.writeAsString(content);
  }
}
