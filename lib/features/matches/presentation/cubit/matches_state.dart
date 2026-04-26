import 'package:equatable/equatable.dart';
import 'package:my_app/features/matches/domain/entities/match_entity.dart';

class MatchesState extends Equatable {
  const MatchesState({
    this.status = MatchesStatus.initial,
    this.matches = const <MatchEntity>[],
    this.errorMessage,
    this.snackMessage,
  });

  final MatchesStatus status;
  final List<MatchEntity> matches;
  final String? errorMessage;
  final String? snackMessage;

  MatchesState copyWith({
    MatchesStatus? status,
    List<MatchEntity>? matches,
    String? errorMessage,
    String? snackMessage,
    bool clearSnackMessage = false,
  }) {
    return MatchesState(
      status: status ?? this.status,
      matches: matches ?? this.matches,
      errorMessage: errorMessage ?? this.errorMessage,
      snackMessage: clearSnackMessage
          ? null
          : (snackMessage ?? this.snackMessage),
    );
  }

  @override
  List<Object?> get props => [status, matches, errorMessage, snackMessage];
}

enum MatchesStatus { initial, loading, success, failure }
