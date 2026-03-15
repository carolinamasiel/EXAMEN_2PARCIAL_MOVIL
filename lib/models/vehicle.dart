class Vehicle {
  final String id;
  final String code;
  final String plate;
  final String modelId;
  final String description;
  final String fuelType;
  final String vehicleType;

  Vehicle({
    required this.id,
    required this.code,
    required this.plate,
    required this.modelId,
    required this.description,
    required this.fuelType,
    required this.vehicleType,
  });

  factory Vehicle.fromMap(String id, Map<String, dynamic> map) {
    return Vehicle(
      id: id,
      code: map['code'] ?? '',
      plate: map['plate'] ?? '',
      modelId: map['modelId'] ?? '',
      description: map['description'] ?? '',
      fuelType: map['fuelType'] ?? '',
      vehicleType: map['vehicleType'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'plate': plate,
      'modelId': modelId,
      'description': description,
      'fuelType': fuelType,
      'vehicleType': vehicleType,
    };
  }
}