import 'package:equatable/equatable.dart';

class MatchEntity extends Equatable {
  const MatchEntity({
    required this.id,
    required this.teamA,
    required this.teamB,
    required this.stadiumName,
    required this.dateTime,
  });

  final String id;
  final String teamA;
  final String teamB;
  final String stadiumName;
  final DateTime dateTime;

  String get matchName => '$teamA vs $teamB';

  @override
  List<Object?> get props => [id, teamA, teamB, stadiumName, dateTime];
}
