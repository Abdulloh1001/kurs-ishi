import 'package:my_app/features/profile/domain/entities/user_profile_entity.dart';

abstract class ProfileRepository {
  Future<UserProfileEntity> getProfile();

  Future<void> updateFavoriteTeams(List<String> teams);
}
