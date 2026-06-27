class Station {
  final String id;
  final String code;
  final String name;
  final bool isActive;

  Station({required this.id, required this.code, required this.name, required this.isActive});

  factory Station.fromMap(String id, Map<String, dynamic> data) => Station(
        id: id,
        code: data['code'] ?? id,
        name: data['name'] ?? '',
        isActive: data['isActive'] ?? true,
      );
}
