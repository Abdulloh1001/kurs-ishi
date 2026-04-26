import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:my_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:my_app/features/auth/domain/usecases/register_usecase.dart';
import 'package:my_app/features/auth/presentation/cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository, this._loginUseCase, this._registerUseCase)
    : super(const AuthState());

  final AuthRepository _repository;
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;

  Future<void> bootstrap() async {
    final loggedIn = await _repository.isLoggedIn();
    emit(
      state.copyWith(
        status: loggedIn
            ? AuthStatus.authenticated
            : AuthStatus.unauthenticated,
      ),
    );
  }

  Future<void> login(String email, String password) async {
    emit(state.copyWith(status: AuthStatus.loading, error: null));
    try {
      await _loginUseCase(email: email, password: password);
      emit(
        state.copyWith(status: AuthStatus.authenticated, clearPending: true),
      );
    } catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, error: '$e'));
      emit(state.copyWith(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> register(String name, String email, String password) async {
    emit(state.copyWith(status: AuthStatus.loading, error: null));
    try {
      await _registerUseCase(name: name, email: email, password: password);
      await _repository.logout();
      emit(
        state.copyWith(
          status: AuthStatus.registrationSuccess,
          pendingEmail: email,
          pendingPassword: password,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, error: '$e'));
      emit(state.copyWith(status: AuthStatus.unauthenticated));
    }
  }

  void goToLoginFromRegistration() {
    emit(state.copyWith(status: AuthStatus.unauthenticated));
  }

  void clearPendingCredentials() {
    emit(state.copyWith(clearPending: true));
  }

  Future<void> logout() async {
    await _repository.logout();
    emit(
      state.copyWith(status: AuthStatus.unauthenticated, clearPending: true),
    );
  }
}
