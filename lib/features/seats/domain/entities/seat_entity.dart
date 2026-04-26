import 'package:equatable/equatable.dart';

enum SeatStatus { available, booked }

class SeatEntity extends Equatable {
  const SeatEntity({required this.id, required this.status});

  final int id;
  final SeatStatus status;

  bool get isBooked => status == SeatStatus.booked;

  SeatEntity copyWith({int? id, SeatStatus? status}) {
    return SeatEntity(id: id ?? this.id, status: status ?? this.status);
  }

  @override
  List<Object?> get props => [id, status];
}
