import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../domain/cast_device_model.dart';
import '../domain/cast_subtitle_track.dart';

enum CastStatus { idle, connecting, connected, disconnected, error }

class CastState {
  final List<CastDeviceModel> devices;
  final CastDeviceModel? selectedDevice;
  final CastStatus status;
  final String? errorMessage;
  final List<CastSubtitleTrack> availableTracks;
  final CastSubtitleTrack? activeTrack;
  final bool isDiscoverying;
  final bool isCasting;
  final bool isPlaying;
  final int currentPositionMs;

  CastState({
    this.devices = const [],
    this.selectedDevice,
    this.status = CastStatus.idle,
    this.errorMessage,
    this.availableTracks = const [],
    this.activeTrack,
    this.isDiscoverying = false,
    this.isCasting = false,
    this.isPlaying = false,
    this.currentPositionMs = 0,
  });

  CastState copyWith({
    List<CastDeviceModel>? devices,
    CastDeviceModel? selectedDevice,
    CastStatus? status,
    String? errorMessage,
    List<CastSubtitleTrack>? availableTracks,
    CastSubtitleTrack? activeTrack,
    bool? isDiscoverying,
    bool? isCasting,
    bool? isPlaying,
    int? currentPositionMs,
    bool clearError = false,
  }) {
    return CastState(
      devices: devices ?? this.devices,
      selectedDevice: selectedDevice ?? this.selectedDevice,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      availableTracks: availableTracks ?? this.availableTracks,
      activeTrack: activeTrack ?? this.activeTrack,
      isDiscoverying: isDiscoverying ?? this.isDiscoverying,
      isCasting: isCasting ?? this.isCasting,
      isPlaying: isPlaying ?? this.isPlaying,
      currentPositionMs: currentPositionMs ?? this.currentPositionMs,
    );
  }
}

class CastController extends StateNotifier<CastState> {
  static const _channel = MethodChannel('subcast/cast');
  static const _eventChannel = EventChannel('subcast/cast_events');
  StreamSubscription? _subscription;
  String? _lastVideoUrl;

  CastController() : super(CastState()) {
    _initSessionListener();
  }

  void _initSessionListener() {
    _subscription = _eventChannel.receiveBroadcastStream().listen((data) {
      final statusStr = data['status'] as String;
      final deviceName = data['deviceName'] as String?;
      final errorMsg = data['error'] as String?;

      CastStatus newStatus;
      switch (statusStr) {
        case 'CONNECTING':
          newStatus = CastStatus.connecting;
          break;
        case 'CONNECTED':
          newStatus = CastStatus.connected;
          break;
        case 'DISCONNECTED':
          newStatus = CastStatus.disconnected;
          break;
        case 'ERROR':
          newStatus = CastStatus.error;
          break;
        default:
          newStatus = CastStatus.idle;
      }

      state = state.copyWith(
        status: newStatus,
        errorMessage: errorMsg,
        isCasting: newStatus == CastStatus.connected,
        selectedDevice: deviceName != null
            ? CastDeviceModel(id: 'active', name: deviceName)
            : null,
      );
    });
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> startDiscovery() async {
    state = state.copyWith(isDiscoverying: true);
    try {
      final List<dynamic>? result = await _channel.invokeMethod(
        'startDiscovery',
      );
      if (result != null) {
        final devices = result
            .map(
              (item) => CastDeviceModel.fromMap(item as Map<dynamic, dynamic>),
            )
            .toList();
        state = state.copyWith(devices: devices, isDiscoverying: false);
      }
    } catch (e) {
      state = state.copyWith(
        isDiscoverying: false,
        status: CastStatus.error,
        errorMessage: "WiFi is turned off or unavailable.",
      );
    }
  }

  Future<void> connect(CastDeviceModel device) async {
    try {
      await _channel.invokeMethod('connectDevice', {'deviceId': device.id});
    } catch (e) {
      state = state.copyWith(
        status: CastStatus.error,
        errorMessage: "Failed to reach the TV.",
      );
    }
  }

  Future<void> castMedia({
    required String videoUrl,
    List<CastSubtitleTrack> tracks = const [],
    CastSubtitleTrack? initialTrack,
  }) async {
    try {
      _lastVideoUrl = videoUrl;
      state = state.copyWith(
        isPlaying: true,
        currentPositionMs: 0,
        availableTracks: tracks,
        activeTrack: initialTrack,
      );

      await _channel.invokeMethod('castMedia', {
        'videoUrl': videoUrl,
        'subtitleUrl': initialTrack?.url,
      });
    } catch (e) {
      state = state.copyWith(
        status: CastStatus.error,
        errorMessage: "Unable to cast this media.",
      );
    }
  }

  Future<void> switchSubtitle(CastSubtitleTrack track) async {
    if (_lastVideoUrl == null) return;
    state = state.copyWith(activeTrack: track);
    await _channel.invokeMethod('castMedia', {
      'videoUrl': _lastVideoUrl,
      'subtitleUrl': track.url,
    });
  }

  Future<void> pause() async => await _channel.invokeMethod('pause');
  Future<void> resume() async => await _channel.invokeMethod('resume');
  Future<void> seekTo(int positionMs) async =>
      await _channel.invokeMethod('seekTo', {'position': positionMs});
  Future<void> seekRelative(int offsetMs) async =>
      await seekTo((state.currentPositionMs + offsetMs).clamp(0, 36000000));

  Future<void> stop() async {
    await _channel.invokeMethod('stop');
    state = state.copyWith(
      isCasting: false,
      isPlaying: false,
      currentPositionMs: 0,
      status: CastStatus.idle,
      availableTracks: [],
      activeTrack: null,
      clearError: true,
    );
  }

  Future<void> stopDiscovery() async {
    await _channel.invokeMethod('stopDiscovery');
    state = state.copyWith(isDiscoverying: false);
  }
}

final castControllerProvider = StateNotifierProvider<CastController, CastState>(
  (ref) {
    return CastController();
  },
);
