import 'package:my_app/core/network/api_client.dart';
import 'package:my_app/core/network/api_session.dart';
import 'package:my_app/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._apiClient, this._session);

  final ApiClient _apiClient;
  final ApiSession _session;

  @override
  Future<bool> isLoggedIn() async {
    return _session.isLoggedIn;
  }

  @override
  Future<void> login({required String email, required String password}) async {
    final response = await _apiClient.post(
      '/auth/login',
      body: <String, dynamic>{'email': email, 'password': password},
    );
    _session.userId = response['userId']?.toString();
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/auth/register',
      body: <String, dynamic>{
        'name': name,
        'email': email,
        'password': password,
      },
    );
    _session.userId = response['userId']?.toString();
  }

  @override
  Future<void> logout() async {
    _session.clear();
  }
}
