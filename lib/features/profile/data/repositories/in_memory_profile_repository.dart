import 'package:my_app/core/network/api_client.dart';
import 'package:my_app/features/profile/domain/entities/user_profile_entity.dart';
import 'package:my_app/features/profile/domain/repositories/profile_repository.dart';

class InMemoryProfileRepository implements ProfileRepository {
  InMemoryProfileRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<UserProfileEntity> getProfile() async {
    final map = await _apiClient.get('/profile');

    return UserProfileEntity(
      name: map['name'].toString(),
      email: map['email'].toString(),
      avatarUrl: (map['avatarUrl'] ?? '').toString(),
      favoriteTeams: (map['favoriteTeams'] as List<dynamic>? ?? <dynamic>[])
          .map((team) => team.toString())
          .toList(),
      walletBalance: (map['walletBalance'] as num?)?.toDouble() ?? 0,
    );
  }

  @override
  Future<void> updateFavoriteTeams(List<String> teams) async {
    await _apiClient.patch(
      '/profile/favorites',
      body: <String, dynamic>{'teams': teams},
    );
  }
}
