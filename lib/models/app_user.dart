class AppUser {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String? stationId;
  final bool isActive;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.stationId,
    required this.isActive,
  });

  bool get isAdmin => role == 'admin';
  bool get isStationUser => role == 'station';

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) {
    return AppUser(
      uid: uid,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'station',
      stationId: data['stationId'],
      isActive: data['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'stationId': stationId,
      'isActive': isActive,
    };
  }
}
