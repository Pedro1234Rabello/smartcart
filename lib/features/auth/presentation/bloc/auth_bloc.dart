import "dart:async";

import "package:bloc/bloc.dart";
import "package:firebase_auth/firebase_auth.dart";

import "../../domain/repositories/auth_repository.dart";
import "auth_event.dart";
import "auth_state.dart";

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  StreamSubscription? _authSubscription;

  AuthBloc({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const AuthState()) {
    on<AuthStarted>(_onAuthStarted);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthProfilePhotoUpdateRequested>(_onProfilePhotoUpdateRequested);
    on<AuthDisplayNameUpdateRequested>(_onDisplayNameUpdateRequested);
    on<AuthPasswordChangeRequested>(_onPasswordChangeRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthStatusChanged>(_onAuthStatusChanged);
  }

  void _onAuthStarted(AuthStarted event, Emitter<AuthState> emit) {
    emit(const AuthState(status: AuthStatus.loading));

    _authSubscription?.cancel();

    _authSubscription = _authRepository.authStateChanges.listen(
      (user) {
        add(AuthStatusChanged(user));
      },
      onError: (error) {
        add(AuthStatusChanged(_authRepository.currentUser));
      },
    );
  }

  void _onAuthStatusChanged(AuthStatusChanged event, Emitter<AuthState> emit) {
    if (event.user == null) {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    } else {
      emit(AuthState(status: AuthStatus.authenticated, user: event.user));
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState(status: AuthStatus.loading));

    try {
      final user = await _authRepository.signIn(
        email: event.email,
        password: event.password,
      );

      emit(AuthState(status: AuthStatus.authenticated, user: user));
    } on FirebaseAuthException catch (error) {
      emit(
        AuthState(
          status: AuthStatus.failure,
          errorMessage: _getErrorMessage(error.code),
        ),
      );
    } catch (_) {
      emit(
        const AuthState(
          status: AuthStatus.failure,
          errorMessage: "Não foi possível realizar o login.",
        ),
      );
    }
  }

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState(status: AuthStatus.loading));

    try {
      final user = await _authRepository.register(
        name: event.name,
        email: event.email,
        password: event.password,
        photoBytes: event.photoBytes,
        photoContentType: event.photoContentType,
      );

      emit(AuthState(status: AuthStatus.authenticated, user: user));
    } on FirebaseAuthException catch (error) {
      emit(
        AuthState(
          status: AuthStatus.failure,
          errorMessage: _getErrorMessage(error.code),
        ),
      );
    } catch (_) {
      emit(
        const AuthState(
          status: AuthStatus.failure,
          errorMessage: "Não foi possível criar sua conta. Verifique sua conexão e tente novamente.",
        ),
      );
    }
  }

  Future<void> _onProfilePhotoUpdateRequested(
    AuthProfilePhotoUpdateRequested event,
    Emitter<AuthState> emit,
  ) async {
    final currentUser = state.user;

    if (currentUser == null) return;

    try {
      final updatedUser = await _authRepository.updateProfilePhoto(
        imageBytes: event.photoBytes,
        contentType: event.photoContentType,
      );

      emit(AuthState(status: AuthStatus.authenticated, user: updatedUser));
    } catch (_) {
      emit(
        AuthState(
          status: AuthStatus.authenticated,
          user: currentUser,
          errorMessage: "Não foi possível atualizar sua foto. Tente novamente.",
        ),
      );
    }
  }

  Future<void> _onDisplayNameUpdateRequested(
    AuthDisplayNameUpdateRequested event,
    Emitter<AuthState> emit,
  ) async {
    final previousUser = state.user;
    if (previousUser == null) return;
    try {
      final updatedUser = await _authRepository.updateDisplayName(event.name);
      emit(AuthState(status: AuthStatus.authenticated, user: updatedUser));
    } on FirebaseAuthException catch (error) {
      emit(AuthState(
        status: AuthStatus.authenticated,
        user: previousUser,
        errorMessage: _getErrorMessage(error.code),
      ));
    } catch (_) {
      emit(AuthState(
        status: AuthStatus.authenticated,
        user: previousUser,
        errorMessage: "Não foi possível atualizar o nome.",
      ));
    }
  }

  Future<void> _onPasswordChangeRequested(
    AuthPasswordChangeRequested event,
    Emitter<AuthState> emit,
  ) async {
    final currentUser = state.user;
    if (currentUser == null) return;
    try {
      await _authRepository.changePassword(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      );
      emit(AuthState(
        status: AuthStatus.authenticated,
        user: currentUser,
        successMessage: "Senha alterada com sucesso.",
      ));
    } on FirebaseAuthException catch (error) {
      emit(AuthState(
        status: AuthStatus.authenticated,
        user: currentUser,
        errorMessage: error.code == "wrong-password" ||
                error.code == "invalid-credential"
            ? "A senha atual está incorreta."
            : error.code == "requires-recent-login"
                ? "Por segurança, saia e entre novamente antes de alterar a senha."
                : _getErrorMessage(error.code),
      ));
    } catch (_) {
      emit(AuthState(
        status: AuthStatus.authenticated,
        user: currentUser,
        errorMessage: "Não foi possível alterar a senha.",
      ));
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState(status: AuthStatus.loading));

    try {
      await _authRepository.signOut();
    } catch (_) {
      emit(
        const AuthState(
          status: AuthStatus.failure,
          errorMessage: "Não foi possível sair da conta.",
        ),
      );
    }
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case "invalid-email":
        return "O endereço de e-mail é inválido.";

      case "user-not-found":
      case "invalid-credential":
        return "E-mail ou senha incorretos.";

      case "wrong-password":
        return "Senha incorreta.";

      case "email-already-in-use":
        return "Este e-mail já está cadastrado.";

      case "weak-password":
        return "A senha precisa ser mais forte.";

      case "too-many-requests":
        return "Muitas tentativas. Tente novamente mais tarde.";

      case "network-request-failed":
        return "Verifique sua conexão com a internet.";

      default:
        return "Ocorreu um erro na autenticação.";
    }
  }

  @override
  Future<void> close() async {
    await _authSubscription?.cancel();
    await super.close();
  }
}
