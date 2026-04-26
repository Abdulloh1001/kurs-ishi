import 'package:my_app/features/stadium/domain/entities/stadium_seat_entity.dart';
import 'package:my_app/features/stadium/domain/repositories/stadium_repository.dart';

class GetStadiumSeatsPageUseCase {
  const GetStadiumSeatsPageUseCase(this._repository);

  final StadiumRepository _repository;

  Future<List<StadiumSeatEntity>> call({
    required String eventId,
    required int offset,
    required int limit,
  }) {
    return _repository.getSeatsPage(
      eventId: eventId,
      offset: offset,
      limit: limit,
    );
  }
}
