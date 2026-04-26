import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/features/tickets/domain/usecases/get_tickets_usecase.dart';
import 'package:my_app/features/tickets/presentation/cubit/tickets_state.dart';

class TicketsCubit extends Cubit<TicketsState> {
  TicketsCubit(this._getTicketsUseCase) : super(const TicketsState());

  final GetTicketsUseCase _getTicketsUseCase;

  Future<void> refresh() async {
    emit(state.copyWith(status: TicketsStatus.loading));
    try {
      final tickets = await _getTicketsUseCase();
      emit(
        state.copyWith(
          status: TicketsStatus.success,
          tickets: tickets,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: TicketsStatus.failure,
          errorMessage: 'Failed to load tickets: $e',
        ),
      );
    }
  }
}
