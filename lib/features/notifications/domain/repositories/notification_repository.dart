import 'package:my_app/features/matches/domain/entities/match_entity.dart';

abstract class NotificationRepository {
  Future<void> init();

  Future<bool> scheduleMatchReminder(MatchEntity match);
}
