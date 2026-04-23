import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/casting/domain/cast_service.dart';
import '../../../platform/android_cast_service.dart';

// Provider for the CastService implementation
final castServiceProvider = Provider<CastService>((ref) {
  return AndroidCastService();
});
