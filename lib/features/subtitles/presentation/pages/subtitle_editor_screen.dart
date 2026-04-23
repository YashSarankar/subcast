import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../../core/state/providers/subtitle_editor_provider.dart';
import '../../../../core/state/providers/video_state_providers.dart';
import '../../../../core/state/providers/subtitle_export_providers.dart';
import '../../../../core/services/local_media_server.dart';
import '../../../../features/casting/presentation/cast_controller.dart';
import '../../domain/subtitle_entry.dart';
import '../../domain/subtitle_validator.dart';
import '../../data/subtitle_converter.dart';
import '../../../casting/domain/cast_subtitle_track.dart';

class SubtitleEditorScreen extends ConsumerStatefulWidget {
  const SubtitleEditorScreen({super.key});

  @override
  ConsumerState<SubtitleEditorScreen> createState() =>
      _SubtitleEditorScreenState();
}

class _SubtitleEditorScreenState extends ConsumerState<SubtitleEditorScreen> {
  final ScrollController _scrollController = ScrollController();
  final SubtitleValidator _validator = SubtitleValidator();
  final LocalMediaServer _server = LocalMediaServer();
  int _lastActiveIndex = -1;
  bool _isExporting = false;
  bool _isCasting = false;

  @override
  void dispose() {
    _scrollController.dispose();
    _server.stop();
    super.dispose();
  }

