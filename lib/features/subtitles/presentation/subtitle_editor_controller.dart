import 'package:flutter/foundation.dart';
import '../domain/subtitle_entry.dart';

class SubtitleEditorController extends ChangeNotifier {
  List<SubtitleEntry> _entries = [];
  int _activeIndex = -1;

  List<SubtitleEntry> get entries => List.unmodifiable(_entries);
  int get activeIndex => _activeIndex;

  void setEntries(List<SubtitleEntry> newEntries) {
    _entries = List.from(newEntries);
    _activeIndex = -1;
    notifyListeners();
  }

  void setActive(int index) {
    if (index >= -1 && index < _entries.length) {
      _activeIndex = index;
      notifyListeners();
    }
  }

  void updateActiveIndexByPosition(int ms) {
    final position = Duration(milliseconds: ms);
    int newIndex = -1;

    for (int i = 0; i < _entries.length; i++) {
      if (position >= _entries[i].start && position <= _entries[i].end) {
        newIndex = i;
        break;
      }
    }

    if (_activeIndex != newIndex) {
      _activeIndex = newIndex;
      notifyListeners();
    }
  }

  void updateText(int index, String text) {
    if (index >= 0 && index < _entries.length) {
      final entry = _entries[index];
      _entries[index] = SubtitleEntry(
        start: entry.start,
        end: entry.end,
        text: text,
      );
      notifyListeners();
    }
  }

  void updateStart(int index, Duration start) {
    if (index >= 0 && index < _entries.length) {
      final entry = _entries[index];
      _entries[index] = SubtitleEntry(
        start: start,
        end: entry.end,
        text: entry.text,
      );
      notifyListeners();
    }
  }

  void updateEnd(int index, Duration end) {
    if (index >= 0 && index < _entries.length) {
      final entry = _entries[index];
      _entries[index] = SubtitleEntry(
        start: entry.start,
        end: end,
        text: entry.text,
      );
      notifyListeners();
    }
  }

  void addSubtitle(SubtitleEntry subtitle) {
    _entries.add(subtitle);
    // Optional: Sort entries by start time
    _entries.sort((a, b) => a.start.compareTo(b.start));
    notifyListeners();
  }

  void deleteSubtitle(int index) {
    if (index >= 0 && index < _entries.length) {
      _entries.removeAt(index);
      if (_activeIndex == index) {
        _activeIndex = -1;
      } else if (_activeIndex > index) {
        _activeIndex--;
      }
      notifyListeners();
    }
  }
}
