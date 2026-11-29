import "package:equatable/equatable.dart";

import "../../domain/entities/auth_user.dart";

enum AuthStatus { initial, loading, authenticated, unauthenticated, failure }

class AuthState extends Equatable {
  final AuthStatus status;
  final AuthUser? user;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [
    status,
    user?.uid,
    user?.name,
    user?.email,
    user?.photoUrl,
    errorMessage,
  ];
}
