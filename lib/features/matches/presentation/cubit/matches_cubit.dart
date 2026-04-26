import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/features/matches/domain/entities/match_entity.dart';
import 'package:my_app/features/matches/domain/usecases/get_matches_usecase.dart';
import 'package:my_app/features/matches/presentation/cubit/matches_state.dart';
import 'package:my_app/features/notifications/domain/usecases/schedule_match_reminder_usecase.dart';

class MatchesCubit extends Cubit<MatchesState> {
  MatchesCubit(this._getMatchesUseCase, this._scheduleReminderUseCase)
    : super(const MatchesState());

  final GetMatchesUseCase _getMatchesUseCase;
  final ScheduleMatchReminderUseCase _scheduleReminderUseCase;

  Future<void> loadMatches() async {
    emit(
      state.copyWith(status: MatchesStatus.loading, clearSnackMessage: true),
    );
    try {
      final matches = await _getMatchesUseCase();
      emit(
        state.copyWith(
          status: MatchesStatus.success,
          matches: matches,
          errorMessage: null,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: MatchesStatus.failure,
          errorMessage: 'Failed to load matches: $e',
        ),
      );
    }
  }

  Future<void> scheduleReminder(MatchEntity match) async {
    try {
      final scheduled = await _scheduleReminderUseCase(match);
      emit(
        state.copyWith(
          snackMessage: scheduled
              ? 'Reminder set for ${match.matchName}'
              : 'Match starts too soon, reminder skipped',
        ),
      );
      emit(state.copyWith(clearSnackMessage: true));
    } catch (e) {
      emit(state.copyWith(snackMessage: 'Reminder failed: $e'));
      emit(state.copyWith(clearSnackMessage: true));
    }
  }
}
