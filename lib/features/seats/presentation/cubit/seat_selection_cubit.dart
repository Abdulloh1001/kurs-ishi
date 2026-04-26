import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/core/constants/app_constants.dart';
import 'package:my_app/features/matches/domain/entities/match_entity.dart';
import 'package:my_app/features/seats/domain/usecases/book_seat_usecase.dart';
import 'package:my_app/features/seats/domain/usecases/get_seats_page_usecase.dart';
import 'package:my_app/features/seats/presentation/cubit/seat_selection_state.dart';
import 'package:my_app/features/tickets/domain/entities/ticket_entity.dart';
import 'package:my_app/features/tickets/domain/usecases/create_ticket_usecase.dart';
import 'package:uuid/uuid.dart';

class SeatSelectionCubit extends Cubit<SeatSelectionState> {
  SeatSelectionCubit(
    this._getSeatsPageUseCase,
    this._bookSeatUseCase,
    this._createTicketUseCase,
  ) : super(const SeatSelectionState());

  final GetSeatsPageUseCase _getSeatsPageUseCase;
  final BookSeatUseCase _bookSeatUseCase;
  final CreateTicketUseCase _createTicketUseCase;
  final Uuid _uuid = const Uuid();

  Future<void> loadInitial(String matchId) async {
    emit(
      state.copyWith(
        status: SeatSelectionStatus.loading,
        matchId: matchId,
        visibleSeats: <SeatViewModel>[],
        selectedSeatId: null,
        hasMore: true,
        clearMessage: true,
      ),
    );
    await _loadPage(reset: true);
  }

  Future<void> loadNextPage() async {
    if (!state.hasMore ||
        state.status == SeatSelectionStatus.loadingMore ||
        state.status == SeatSelectionStatus.booking) {
      return;
    }
    emit(state.copyWith(status: SeatSelectionStatus.loadingMore));
    await _loadPage();
  }

  Future<void> _loadPage({bool reset = false}) async {
    final matchId = state.matchId;
    if (matchId == null) {
      return;
    }
    try {
      final offset = reset ? 0 : state.visibleSeats.length;
      final seats = await _getSeatsPageUseCase(
        matchId: matchId,
        offset: offset,
        limit: AppConstants.seatPageSize,
      );

      final mapped = seats
          .map(
            (seat) => SeatViewModel(
              id: seat.id,
              status: seat.isBooked
                  ? SeatViewStatus.booked
                  : SeatViewStatus.available,
            ),
          )
          .toList();

      final combined = reset
          ? mapped
          : <SeatViewModel>[...state.visibleSeats, ...mapped];

      emit(
        state.copyWith(
          status: SeatSelectionStatus.success,
          visibleSeats: combined,
          hasMore: mapped.length == AppConstants.seatPageSize,
          clearMessage: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: SeatSelectionStatus.failure,
          message: 'Failed to load seats: $e',
        ),
      );
    }
  }

  void selectSeat(int seatId) {
    final index = state.visibleSeats.indexWhere((seat) => seat.id == seatId);
    if (index < 0) {
      return;
    }

    final tappedSeat = state.visibleSeats[index];
    if (tappedSeat.status == SeatViewStatus.booked) {
      return;
    }

    final nextSelected = state.selectedSeatId == seatId ? null : seatId;
    final updatedSeats = state.visibleSeats.map((seat) {
      if (seat.status == SeatViewStatus.booked) {
        return seat;
      }
      if (seat.id == nextSelected) {
        return seat.copyWith(status: SeatViewStatus.selected);
      }
      return seat.copyWith(status: SeatViewStatus.available);
    }).toList();

    emit(
      state.copyWith(visibleSeats: updatedSeats, selectedSeatId: nextSelected),
    );
  }

  Future<void> buyTicket(MatchEntity match) async {
    final selectedSeatId = state.selectedSeatId;
    if (selectedSeatId == null) {
      emit(state.copyWith(message: 'Please select a seat first'));
      return;
    }

    emit(
      state.copyWith(status: SeatSelectionStatus.booking, clearMessage: true),
    );

    try {
      await _bookSeatUseCase(matchId: match.id, seatId: selectedSeatId);

      final ticket = TicketEntity(
        id: _uuid.v4(),
        matchName: match.matchName,
        stadiumName: match.stadiumName,
        seatNumber: selectedSeatId,
        dateTime: match.dateTime,
      );

      final created = await _createTicketUseCase(ticket);

      final updatedSeats = state.visibleSeats
          .map(
            (seat) => seat.id == selectedSeatId
                ? seat.copyWith(status: SeatViewStatus.booked)
                : seat,
          )
          .toList();

      emit(
        state.copyWith(
          status: SeatSelectionStatus.success,
          visibleSeats: updatedSeats,
          selectedSeatId: null,
          createdTicket: created,
          message: 'Ticket purchased successfully',
        ),
      );
      emit(state.copyWith(clearCreatedTicket: true));
    } catch (e) {
      emit(
        state.copyWith(
          status: SeatSelectionStatus.failure,
          message: 'Booking failed: $e',
        ),
      );
    }
  }
}
