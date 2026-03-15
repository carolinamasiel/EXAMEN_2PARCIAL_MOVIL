class Brand {
  final String id;
  final String code;
  final String name;

  Brand({
    required this.id,
    required this.code,
    required this.name,
  });

  factory Brand.fromMap(String id, Map<String, dynamic> map) {
    return Brand(
      id: id,
      code: map['code'] ?? '',
      name: map['name'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'name': name,
    };
  }
}