  Future<void> _handleCast() async {
    final controller = ref.read(subtitleEditorProvider);
    final castState = ref.read(castControllerProvider);

    if (castState.selectedDevice == null) {
      _showError(context, 'Please connect to a Chromecast first');
      return;
    }

    final validationError = _validator.validateEntries(controller.entries);
    if (validationError != null) {
      _showError(context, validationError);
      return;
    }

    setState(() => _isCasting = true);

    try {
      // 1. Convert to VTT
      final converter = SubtitleConverter();
      final vttContent = converter.convertToWebVtt(
        SubtitleFile(entries: controller.entries),
      );

      // 2. Start Server
      // For this demo, we assume a local video path is stored in a provider.
      // If none, we'll use a placeholder URL for testing.
      const String videoPath =
          '/storage/emulated/0/Download/video.mp4'; // Placeholder

      await _server.start(videoPath, vttContent);
      final baseUrl = await _server.getServerUrl();

      if (baseUrl != null) {
        final videoUrl = '$baseUrl/video.mp4';
        final subtitleUrl = '$baseUrl/subtitle.vtt';

        // 3. Trigger Cast with the new multi-track support
        final customTrack = CastSubtitleTrack(
          id: 'custom_edited',
          label: 'Edited Subtitles',
          url: subtitleUrl,
          language: 'en',
        );

        await ref.read(castControllerProvider.notifier).castMedia(
              videoUrl: videoUrl,
              tracks: [customTrack],
              initialTrack: customTrack,
            );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Casting to TV...'),
              backgroundColor: Colors.blue,
            ),
          );
        }
      }
    } catch (e) {
      _showError(context, 'Casting failed: $e');
    } finally {
      if (mounted) setState(() => _isCasting = false);
    }
  }

  // ... (rest of the methods: _scrollToIndex, _handleExport, _showDeleteConfirmation, etc.)

  void _scrollToIndex(int index) {
    if (index < 0) return;
    const double itemHeight = 85.0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          index * itemHeight,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  Future<void> _handleExport() async {
    final controller = ref.read(subtitleEditorProvider);
    final entries = controller.entries;
    final validationError = _validator.validateEntries(entries);
    if (validationError != null) {
      _showError(context, validationError);
      return;
    }
    setState(() => _isExporting = true);
    try {
      final generator = ref.read(srtGeneratorProvider);
      final fileService = ref.read(fileServiceProvider);
      final srtContent = generator.generateSrt(entries);
      final resultPath = await fileService.saveSrtFile(
        srtContent,
        'SubCast_Export',
      );
      if (resultPath != null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Exported successfully to: $resultPath'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        _showError(context, 'Failed to export. Check permissions.');
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(videoPositionProvider, (previous, current) {
      final controller = ref.read(subtitleEditorProvider);
      controller.updateActiveIndexByPosition(current);
    });

    final controller = ref.watch(subtitleEditorProvider);
    final entries = controller.entries;

    if (controller.activeIndex != _lastActiveIndex) {
      _lastActiveIndex = controller.activeIndex;
      if (_lastActiveIndex != -1) {
        _scrollToIndex(_lastActiveIndex);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Subtitle Timeline'),
        centerTitle: true,
        actions: [
          // Cast Button
          if (_isCasting)
            const Padding(
              padding: EdgeInsets.all(12.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.cast),
              onPressed: entries.isEmpty ? null : _handleCast,
              tooltip: 'Cast to TV',
            ),
          // Export Button
          if (_isExporting)
            const Padding(
              padding: EdgeInsets.all(12.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.file_upload),
              onPressed: entries.isEmpty ? null : _handleExport,
              tooltip: 'Export SRT',
            ),
        ],
      ),
      body: entries.isEmpty
          ? const Center(child: Text('No subtitles found. Add one!'))
          : ListView.builder(
              controller: _scrollController,
              itemCount: entries.length,
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemBuilder: (context, index) {
                final entry = entries[index];
                final isActive = controller.activeIndex == index;

                return Container(
                  key: ValueKey('subtitle_$index'),
                  color: isActive ? Colors.deepPurple.withOpacity(0.1) : null,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 120,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _TimeRow(
                              label: 'Start:',
                              time: entry.start,
                              onEdit: () => _showEditTimeDialog(
                                context,
                                ref,
                                index,
                                true,
                              ),
                            ),
                            _TimeRow(
                              label: 'End:  ',
                              time: entry.end,
                              onEdit: () => _showEditTimeDialog(
                                context,
                                ref,
                                index,
                                false,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Subtitle text...',
                          ),
                          controller: TextEditingController(text: entry.text)
                            ..selection = TextSelection.fromPosition(
                              TextPosition(offset: entry.text.length),
                            ),
                          onChanged: (newText) =>
                              controller.updateText(index, newText),
                          onTap: () => controller.setActive(index),
                          maxLines: null,
                          style: TextStyle(
                            fontWeight: isActive
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                          size: 20,
                        ),
                        onPressed: () =>
                            _showDeleteConfirmation(context, ref, index),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final currentPos = ref.read(videoPositionProvider);
          final newEntry = SubtitleEntry(
            start: Duration(milliseconds: currentPos),
            end: Duration(milliseconds: currentPos + 2000),
            text: 'New Subtitle',
          );

          ref.read(subtitleEditorProvider).addSubtitle(newEntry);
          _scrollToBottom();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Subtitle?'),
        content: const Text(
          'Are you sure you want to remove this subtitle entry?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(subtitleEditorProvider).deleteSubtitle(index);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showEditTimeDialog(
    BuildContext context,
    WidgetRef ref,
    int index,
    bool isStart,
  ) {
    final controller = ref.read(subtitleEditorProvider);
    final entry = controller.entries[index];
    final initialMs = isStart
        ? entry.start.inMilliseconds
        : entry.end.inMilliseconds;
    final textController = TextEditingController(text: initialMs.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isStart ? 'Edit Start Time' : 'Edit End Time'),
        content: TextField(
          controller: textController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Milliseconds'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newMs = int.tryParse(textController.text);
              if (newMs == null || newMs < 0) {
                _showError(context, 'Invalid time value');
                return;
              }
              final newDuration = Duration(milliseconds: newMs);
              if (isStart && newDuration >= entry.end) {
                _showError(context, 'Start time must be less than end time');
                return;
              }
              if (!isStart && newDuration <= entry.start) {
                _showError(context, 'End time must be greater than start time');
                return;
              }
              if (isStart) {
                controller.updateStart(index, newDuration);
              } else {
                controller.updateEnd(index, newDuration);
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}

class _TimeRow extends StatelessWidget {
  final String label;
  final Duration time;
  final VoidCallback onEdit;
  const _TimeRow({
    required this.label,
    required this.time,
    required this.onEdit,
  });
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onEdit,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2.0),
        child: Row(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
            const SizedBox(width: 4),
            Text(
              _formatDuration(time),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
            const Icon(Icons.edit, size: 10, color: Colors.deepPurple),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
