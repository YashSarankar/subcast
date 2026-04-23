import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../cast_controller.dart';

class SubtitleSelectorSheet extends ConsumerWidget {
  const SubtitleSelectorSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(castControllerProvider);
    final tracks = state.availableTracks;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Subtitles',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Divider(),
          if (tracks.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: Text('No subtitle tracks available')),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              itemCount: tracks.length,
              itemBuilder: (context, index) {
                final track = tracks[index];
                final isSelected = state.activeTrack?.id == track.id;

                return ListTile(
                  leading: Icon(
                    Icons.subtitles,
                    color: isSelected ? Colors.blue : Colors.grey,
                  ),
                  title: Text(track.label),
                  subtitle: Text(track.language.toUpperCase()),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: Colors.blue)
                      : null,
                  onTap: () {
                    ref
                        .read(castControllerProvider.notifier)
                        .switchSubtitle(track);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          const SizedBox(height: 10),
          // Option for custom upload could go here
          ListTile(
            leading: const Icon(
              Icons.add_circle_outline,
              color: Colors.deepPurple,
            ),
            title: const Text('Add Custom Subtitle'),
            onTap: () {
              // Handle file picker and conversion logic
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

void showSubtitleSelector(BuildContext context) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => const SubtitleSelectorSheet(),
  );
}
