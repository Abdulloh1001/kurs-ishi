import 'package:equatable/equatable.dart';

enum AuthStatus {
  splash,
  unauthenticated,
  authenticated,
  loading,
  failure,
  registrationSuccess,
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.splash,
    this.error,
    this.pendingEmail,
    this.pendingPassword,
  });

  final AuthStatus status;
  final String? error;
  final String? pendingEmail;
  final String? pendingPassword;

  AuthState copyWith({
    AuthStatus? status,
    String? error,
    String? pendingEmail,
    String? pendingPassword,
    bool clearPending = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      error: error,
      pendingEmail: clearPending ? null : (pendingEmail ?? this.pendingEmail),
      pendingPassword:
          clearPending ? null : (pendingPassword ?? this.pendingPassword),
    );
  }

  @override
  List<Object?> get props => [status, error, pendingEmail, pendingPassword];
}
