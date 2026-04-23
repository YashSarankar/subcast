import 'package:flutter_riverpod/legacy.dart';
import '../../../features/subtitles/presentation/subtitle_editor_controller.dart';

final subtitleEditorProvider = ChangeNotifierProvider<SubtitleEditorController>(
  (ref) {
    return SubtitleEditorController();
  },
);
