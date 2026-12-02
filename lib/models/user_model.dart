/// Role pengguna aplikasi.
enum UserRole {
  admin,
  participant;

  String get label => this == UserRole.admin ? 'Admin' : 'Participant';

  /// Konversi dari nilai String di database ("admin" / "participant").
  static UserRole fromString(String? value) {
    return value == 'admin' ? UserRole.admin : UserRole.participant;
  }

  String get value => name;
}

/// Data profil pengguna.
///
/// Disimpan pada collection `users/{uid}` di Firestore (Phase 3).
class UserModel {
  final String uid;
  final String displayName;
  final String email;
  final String phone;
  final UserRole role;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.phone,
    required this.role,
    required this.createdAt,
  });

  /// Inisial nama untuk ditampilkan di avatar.
  String get initials {
    final List<String> parts = displayName
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  UserModel copyWith({
    String? uid,
    String? displayName,
    String? email,
    String? phone,
    UserRole? role,
    DateTime? createdAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Konversi ke Map untuk disimpan ke Firestore (dipakai di Phase 3).
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'displayName': displayName,
      'email': email,
      'phone': phone,
      'role': role.value,
      'createdAt': createdAt,
    };
  }
}
