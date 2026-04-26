import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/features/stadium/domain/entities/stadium_seat_entity.dart';
import 'package:my_app/features/stadium/domain/usecases/get_stadium_seats_page_usecase.dart';
import 'package:my_app/features/stadium/presentation/cubit/stadium_state.dart';

class StadiumCubit extends Cubit<StadiumState> {
  StadiumCubit(this._getSeatsPageUseCase) : super(const StadiumState());

  static const int _fullSize = 600;
  final GetStadiumSeatsPageUseCase _getSeatsPageUseCase;

  Future<void> loadInitial(String eventId) async {
    emit(
      const StadiumState(
        status: StadiumStatus.loading,
        seats: <StadiumSeatEntity>[],
        selectedSeats: <StadiumSeatEntity>[],
        hasMore: false,
      ),
    );
    try {
      final page = await _getSeatsPageUseCase(
        eventId: eventId,
        offset: 0,
        limit: _fullSize,
      );
      emit(
        state.copyWith(
          status: StadiumStatus.success,
          seats: page,
          hasMore: false,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: StadiumStatus.failure,
          message: 'Failed to load seats: $e',
        ),
      );
    }
  }

  void toggleSeat(StadiumSeatEntity seat) {
    if (seat.availability != SeatAvailability.available) {
      return;
    }
    final current = state.selectedSeats;
    final exists = current.any((s) => s.id == seat.id);
    final updated = exists
        ? current.where((s) => s.id != seat.id).toList()
        : <StadiumSeatEntity>[...current, seat];
    emit(state.copyWith(selectedSeats: updated));
  }

  void clearSelection() {
    emit(state.copyWith(selectedSeats: const <StadiumSeatEntity>[]));
  }
}
