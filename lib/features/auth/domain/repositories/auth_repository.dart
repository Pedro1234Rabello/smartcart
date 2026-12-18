import "dart:typed_data";

import "../entities/auth_user.dart";

abstract class AuthRepository {
  Stream<AuthUser?> get authStateChanges;

  AuthUser? get currentUser;

  Future<AuthUser> signIn({required String email, required String password});

  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
    Uint8List? photoBytes,
    String? photoContentType,
  });

  Future<AuthUser> updateProfilePhoto({
    required Uint8List imageBytes,
    required String contentType,
  });

  Future<AuthUser> updateDisplayName(String name);

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> signOut();
}
