import 'dart:io';
import '../domain/subtitle_entry.dart';

class SrtParser {
  static final RegExp _timestampRegex = RegExp(
    r'(\d{2}):(\d{2}):(\d{2}),(\d{3}) --> (\d{2}):(\d{2}):(\d{2}),(\d{3})',
  );

  Future<SubtitleFile> parseSrt(File file) async {
    final lines = await file.readAsLines();
    final List<SubtitleEntry> entries = [];
    
    int i = 0;
    while (i < lines.length) {
      String line = lines[i].trim();
      
      // Skip empty lines or index lines
      if (line.isEmpty || int.tryParse(line) != null) {
        i++;
        continue;
      }

      // Check if this is a timestamp line
      final match = _timestampRegex.firstMatch(line);
      if (match != null) {
        final start = _parseDuration(
          match.group(1)!,
          match.group(2)!,
          match.group(3)!,
          match.group(4)!,
        );
        final end = _parseDuration(
          match.group(5)!,
          match.group(6)!,
          match.group(7)!,
          match.group(8)!,
        );

        i++;
        final List<String> textLines = [];
        // Read text lines until empty line or end of file
        while (i < lines.length && lines[i].trim().isNotEmpty) {
          textLines.add(lines[i].trim());
          i++;
        }

        if (textLines.isNotEmpty) {
          entries.add(SubtitleEntry(
            start: start,
            end: end,
            text: textLines.join('\n'),
          ));
        }
      } else {
        // Skip unknown/malformed lines
        i++;
      }
    }

    return SubtitleFile(
      fileName: file.path.split(Platform.pathSeparator).last,
      entries: entries,
    );
  }

  Duration _parseDuration(String h, String m, String s, String ms) {
    return Duration(
      hours: int.parse(h),
      minutes: int.parse(m),
      seconds: int.parse(s),
      milliseconds: int.parse(ms),
    );
  }
}
