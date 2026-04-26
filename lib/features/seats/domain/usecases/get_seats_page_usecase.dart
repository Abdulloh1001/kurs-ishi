import 'package:my_app/features/seats/domain/entities/seat_entity.dart';
import 'package:my_app/features/seats/domain/repositories/seats_repository.dart';

class GetSeatsPageUseCase {
  const GetSeatsPageUseCase(this._repository);

  final SeatsRepository _repository;

  Future<List<SeatEntity>> call({
    required String matchId,
    required int offset,
    required int limit,
  }) {
    return _repository.getSeatsPage(
      matchId: matchId,
      offset: offset,
      limit: limit,
    );
  }
}
