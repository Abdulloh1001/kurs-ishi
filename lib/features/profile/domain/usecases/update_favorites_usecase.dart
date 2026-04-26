import 'package:my_app/features/profile/domain/repositories/profile_repository.dart';

class UpdateFavoritesUseCase {
  const UpdateFavoritesUseCase(this._repository);

  final ProfileRepository _repository;

  Future<void> call(List<String> teams) =>
      _repository.updateFavoriteTeams(teams);
}
