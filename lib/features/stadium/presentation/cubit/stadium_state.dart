import 'package:equatable/equatable.dart';
import 'package:my_app/features/stadium/domain/entities/stadium_seat_entity.dart';

enum StadiumStatus { initial, loading, success, loadingMore, failure }

class StadiumState extends Equatable {
  const StadiumState({
    this.status = StadiumStatus.initial,
    this.seats = const <StadiumSeatEntity>[],
    this.selectedSeats = const <StadiumSeatEntity>[],
    this.hasMore = true,
    this.message,
  });

  final StadiumStatus status;
  final List<StadiumSeatEntity> seats;
  final List<StadiumSeatEntity> selectedSeats;
  final bool hasMore;
  final String? message;

  StadiumState copyWith({
    StadiumStatus? status,
    List<StadiumSeatEntity>? seats,
    List<StadiumSeatEntity>? selectedSeats,
    bool? hasMore,
    String? message,
  }) {
    return StadiumState(
      status: status ?? this.status,
      seats: seats ?? this.seats,
      selectedSeats: selectedSeats ?? this.selectedSeats,
      hasMore: hasMore ?? this.hasMore,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, seats, selectedSeats, hasMore, message];
}
