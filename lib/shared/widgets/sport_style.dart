import 'package:flutter/material.dart';
import 'package:my_app/features/events/domain/entities/sport_event_entity.dart';

class SportStyle {
  const SportStyle({
    required this.icon,
    required this.gradient,
    required this.accent,
  });

  final IconData icon;
  final List<Color> gradient;
  final Color accent;

  LinearGradient get linear => LinearGradient(
        colors: gradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static SportStyle of(SportType sport) {
    switch (sport) {
      case SportType.football:
        return const SportStyle(
          icon: Icons.sports_soccer,
          gradient: [Color(0xFF22C55E), Color(0xFF0EA5E9)],
          accent: Color(0xFF22C55E),
        );
      case SportType.hockey:
        return const SportStyle(
          icon: Icons.sports_hockey,
          gradient: [Color(0xFF0EA5E9), Color(0xFF6366F1)],
          accent: Color(0xFF0EA5E9),
        );
      case SportType.ufc:
        return const SportStyle(
          icon: Icons.sports_mma,
          gradient: [Color(0xFFEF4444), Color(0xFFF59E0B)],
          accent: Color(0xFFEF4444),
        );
      case SportType.basketball:
        return const SportStyle(
          icon: Icons.sports_basketball,
          gradient: [Color(0xFFF97316), Color(0xFFDC2626)],
          accent: Color(0xFFF97316),
        );
    }
  }
}
