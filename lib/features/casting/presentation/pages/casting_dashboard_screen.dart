import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../cast_controller.dart';
import '../widgets/cast_mini_player.dart';
import '../widgets/cast_control_bar.dart';

class CastingDashboardScreen extends ConsumerWidget {
  const CastingDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final castState = ref.watch(castControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Casting Dashboard'),
        actions: [
          IconButton(
            icon: Icon(
              castState.selectedDevice != null ? Icons.cast_connected : Icons.cast,
              color: castState.selectedDevice != null ? Colors.blue : null,
            ),
            onPressed: () {}, // Discovery handled elsewhere
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Video Player Area (Flip Logic)
            if (castState.isCasting)
              const CastMiniPlayer()
            else
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.play_circle_outline, color: Colors.white54, size: 48),
                      SizedBox(height: 8),
                      Text('Local Preview Active', style: TextStyle(color: Colors.white54)),
                    ],
                  ),
                ),
              ),
            
            const SizedBox(height: 24),
            
            // 2. Media Info
            const Text(
              'Now Playing:',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const Text(
              'Sample Movie - Full HD',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            
            const Spacer(),
            
            // 3. Instruction
            if (!castState.isCasting)
              const Center(
                child: Text(
                  'Tap the cast icon to start playing on TV',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: const CastControlBar(),
    );
  }
}
