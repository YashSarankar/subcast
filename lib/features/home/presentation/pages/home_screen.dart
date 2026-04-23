import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../features/casting/presentation/cast_controller.dart';
import '../../../../features/casting/presentation/widgets/cast_control_bar.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Listen for Casting Errors
    ref.listen<CastState>(castControllerProvider, (previous, next) {
      if (next.status == CastStatus.error && next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'Dismiss',
              textColor: Colors.white,
              onPressed: () => ref.read(castControllerProvider.notifier).clearError(),
            ),
          ),
        );
      }
    });

    final castState = ref.watch(castControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SubCast'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              castState.selectedDevice != null
                  ? Icons.cast_connected
                  : Icons.cast,
              color: castState.selectedDevice != null ? Colors.blue : null,
            ),
            onPressed: () => _showDiscoverySheet(context, ref),
          ),
        ],
      ),
      body: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return Opacity(
            opacity: value,
            child: Transform.translate(
              offset: Offset(0, 30 * (1 - value)),
              child: child,
            ),
          );
        },
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.movie_filter_outlined, size: 80, color: Colors.deepPurple),
                    const SizedBox(height: 24),
                    const Text(
                      'Welcome to SubCast',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Professional Subtitle Casting',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                    const SizedBox(height: 40),
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      alignment: WrapAlignment.center,
                      children: [
                        _HomeCard(
                          icon: Icons.video_library,
                          label: 'Pick Media',
                          onTap: () => context.push('/media'),
                        ),
                        _HomeCard(
                          icon: Icons.edit_note,
                          label: 'Subtitle Editor',
                          onTap: () => context.push('/editor'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const CastControlBar(),
          ],
        ),
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _HomeCard({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.deepPurple.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.deepPurple.withOpacity(0.1)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: Colors.deepPurple),
            const SizedBox(height: 12),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

extension _HomeScreenMethods on HomeScreen {
  void _showDiscoverySheet(BuildContext context, WidgetRef ref) {
    ref.read(castControllerProvider.notifier).startDiscovery();

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final state = ref.watch(castControllerProvider);

            return Container(
              padding: const EdgeInsets.all(16),
              height: 300,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Select Device',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (state.isDiscoverying)
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                  const Divider(),
                  Expanded(
                    child: state.devices.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.wifi_find, size: 48, color: Colors.grey[400]),
                                const SizedBox(height: 12),
                                Text(
                                  state.isDiscoverying ? 'Searching for TVs...' : 'No devices found',
                                  style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Ensure your TV and phone are on the same WiFi',
                                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: state.devices.length,
                            itemBuilder: (context, index) {
                              final device = state.devices[index];
                              final isSelected =
                                  state.selectedDevice?.id == device.id;

                              return ListTile(
                                leading: Icon(
                                  Icons.tv,
                                  color: isSelected ? Colors.blue : null,
                                ),
                                title: Text(device.name),
                                trailing: isSelected
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.blue,
                                      )
                                    : null,
                                onTap: () {
                                  ref
                                      .read(castControllerProvider.notifier)
                                      .connect(device);
                                  Navigator.pop(context);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      ref.read(castControllerProvider.notifier).stopDiscovery();
    });
  }
}
