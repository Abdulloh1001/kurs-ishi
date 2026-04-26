import 'package:my_app/features/events/domain/entities/sport_event_entity.dart';

class FakeEventsDataSource {
  Future<List<SportEventEntity>> getEvents() async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final now = DateTime.now();

    return <SportEventEntity>[
      SportEventEntity(
        id: 'ev_1',
        sportType: SportType.football,
        teamA: 'Manchester Blue',
        teamB: 'Madrid Stars',
        dateTime: now.add(const Duration(days: 2, hours: 4)),
        stadiumName: 'National Arena',
        city: 'Tashkent',
        basePrice: 120,
      ),
      SportEventEntity(
        id: 'ev_2',
        sportType: SportType.hockey,
        teamA: 'Ice Kings',
        teamB: 'Polar Bears',
        dateTime: now.add(const Duration(days: 3, hours: 2)),
        stadiumName: 'Winter Dome',
        city: 'Almaty',
        basePrice: 95,
      ),
      SportEventEntity(
        id: 'ev_3',
        sportType: SportType.ufc,
        teamA: 'A. Nurmagomedov',
        teamB: 'J. Holloway',
        dateTime: now.add(const Duration(days: 5, hours: 6)),
        stadiumName: 'Combat Hall',
        city: 'Dubai',
        basePrice: 180,
      ),
      SportEventEntity(
        id: 'ev_4',
        sportType: SportType.basketball,
        teamA: 'LA Meteors',
        teamB: 'Boston Legacy',
        dateTime: now.add(const Duration(days: 1, hours: 8)),
        stadiumName: 'City Arena',
        city: 'Istanbul',
        basePrice: 110,
      ),
      SportEventEntity(
        id: 'ev_5',
        sportType: SportType.football,
        teamA: 'Tashkent Eagles',
        teamB: 'Samarkand Lions',
        dateTime: now.add(const Duration(days: 7, hours: 1)),
        stadiumName: 'Silk Road Stadium',
        city: 'Samarkand',
        basePrice: 80,
      ),
      SportEventEntity(
        id: 'ev_6',
        sportType: SportType.basketball,
        teamA: 'Tokyo Titans',
        teamB: 'Seoul Arrows',
        dateTime: now.add(const Duration(days: 4, hours: 3)),
        stadiumName: 'Asia Dome',
        city: 'Tokyo',
        basePrice: 105,
      ),
    ];
  }
}
