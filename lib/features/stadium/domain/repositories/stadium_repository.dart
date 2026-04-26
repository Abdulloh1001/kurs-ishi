import 'package:my_app/features/stadium/domain/entities/stadium_seat_entity.dart';

abstract class StadiumRepository {
  Future<List<StadiumSeatEntity>> getSeatsPage({
    required String eventId,
    required int offset,
    required int limit,
  });

  Future<StadiumSeatEntity> bookSeat({
    required String eventId,
    required int seatId,
  });
}
