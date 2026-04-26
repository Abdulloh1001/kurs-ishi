import 'package:equatable/equatable.dart';

enum SportType { football, hockey, ufc, basketball }

extension SportTypeX on SportType {
  String get label {
    switch (this) {
      case SportType.football:
        return 'Football';
      case SportType.hockey:
        return 'Hockey';
      case SportType.ufc:
        return 'UFC / MMA';
      case SportType.basketball:
        return 'Basketball';
    }
  }

  String get translationKey {
    switch (this) {
      case SportType.football:
        return 'sport.football';
      case SportType.hockey:
        return 'sport.hockey';
      case SportType.ufc:
        return 'sport.ufc';
      case SportType.basketball:
        return 'sport.basketball';
    }
  }
}

class SportEventEntity extends Equatable {
  const SportEventEntity({
    required this.id,
    required this.sportType,
    required this.teamA,
    required this.teamB,
    required this.dateTime,
    required this.stadiumName,
    required this.city,
    required this.basePrice,
  });

  final String id;
  final SportType sportType;
  final String teamA;
  final String teamB;
  final DateTime dateTime;
  final String stadiumName;
  final String city;
  final double basePrice;

  String get eventName => '$teamA vs $teamB';

  @override
  List<Object?> get props {
    return [
      id,
      sportType,
      teamA,
      teamB,
      dateTime,
      stadiumName,
      city,
      basePrice,
    ];
  }
}
