import 'package:my_app/core/network/api_client.dart';
import 'package:my_app/features/stadium/domain/entities/stadium_seat_entity.dart';
import 'package:my_app/features/stadium/domain/repositories/stadium_repository.dart';

class InMemoryStadiumRepository implements StadiumRepository {
  InMemoryStadiumRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<StadiumSeatEntity>> getSeatsPage({
    required String eventId,
    required int offset,
    required int limit,
  }) async {
    final response = await _apiClient.get(
      '/events/$eventId/seats?offset=$offset&limit=$limit',
    );
    final items = response['items'] as List<dynamic>? ?? <dynamic>[];
    return items
        .map((item) => _mapSeat(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<StadiumSeatEntity> bookSeat({
    required String eventId,
    required int seatId,
  }) async {
    final response = await _apiClient.post(
      '/events/$eventId/seats/$seatId/book',
    );
    return _mapSeat(response);
  }

  StadiumSeatEntity _mapSeat(Map<String, dynamic> map) {
    final sectionRaw = map['section']?.toString() ?? 'bStandard';
    final section = SeatSection.values.firstWhere(
      (value) => value.name == sectionRaw,
      orElse: () => SeatSection.bStandard,
    );

    final availabilityRaw = map['availability']?.toString() ?? 'available';
    final availability = SeatAvailability.values.firstWhere(
      (value) => value.name == availabilityRaw,
      orElse: () => SeatAvailability.available,
    );

    return StadiumSeatEntity(
      id: (map['seatNumber'] as num).toInt(),
      row: (map['row'] as num).toInt(),
      column: (map['column'] as num).toInt(),
      section: section,
      availability: availability,
    );
  }
}
