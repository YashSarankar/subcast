import 'subtitle_entry.dart';

class SubtitleValidator {
  String? validateEntries(List<SubtitleEntry> entries) {
    if (entries.isEmpty) return 'At least one subtitle is required';

    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];

      // Rule: No negative durations
      if (entry.start.isNegative || entry.end.isNegative) {
        return 'Subtitle $i has negative duration';
      }

      // Rule: Start < End
      if (entry.start >= entry.end) {
        return 'Subtitle $i: Start time must be before end time';
      }

      // Rule: No empty text
      if (entry.text.trim().isEmpty) {
        return 'Subtitle $i has no text';
      }

      // Rule: No overlaps (if sorted)
      if (i > 0) {
        final prevEntry = entries[i - 1];
        if (entry.start < prevEntry.end) {
          return 'Subtitle $i overlaps with the previous subtitle';
        }
      }
    }

    return null; // Valid
  }

  bool isValidSubtitle(SubtitleFile file) {
    return validateEntries(file.entries) == null;
  }

  List<SubtitleEntry> previewFirstEntries(SubtitleFile file, int count) {
    if (file.entries.isEmpty) return [];
    
    final actualCount = count > file.entries.length ? file.entries.length : count;
    return file.entries.sublist(0, actualCount);
  }
}
