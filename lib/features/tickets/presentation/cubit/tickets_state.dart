import 'package:equatable/equatable.dart';
import 'package:my_app/features/tickets/domain/entities/ticket_entity.dart';

class TicketsState extends Equatable {
  const TicketsState({
    this.status = TicketsStatus.initial,
    this.tickets = const <TicketEntity>[],
    this.errorMessage,
  });

  final TicketsStatus status;
  final List<TicketEntity> tickets;
  final String? errorMessage;

  TicketsState copyWith({
    TicketsStatus? status,
    List<TicketEntity>? tickets,
    String? errorMessage,
  }) {
    return TicketsState(
      status: status ?? this.status,
      tickets: tickets ?? this.tickets,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, tickets, errorMessage];
}

enum TicketsStatus { initial, loading, success, failure }
