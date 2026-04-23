import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/subtitles/data/srt_generator.dart';
import '../../services/file_service.dart';

final srtGeneratorProvider = Provider((ref) => SrtGenerator());
final fileServiceProvider = Provider((ref) => FileService());
