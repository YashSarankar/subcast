class CastDeviceModel {
  final String id;
  final String name;

  const CastDeviceModel({
    required this.id,
    required this.name,
  });

  factory CastDeviceModel.fromMap(Map<dynamic, dynamic> map) {
    return CastDeviceModel(
      id: map['id'] as String,
      name: map['name'] as String,
    );
  }
}
