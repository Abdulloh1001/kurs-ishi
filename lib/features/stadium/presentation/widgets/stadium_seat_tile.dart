import 'package:flutter/material.dart';
import 'package:my_app/features/stadium/domain/entities/stadium_seat_entity.dart';

class StadiumSeatTile extends StatelessWidget {
  const StadiumSeatTile({
    super.key,
    required this.seat,
    required this.isSelected,
    required this.onTap,
  });

  final StadiumSeatEntity seat;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final baseColor = switch (seat.availability) {
      SeatAvailability.available => const Color(0xFF22C55E),
      SeatAvailability.booked => const Color(0xFFEF4444),
      SeatAvailability.disabled => theme.colorScheme.outline,
    };

    final selectedColor = theme.colorScheme.primary;
    final displayColor = isSelected ? selectedColor : baseColor;
    final enabled = seat.availability == SeatAvailability.available;

    return AnimatedScale(
      duration: const Duration(milliseconds: 160),
      scale: isSelected ? 1.08 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                      colors: [
                        selectedColor,
                        selectedColor.withValues(alpha: 0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isSelected
                  ? null
                  : displayColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: displayColor.withValues(
                  alpha: isSelected ? 0 : 0.8,
                ),
                width: 1.4,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: selectedColor.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Text(
                '${seat.row}.${seat.column}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isSelected ? Colors.white : displayColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 10,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
