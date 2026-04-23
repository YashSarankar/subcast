import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../features/casting/domain/cast_service.dart';
import 'cast_service_provider.dart';

final deviceListProvider = FutureProvider<List<Device>>((ref) async {
  final castService = ref.read(castServiceProvider);
  // Initialize if not already done (though in a real app this might be handled globally)
  await castService.initialize();
  return await castService.discoverDevices();
});
