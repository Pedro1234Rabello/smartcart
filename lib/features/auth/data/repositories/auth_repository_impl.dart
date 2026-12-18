import "dart:typed_data";

import "package:firebase_auth/firebase_auth.dart" as firebase;

import "../../../../core/services/cloudinary_service.dart";
import "../../domain/entities/auth_user.dart";
import "../../domain/repositories/auth_repository.dart";

class AuthRepositoryImpl implements AuthRepository {
  final firebase.FirebaseAuth _firebaseAuth;
  final CloudinaryService _cloudinaryService;

  AuthRepositoryImpl({
    firebase.FirebaseAuth? firebaseAuth,
    CloudinaryService? cloudinaryService,
  }) : _firebaseAuth = firebaseAuth ?? firebase.FirebaseAuth.instance,
       _cloudinaryService = cloudinaryService ?? CloudinaryService();

  AuthUser _mapUser(firebase.User user) {
    return AuthUser(
      uid: user.uid,
      name: user.displayName ?? "",
      email: user.email ?? "",
      photoUrl: user.photoURL,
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
      throw Exception("Não foi possível entrar na conta.");
    }

    await user.reload();

    return _mapUser(_firebaseAuth.currentUser ?? user);
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
    Uint8List? photoBytes,
    String? photoContentType,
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

    String? photoUrl;

    if (photoBytes != null) {
      photoUrl = await _cloudinaryService.uploadProfileImage(
        imageBytes: photoBytes,
        contentType: photoContentType ?? "image/jpeg",
      );

      await user.updatePhotoURL(photoUrl);
    }

    await user.reload();

    final updatedUser = _firebaseAuth.currentUser ?? user;

    return _mapUser(updatedUser);
  }

  @override
  Future<AuthUser> updateProfilePhoto({
    required Uint8List imageBytes,
    required String contentType,
  }) async {
    final user = _firebaseAuth.currentUser;

    if (user == null) {
      throw Exception("Nenhum usuário está conectado.");
    }

    final photoUrl = await _cloudinaryService.uploadProfileImage(
      imageBytes: imageBytes,
      contentType: contentType,
    );

    await user.updatePhotoURL(photoUrl);
    await user.reload();

    final updatedUser = _firebaseAuth.currentUser;

    if (updatedUser == null) {
      throw Exception("Não foi possível atualizar a foto.");
    }

    return _mapUser(updatedUser);
  }

  @override
  Future<AuthUser> updateDisplayName(String name) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) throw Exception("Nenhum usuário está conectado.");
    await user.updateDisplayName(name.trim());
    await user.reload();
    final updatedUser = _firebaseAuth.currentUser;
    if (updatedUser == null) throw Exception("Não foi possível atualizar o perfil.");
    return _mapUser(updatedUser);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _firebaseAuth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw Exception("Nenhum usuário está conectado.");
    }
    final credential = firebase.EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
