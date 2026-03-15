class CarModel {
  final String id;
  final String code;
  final String name;
  final String brandId;

  CarModel({
    required this.id,
    required this.code,
    required this.name,
    required this.brandId,
  });

  factory CarModel.fromMap(String id, Map<String, dynamic> map) {
    return CarModel(
      id: id,
      code: map['code'] ?? '',
      name: map['name'] ?? '',
      brandId: map['brandId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'name': name,
      'brandId': brandId,
    };
  }
}