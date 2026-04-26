import 'package:equatable/equatable.dart';
import 'package:my_app/features/events/domain/entities/sport_event_entity.dart';

enum EventsStatus { initial, loading, success, failure }

class EventsState extends Equatable {
  const EventsState({
    this.status = EventsStatus.initial,
    this.events = const <SportEventEntity>[],
    this.selectedSport,
    this.error,
  });

  final EventsStatus status;
  final List<SportEventEntity> events;
  final SportType? selectedSport;
  final String? error;

  List<SportEventEntity> get filteredEvents {
    if (selectedSport == null) {
      return events;
    }
    return events.where((e) => e.sportType == selectedSport).toList();
  }

  EventsState copyWith({
    EventsStatus? status,
    List<SportEventEntity>? events,
    SportType? selectedSport,
    bool clearSportFilter = false,
    String? error,
  }) {
    return EventsState(
      status: status ?? this.status,
      events: events ?? this.events,
      selectedSport: clearSportFilter
          ? null
          : (selectedSport ?? this.selectedSport),
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, events, selectedSport, error];
}
