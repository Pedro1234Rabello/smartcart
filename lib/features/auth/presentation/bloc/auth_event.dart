import "dart:typed_data";

import "package:equatable/equatable.dart";

import "../../domain/entities/auth_user.dart";

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final Uint8List? photoBytes;
  final String? photoContentType;

  const AuthRegisterRequested({
    required this.name,
    required this.email,
    required this.password,
    this.photoBytes,
    this.photoContentType,
  });

  @override
  List<Object?> get props => [
    name,
    email,
    password,
    photoBytes,
    photoContentType,
  ];
}

class AuthProfilePhotoUpdateRequested extends AuthEvent {
  final Uint8List photoBytes;
  final String photoContentType;

  const AuthProfilePhotoUpdateRequested({
    required this.photoBytes,
    required this.photoContentType,
  });

  @override
  List<Object?> get props => [photoBytes, photoContentType];
}

class AuthDisplayNameUpdateRequested extends AuthEvent {
  final String name;
  const AuthDisplayNameUpdateRequested(this.name);
  @override
  List<Object?> get props => [name];
}

class AuthPasswordChangeRequested extends AuthEvent {
  final String currentPassword;
  final String newPassword;
  const AuthPasswordChangeRequested({
    required this.currentPassword,
    required this.newPassword,
  });
  @override
  List<Object?> get props => [currentPassword, newPassword];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthStatusChanged extends AuthEvent {
  final AuthUser? user;

  const AuthStatusChanged(this.user);

  @override
  List<Object?> get props => [user?.uid, user?.name, user?.email, user?.photoUrl];
}
