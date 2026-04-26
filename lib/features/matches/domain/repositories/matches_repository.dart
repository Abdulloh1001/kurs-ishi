import 'package:my_app/features/matches/domain/entities/match_entity.dart';

abstract class MatchesRepository {
  Future<List<MatchEntity>> getMatches();
}
