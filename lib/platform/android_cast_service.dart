import 'package:flutter/services.dart';
import '../features/casting/domain/cast_service.dart';

class AndroidCastService implements CastService {
  static const MethodChannel _channel = MethodChannel('subcast/cast');

  @override
  Future<void> initialize() async {
    await _channel.invokeMethod('initialize');
  }

  @override
  Future<List<Device>> discoverDevices() async {
    final List<dynamic>? devicesJson = await _channel.invokeMethod(
      'discoverDevices',
    );
    if (devicesJson == null) return [];

    return devicesJson.map((json) {
      return Device(
        id: json['id'],
        name: json['name'],
        type: _parseDeviceType(json['type']),
        isConnected: json['isConnected'] ?? false,
      );
    }).toList();
  }

  @override
  Future<void> connect(Device device) async {
    await _channel.invokeMethod('connectDevice', {'deviceId': device.id});
  }

  @override
  Future<void> disconnect() async {
    await _channel.invokeMethod('disconnect');
  }

  @override
  Future<void> playMedia({
    required String videoUrl,
    String? subtitleUrl,
  }) async {
    await _channel.invokeMethod('playMedia', {
      'videoUrl': videoUrl,
      'subtitleUrl': subtitleUrl,
    });
  }

  @override
  Future<void> pause() async {
    await _channel.invokeMethod('pause');
  }

  @override
  Future<void> resume() async {
    await _channel.invokeMethod('resume');
  }

  @override
  Future<void> stop() async {
    await _channel.invokeMethod('stop');
  }

  DeviceType _parseDeviceType(String? type) {
    switch (type) {
      case 'chromecast':
        return DeviceType.chromecast;
      case 'android_tv':
        return DeviceType.android_tv;
      default:
        return DeviceType.unknown;
    }
  }
}
