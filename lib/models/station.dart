class StationModel {
  final String id;
  final String stationCode;
  final String stationName;
  final bool isActive;

  StationModel({
    required this.id,
    required this.stationCode,
    required this.stationName,
    required this.isActive,
  });

  factory StationModel.fromMap(String id, Map<String, dynamic> data) {
    return StationModel(
      id: id,
      stationCode: data['stationCode'] ?? id,
      stationName: data['stationName'] ?? '',
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'stationCode': stationCode,
      'stationName': stationName,
      'isActive': isActive,
    };
  }
}
