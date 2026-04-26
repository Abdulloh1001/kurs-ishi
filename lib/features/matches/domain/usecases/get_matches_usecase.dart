import 'package:my_app/features/matches/domain/entities/match_entity.dart';
import 'package:my_app/features/matches/domain/repositories/matches_repository.dart';

class GetMatchesUseCase {
  const GetMatchesUseCase(this._repository);

  final MatchesRepository _repository;

  Future<List<MatchEntity>> call() => _repository.getMatches();
}
