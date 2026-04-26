import 'package:my_app/features/tickets/domain/entities/ticket_entity.dart';
import 'package:my_app/features/tickets/domain/repositories/tickets_repository.dart';

class CreateTicketUseCase {
  const CreateTicketUseCase(this._repository);

  final TicketsRepository _repository;

  Future<TicketEntity> call(TicketEntity ticket) {
    return _repository.createTicket(ticket);
  }
}
