import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/state/providers/device_list_provider.dart';
import '../../../../core/state/providers/cast_service_provider.dart';

class DeviceScreen extends ConsumerWidget {
  const DeviceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devicesAsync = ref.watch(deviceListProvider);
    final castService = ref.read(castServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Screen'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(deviceListProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: devicesAsync.when(
        data: (devices) => devices.isEmpty
            ? const Center(child: Text('No devices found'))
            : ListView.builder(
                itemCount: devices.length,
                itemBuilder: (context, index) {
                  final device = devices[index];
                  return ListTile(
                    title: Text(device.name),
                    subtitle: Text('Type: ${device.type.name}'),
                    trailing: device.isConnected
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : null,
                    onTap: () async {
                      // Attempt to connect
                      await castService.connect(device);
                      // Refresh the list to show connection status
                      ref.invalidate(deviceListProvider);
                    },
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
