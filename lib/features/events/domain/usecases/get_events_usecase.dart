import 'package:my_app/features/events/domain/entities/sport_event_entity.dart';
import 'package:my_app/features/events/domain/repositories/events_repository.dart';

class GetEventsUseCase {
  const GetEventsUseCase(this._repository);

  final EventsRepository _repository;

  Future<List<SportEventEntity>> call() => _repository.getEvents();
}
