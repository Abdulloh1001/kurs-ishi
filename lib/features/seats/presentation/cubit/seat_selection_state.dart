import 'package:equatable/equatable.dart';
import 'package:my_app/features/tickets/domain/entities/ticket_entity.dart';

class SeatSelectionState extends Equatable {
  const SeatSelectionState({
    this.status = SeatSelectionStatus.initial,
    this.matchId,
    this.visibleSeats = const <SeatViewModel>[],
    this.selectedSeatId,
    this.hasMore = true,
    this.message,
    this.createdTicket,
  });

  final SeatSelectionStatus status;
  final String? matchId;
  final List<SeatViewModel> visibleSeats;
  final int? selectedSeatId;
  final bool hasMore;
  final String? message;
  final TicketEntity? createdTicket;

  SeatSelectionState copyWith({
    SeatSelectionStatus? status,
    String? matchId,
    List<SeatViewModel>? visibleSeats,
    int? selectedSeatId,
    bool? hasMore,
    String? message,
    TicketEntity? createdTicket,
    bool clearMessage = false,
    bool clearCreatedTicket = false,
  }) {
    return SeatSelectionState(
      status: status ?? this.status,
      matchId: matchId ?? this.matchId,
      visibleSeats: visibleSeats ?? this.visibleSeats,
      selectedSeatId: selectedSeatId,
      hasMore: hasMore ?? this.hasMore,
      message: clearMessage ? null : (message ?? this.message),
      createdTicket: clearCreatedTicket
          ? null
          : (createdTicket ?? this.createdTicket),
    );
  }

  @override
  List<Object?> get props {
    return [
      status,
      matchId,
      visibleSeats,
      selectedSeatId,
      hasMore,
      message,
      createdTicket,
    ];
  }
}

enum SeatSelectionStatus {
  initial,
  loading,
  success,
  loadingMore,
  booking,
  failure,
}

enum SeatViewStatus { available, booked, selected }

class SeatViewModel extends Equatable {
  const SeatViewModel({required this.id, required this.status});

  final int id;
  final SeatViewStatus status;

  SeatViewModel copyWith({int? id, SeatViewStatus? status}) {
    return SeatViewModel(id: id ?? this.id, status: status ?? this.status);
  }

  @override
  List<Object?> get props => [id, status];
}
