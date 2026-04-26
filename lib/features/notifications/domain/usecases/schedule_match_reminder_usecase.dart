import 'package:my_app/features/matches/domain/entities/match_entity.dart';
import 'package:my_app/features/notifications/domain/repositories/notification_repository.dart';

class ScheduleMatchReminderUseCase {
  const ScheduleMatchReminderUseCase(this._repository);

  final NotificationRepository _repository;

  Future<bool> call(MatchEntity match) {
    return _repository.scheduleMatchReminder(match);
  }
}
