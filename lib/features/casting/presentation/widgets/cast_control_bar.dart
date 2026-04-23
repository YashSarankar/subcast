import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../cast_controller.dart';
import 'subtitle_selector_sheet.dart';

class CastControlBar extends ConsumerWidget {
  const CastControlBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(castControllerProvider);

    if (!state.isCasting) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.deepPurple,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Device Info
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Casting to:',
                    style: TextStyle(color: Colors.white70, fontSize: 10),
                  ),
                  Text(
                    state.selectedDevice?.name ?? 'Unknown Device',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // Controls
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Subtitle Selector Button
                IconButton(
                  icon: const Icon(Icons.subtitles, color: Colors.white),
                  onPressed: () => showSubtitleSelector(context),
                  tooltip: 'Select Subtitles',
                ),
                IconButton(
                  icon: const Icon(Icons.replay_10, color: Colors.white),
                  onPressed: () => ref.read(castControllerProvider.notifier).seekRelative(-10000),
                ),
                IconButton(
                  icon: Icon(
                    state.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                    color: Colors.white,
                    size: 32,
                  ),
                  onPressed: () {
                    final notifier = ref.read(castControllerProvider.notifier);
                    if (state.isPlaying) {
                      notifier.pause();
                    } else {
                      notifier.resume();
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.forward_10, color: Colors.white),
                  onPressed: () => ref.read(castControllerProvider.notifier).seekRelative(10000),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.stop_circle_outlined, color: Colors.redAccent),
                  onPressed: () => ref.read(castControllerProvider.notifier).stop(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
