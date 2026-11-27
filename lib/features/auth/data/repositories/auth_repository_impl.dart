import "package:firebase_auth/firebase_auth.dart" as firebase;

import "../../domain/entities/auth_user.dart";
import "../../domain/repositories/auth_repository.dart";

class AuthRepositoryImpl implements AuthRepository {
  final firebase.FirebaseAuth _firebaseAuth;

  AuthRepositoryImpl({firebase.FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? firebase.FirebaseAuth.instance;

  AuthUser _mapUser(firebase.User user) {
    return AuthUser(
      uid: user.uid,
      name: user.displayName ?? "",
      email: user.email ?? "",
    );
  }

  @override
  Stream<AuthUser?> get authStateChanges {
    return _firebaseAuth.authStateChanges().map(
      (user) => user == null ? null : _mapUser(user),
    );
  }

  @override
  AuthUser? get currentUser {
    final user = _firebaseAuth.currentUser;

    if (user == null) {
      return null;
    }

    return _mapUser(user);
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception("Não foi possível realizar o login.");
    }

    return _mapUser(user);
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception("Não foi possível criar a conta.");
    }

    await user.updateDisplayName(name.trim());

    return AuthUser(
      uid: user.uid,
      name: name.trim(),
      email: user.email ?? email.trim(),
    );
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
