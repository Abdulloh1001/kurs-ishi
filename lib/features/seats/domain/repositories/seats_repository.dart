import 'package:my_app/features/seats/domain/entities/seat_entity.dart';

abstract class SeatsRepository {
  Future<List<SeatEntity>> getSeatsPage({
    required String matchId,
    required int offset,
    required int limit,
  });

  Future<SeatEntity> bookSeat({required String matchId, required int seatId});
}
