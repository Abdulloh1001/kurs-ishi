import 'package:my_app/features/stadium/domain/entities/stadium_seat_entity.dart';

class CalculateSeatPriceUseCase {
  const CalculateSeatPriceUseCase();

  // Row pricing rule:
  // Front rows: 100%, Middle rows: 70%, Back rows: 40%.
  // Tier rule: tier 2 (upper) is always cheaper than any tier 1 seat.
  double call({
    required double eventBasePrice,
    required int totalRows,
    required int seatRow,
    required SeatSection section,
  }) {
    final frontEnd = (totalRows * 0.33).ceil();
    final middleEnd = (totalRows * 0.66).ceil();

    double rowFactor;
    if (seatRow <= frontEnd) {
      rowFactor = 1.0;
    } else if (seatRow <= middleEnd) {
      rowFactor = 0.7;
    } else {
      rowFactor = 0.4;
    }

    final tierBoundary = (totalRows / 2).ceil();
    final tierFactor = seatRow <= tierBoundary ? 1.0 : 0.6;

    final sectionFactor = switch (section) {
      SeatSection.aVip => 1.35,
      SeatSection.bStandard => 1.0,
      SeatSection.cEconomy => 0.8,
    };

    final price = eventBasePrice * rowFactor * tierFactor * sectionFactor;
    return double.parse(price.toStringAsFixed(2));
  }
}
