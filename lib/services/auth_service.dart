import 'dart:async';

import '../models/user_model.dart';
import '../utils/constants.dart';
import 'dummy_data.dart';

/// Service autentikasi (sementara memakai data dummy).
///
/// API sengaja dibuat mirip Firebase Authentication agar pada Phase 3
/// implementasinya cukup diganti tanpa mengubah banyak layar.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final StreamController<UserModel?> _controller =
      StreamController<UserModel?>.broadcast();

  /// Akun yang dibuat melalui halaman Register (hanya tersimpan di memori).
  final Map<String, UserModel> _registeredUsers = <String, UserModel>{};
  final Map<String, String> _registeredPasswords = <String, String>{};

  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  /// Stream status login, dipakai oleh `AuthWrapper`.
  Stream<UserModel?> authStateChanges() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));

    final String normalized = email.trim().toLowerCase();
    if (password.length < 6) {
      throw Exception('Password minimal 6 karakter.');
    }

    if (normalized == Constants.adminEmail &&
        password != Constants.adminPassword) {
      throw Exception('Password akun admin demo salah.');
    }
    if (normalized == Constants.participantEmail &&
        password != Constants.participantPassword) {
      throw Exception('Password akun participant demo salah.');
    }
    if (_registeredUsers.containsKey(normalized) &&
        _registeredPasswords[normalized] != password) {
      throw Exception('Password salah.');
    }

    final UserModel user;
    if (normalized == Constants.adminEmail) {
      user = DummyData.adminUser;
    } else if (_registeredUsers.containsKey(normalized)) {
      user = _registeredUsers[normalized]!;
    } else {
      // Email apa pun dapat masuk sebagai participant pada Phase 2.
      user = DummyData.participantUser.copyWith(
        email: normalized,
        displayName: _nameFromEmail(normalized),
      );
    }

    _currentUser = user;
    _controller.add(user);
    return user;
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));

    final String normalized = email.trim().toLowerCase();
    if (normalized == Constants.adminEmail ||
        _registeredUsers.containsKey(normalized)) {
      throw Exception('Email sudah terdaftar.');
    }

    _registeredUsers[normalized] = UserModel(
      uid: 'u_${DateTime.now().millisecondsSinceEpoch}',
      displayName: name.trim(),
      email: normalized,
      phone: phone.trim(),
      role: UserRole.participant,
      createdAt: DateTime.now(),
    );
    _registeredPasswords[normalized] = password;
  }

  Future<void> updateProfile({
    required String displayName,
    required String phone,
  }) async {
    final UserModel? user = _currentUser;
    if (user == null) return;

    await Future<void>.delayed(const Duration(milliseconds: 400));

    final UserModel updated = user.copyWith(
      displayName: displayName.trim(),
      phone: phone.trim(),
    );
    _currentUser = updated;
    if (_registeredUsers.containsKey(updated.email)) {
      _registeredUsers[updated.email] = updated;
    }
    _controller.add(updated);
  }

  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    _currentUser = null;
    _controller.add(null);
  }

  static String _nameFromEmail(String email) {
    final String raw = email.split('@').first.replaceAll(RegExp(r'[._\-]'), ' ');
    return raw
        .split(' ')
        .where((String part) => part.isNotEmpty)
        .map(
          (String part) =>
              part[0].toUpperCase() + part.substring(1).toLowerCase(),
        )
        .join(' ');
  }
}
