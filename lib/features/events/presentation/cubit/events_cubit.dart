import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/features/events/domain/entities/sport_event_entity.dart';
import 'package:my_app/features/events/domain/usecases/get_events_usecase.dart';
import 'package:my_app/features/events/presentation/cubit/events_state.dart';

class EventsCubit extends Cubit<EventsState> {
  EventsCubit(this._getEventsUseCase) : super(const EventsState());

  final GetEventsUseCase _getEventsUseCase;

  Future<void> loadEvents() async {
    emit(state.copyWith(status: EventsStatus.loading));
    try {
      final events = await _getEventsUseCase();
      emit(
        state.copyWith(
          status: EventsStatus.success,
          events: events,
          error: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: EventsStatus.failure,
          error: 'Failed to load events: $e',
        ),
      );
    }
  }

  void setSportFilter(SportType? sportType) {
    if (sportType == null) {
      emit(state.copyWith(clearSportFilter: true));
      return;
    }
    emit(state.copyWith(selectedSport: sportType));
  }
}
