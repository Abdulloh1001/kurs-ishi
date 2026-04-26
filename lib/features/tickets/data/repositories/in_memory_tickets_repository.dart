import 'package:my_app/core/network/api_client.dart';
import 'package:my_app/features/tickets/domain/entities/ticket_entity.dart';
import 'package:my_app/features/tickets/domain/repositories/tickets_repository.dart';

class InMemoryTicketsRepository implements TicketsRepository {
  InMemoryTicketsRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<TicketEntity> createTicket(TicketEntity ticket) async {
    final map = await _apiClient.post(
      '/tickets',
      body: <String, dynamic>{
        'eventId': ticket.eventId,
        'matchName': ticket.matchName,
        'stadiumName': ticket.stadiumName,
        'seatNumber': ticket.seatNumber,
        'dateTime': ticket.dateTime.toIso8601String(),
        'section': ticket.section,
        'pricePaid': ticket.pricePaid,
        'seatLabel': ticket.seatLabel,
        'city': ticket.city,
        'sportType': ticket.sportType,
      },
    );

    return TicketEntity(
      id: map['id'].toString(),
      eventId: map['eventId']?.toString(),
      matchName: map['matchName'].toString(),
      stadiumName: map['stadium'].toString(),
      seatNumber: (map['seatNumber'] as num).toInt(),
      dateTime: DateTime.parse(map['dateTime'].toString()),
      section: map['section']?.toString(),
      pricePaid: (map['pricePaid'] as num?)?.toDouble(),
      seatLabel: map['seatLabel']?.toString(),
      city: map['city']?.toString(),
      sportType: map['sportType']?.toString(),
    );
  }

  @override
  Future<List<TicketEntity>> getTickets() async {
    final response = await _apiClient.get('/tickets');
    final items = response['items'] as List<dynamic>? ?? <dynamic>[];

    return items.map((item) {
      final map = item as Map<String, dynamic>;
      return TicketEntity(
        id: map['id'].toString(),
        eventId: map['eventId']?.toString(),
        matchName: map['matchName'].toString(),
        stadiumName: map['stadium'].toString(),
        seatNumber: (map['seatNumber'] as num).toInt(),
        dateTime: DateTime.parse(map['dateTime'].toString()),
        section: map['section']?.toString(),
        pricePaid: (map['pricePaid'] as num?)?.toDouble(),
        seatLabel: map['seatLabel']?.toString(),
        city: map['city']?.toString(),
        sportType: map['sportType']?.toString(),
      );
    }).toList();
  }
}
