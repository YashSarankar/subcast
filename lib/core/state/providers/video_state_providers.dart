import 'package:flutter_riverpod/legacy.dart';

// Tracks the current playback position in milliseconds
final videoPositionProvider = StateProvider<int>((ref) => 0);
