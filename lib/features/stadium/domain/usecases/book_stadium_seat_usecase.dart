import 'package:my_app/features/stadium/domain/entities/stadium_seat_entity.dart';
import 'package:my_app/features/stadium/domain/repositories/stadium_repository.dart';

class BookStadiumSeatUseCase {
  const BookStadiumSeatUseCase(this._repository);

  final StadiumRepository _repository;

  Future<StadiumSeatEntity> call({
    required String eventId,
    required int seatId,
  }) {
    return _repository.bookSeat(eventId: eventId, seatId: seatId);
  }
}
