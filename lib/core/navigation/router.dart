import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/presentation/pages/home_screen.dart';
import '../../features/device_discovery/presentation/pages/device_screen.dart';
import '../../features/media_picker/presentation/pages/media_picker_screen.dart';
import '../../features/subtitles/presentation/pages/subtitle_picker_screen.dart';
import '../../features/casting/presentation/pages/cast_screen.dart';
import '../../features/subtitles/presentation/pages/subtitle_editor_screen.dart';

final GoRouter router = GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(
      path: '/home',
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/devices',
      name: 'devices',
      builder: (context, state) => const DeviceScreen(),
    ),
    GoRoute(
      path: '/media',
      name: 'media',
      builder: (context, state) => const MediaPickerScreen(),
    ),
    GoRoute(
      path: '/subtitles',
      name: 'subtitles',
      builder: (context, state) => const SubtitlePickerScreen(),
    ),
    GoRoute(
      path: '/cast',
      name: 'cast',
      builder: (context, state) => const CastScreen(),
    ),
    GoRoute(
      path: '/editor',
      name: 'editor',
      builder: (context, state) => const SubtitleEditorScreen(),
    ),
  ],
);
