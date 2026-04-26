import 'package:flutter/material.dart';
import 'package:my_app/features/seats/presentation/cubit/seat_selection_state.dart';

class SeatTile extends StatelessWidget {
  const SeatTile({super.key, required this.seat, required this.onTap});

  final SeatViewModel seat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (seat.status) {
      SeatViewStatus.available => Colors.green,
      SeatViewStatus.booked => Colors.red,
      SeatViewStatus.selected => Colors.blue,
    };

    return AnimatedScale(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutBack,
      scale: seat.status == SeatViewStatus.selected ? 1.05 : 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: seat.status == SeatViewStatus.booked ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            border: Border.all(color: color, width: 1.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              '${seat.id}',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
