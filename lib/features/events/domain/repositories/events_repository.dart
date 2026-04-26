import 'package:my_app/features/events/domain/entities/sport_event_entity.dart';

abstract class EventsRepository {
  Future<List<SportEventEntity>> getEvents();
}
