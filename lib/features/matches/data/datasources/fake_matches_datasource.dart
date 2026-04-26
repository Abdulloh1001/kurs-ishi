import 'package:my_app/features/matches/domain/entities/match_entity.dart';

class FakeMatchesDataSource {
  Future<List<MatchEntity>> getMatches() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final now = DateTime.now();
    const teams = <String>[
      'Tigers',
      'Eagles',
      'Falcons',
      'Sharks',
      'Lions',
      'Panthers',
      'Wolves',
      'Dragons',
    ];
    const stadiums = <String>[
      'Grand Arena',
      'National Stadium',
      'Olympic Field',
      'Victory Park Stadium',
    ];

    return List<MatchEntity>.generate(16, (index) {
      final teamA = teams[index % teams.length];
      final teamB = teams[(index + 3) % teams.length];
      final date = now.add(
        Duration(days: index ~/ 2 + 1, hours: (index % 4) * 2),
      );

      return MatchEntity(
        id: 'match_${index + 1}',
        teamA: teamA,
        teamB: teamB,
        stadiumName: stadiums[index % stadiums.length],
        dateTime: date,
      );
    });
  }
}
