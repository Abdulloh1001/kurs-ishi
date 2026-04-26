import 'package:my_app/features/seats/domain/entities/seat_entity.dart';
import 'package:my_app/features/seats/domain/repositories/seats_repository.dart';

class BookSeatUseCase {
  const BookSeatUseCase(this._repository);

  final SeatsRepository _repository;

  Future<SeatEntity> call({required String matchId, required int seatId}) {
    return _repository.bookSeat(matchId: matchId, seatId: seatId);
  }
}
