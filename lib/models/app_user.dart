class AppUser {
  final String uid;
  final String name;
  final String email;
  final String role; // admin | station
  final String? stationId;
  final bool isActive;

  AppUser({required this.uid, required this.name, required this.email, required this.role, this.stationId, required this.isActive});

  bool get isAdmin => role == 'admin';
  bool get isStation => role == 'station';

  factory AppUser.fromMap(String uid, Map<String, dynamic> data) => AppUser(
        uid: uid,
        name: data['name'] ?? '',
        email: data['email'] ?? '',
        role: data['role'] ?? 'station',
        stationId: data['stationId'],
        isActive: data['isActive'] ?? true,
      );
}
