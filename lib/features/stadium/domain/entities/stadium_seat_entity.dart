import 'package:equatable/equatable.dart';

enum SeatSection { aVip, bStandard, cEconomy }

enum SeatAvailability { available, booked, disabled }

extension SeatSectionX on SeatSection {
  String get label {
    switch (this) {
      case SeatSection.aVip:
        return 'Section A (VIP)';
      case SeatSection.bStandard:
        return 'Section B (Standard)';
      case SeatSection.cEconomy:
        return 'Section C (Economy)';
    }
  }

  String get translationKey {
    switch (this) {
      case SeatSection.aVip:
        return 'section.aVip';
      case SeatSection.bStandard:
        return 'section.bStandard';
      case SeatSection.cEconomy:
        return 'section.cEconomy';
    }
  }
}

class StadiumSeatEntity extends Equatable {
  const StadiumSeatEntity({
    required this.id,
    required this.row,
    required this.column,
    required this.section,
    required this.availability,
  });

  final int id;
  final int row;
  final int column;
  final SeatSection section;
  final SeatAvailability availability;

  String get seatCode => 'R$row-C$column';

  StadiumSeatEntity copyWith({SeatAvailability? availability}) {
    return StadiumSeatEntity(
      id: id,
      row: row,
      column: column,
      section: section,
      availability: availability ?? this.availability,
    );
  }

  @override
  List<Object?> get props => [id, row, column, section, availability];
}
