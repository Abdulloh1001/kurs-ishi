import 'package:my_app/features/tickets/domain/entities/ticket_entity.dart';

abstract class TicketsRepository {
  Future<TicketEntity> createTicket(TicketEntity ticket);

  Future<List<TicketEntity>> getTickets();
}
