import 'package:my_app/features/tickets/domain/entities/ticket_entity.dart';
import 'package:my_app/features/tickets/domain/repositories/tickets_repository.dart';

class GetTicketsUseCase {
  const GetTicketsUseCase(this._repository);

  final TicketsRepository _repository;

  Future<List<TicketEntity>> call() => _repository.getTickets();
}
