import 'package:equatable/equatable.dart';
import 'package:my_app/core/network/api_constants.dart';

class TicketEntity extends Equatable {
  const TicketEntity({
    required this.id,
    required this.matchName,
    required this.stadiumName,
    required this.seatNumber,
    required this.dateTime,
    this.eventId,
    this.section,
    this.pricePaid,
    this.seatLabel,
    this.city,
    this.sportType,
  });

  final String id;
  final String? eventId;
  final String matchName;
  final String stadiumName;
  final int seatNumber;
  final DateTime dateTime;
  final String? section;
  final double? pricePaid;
  final String? seatLabel;
  final String? city;
  final String? sportType;

  /// URL that, when scanned, downloads the PDF ticket.
  String get pdfUrl => '${ApiConstants.baseUrl}/tickets/$id/pdf';

  /// Encoded into the QR code — scanning opens/downloads the PDF.
  String get qrPayload => pdfUrl;

  String get eventName => matchName;

  @override
  List<Object?> get props {
    return [
      id,
      eventId,
      matchName,
      stadiumName,
      seatNumber,
      dateTime,
      section,
      pricePaid,
      seatLabel,
      city,
      sportType,
    ];
  }
}
