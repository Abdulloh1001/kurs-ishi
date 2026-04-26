import 'package:my_app/features/matches/data/datasources/fake_matches_datasource.dart';
import 'package:my_app/features/matches/domain/entities/match_entity.dart';
import 'package:my_app/features/matches/domain/repositories/matches_repository.dart';

class MatchesRepositoryImpl implements MatchesRepository {
  const MatchesRepositoryImpl(this._dataSource);

  final FakeMatchesDataSource _dataSource;

  @override
  Future<List<MatchEntity>> getMatches() => _dataSource.getMatches();
}
