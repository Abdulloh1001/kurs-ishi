import 'package:my_app/core/constants/app_constants.dart';
import 'package:my_app/core/errors/failures.dart';
import 'package:my_app/features/seats/domain/entities/seat_entity.dart';
import 'package:my_app/features/seats/domain/repositories/seats_repository.dart';

class InMemorySeatsRepository implements SeatsRepository {
  final Map<String, List<SeatEntity>> _cache = <String, List<SeatEntity>>{};

  List<SeatEntity> _buildInitialSeats() {
    return List<SeatEntity>.generate(AppConstants.totalSeatsPerMatch, (index) {
      final seatId = index + 1;
      final booked = seatId % 7 == 0 || seatId % 11 == 0;
      return SeatEntity(
        id: seatId,
        status: booked ? SeatStatus.booked : SeatStatus.available,
      );
    });
  }

  List<SeatEntity> _ensureSeats(String matchId) {
    return _cache.putIfAbsent(matchId, _buildInitialSeats);
  }

  @override
  Future<List<SeatEntity>> getSeatsPage({
    required String matchId,
    required int offset,
    required int limit,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final allSeats = _ensureSeats(matchId);

    if (offset >= allSeats.length) {
      return const <SeatEntity>[];
    }
    final end = (offset + limit).clamp(0, allSeats.length);
    return allSeats.sublist(offset, end);
  }

  @override
  Future<SeatEntity> bookSeat({
    required String matchId,
    required int seatId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final seats = _ensureSeats(matchId);
    final index = seats.indexWhere((seat) => seat.id == seatId);

    if (index < 0) {
      throw Failure('Seat not found');
    }
    final seat = seats[index];
    if (seat.isBooked) {
      throw Failure('Seat is already booked');
    }

    final bookedSeat = seat.copyWith(status: SeatStatus.booked);
    seats[index] = bookedSeat;
    return bookedSeat;
  }
}
