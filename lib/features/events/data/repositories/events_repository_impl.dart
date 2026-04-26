import 'package:my_app/core/network/api_client.dart';
import 'package:my_app/features/events/domain/entities/sport_event_entity.dart';
import 'package:my_app/features/events/domain/repositories/events_repository.dart';

class EventsRepositoryImpl implements EventsRepository {
  EventsRepositoryImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<SportEventEntity>> getEvents() async {
    final response = await _apiClient.get('/events');
    final items = response['items'] as List<dynamic>? ?? <dynamic>[];

    return items.map((item) {
      final map = item as Map<String, dynamic>;
      final sportRaw = map['sportType']?.toString() ?? 'football';
      final sport = SportType.values.firstWhere(
        (value) => value.name == sportRaw,
        orElse: () => SportType.football,
      );

      return SportEventEntity(
        id: map['id'].toString(),
        sportType: sport,
        teamA: map['teamA'].toString(),
        teamB: map['teamB'].toString(),
        dateTime: DateTime.parse(map['dateTime'].toString()),
        stadiumName: map['stadiumName'].toString(),
        city: map['city'].toString(),
        basePrice: (map['basePrice'] as num).toDouble(),
      );
    }).toList();
  }
}
