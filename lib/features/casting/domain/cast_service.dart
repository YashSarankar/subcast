enum DeviceType {
  chromecast,
  android_tv,
  unknown,
}

class Device {
  final String id;
  final String name;
  final DeviceType type;
  final bool isConnected;

  Device({
    required this.id,
    required this.name,
    required this.type,
    this.isConnected = false,
  });
}

abstract class CastService {
  Future<void> initialize();
  Future<List<Device>> discoverDevices();
  Future<void> connect(Device device);
  Future<void> disconnect();
  Future<void> playMedia({
    required String videoUrl,
    String? subtitleUrl,
  });
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
}
