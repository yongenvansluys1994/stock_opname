class User {
  final int id;
  final String username;
  final String name;
  final String role;
  final bool isActive;
  final String? createdAt;
  final String? namaToko;

  User({
    required this.id,
    required this.username,
    required this.name,
    required this.role,
    required this.isActive,
    this.createdAt,
    this.namaToko,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int? ?? 0,
      username: (json['username'] as String?) ?? '',
      // Support both 'nama' (Laravel) and 'name' (legacy) fields
      name:
          (json['nama'] as String?) ??
          (json['name'] as String?) ??
          (json['username'] as String?) ??
          'Unknown',
      role: (json['role'] as String?) ?? 'pegawai',
      isActive: json['is_active'] == true || json['is_active'] == 1,
      createdAt: json['created_at'] as String?,
      namaToko: json['nama_toko'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'role': role,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt,
      'nama_toko': namaToko,
    };
  }

  String get roleLabel {
    switch (role) {
      case 'owner':
        return '👑 Owner';
      case 'admin':
        return '⭐ Admin';
      case 'pegawai':
        return '👤 Pegawai';
      default:
        return role;
    }
  }
}
