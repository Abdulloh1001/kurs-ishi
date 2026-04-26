import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:my_app/features/stadium/domain/entities/stadium_seat_entity.dart';

/// 2D oval stadium map with concentric tiers and angular sectors.
///
/// Data mapping:
/// - Each seat column (1..20) corresponds to one angular sector around the oval.
/// - Tier 1 (rows 1..15) = inner seating ring (closer to field).
/// - Tier 2 (rows 16..30) = outer seating ring (further from field).
class StadiumOvalMap extends StatelessWidget {
  const StadiumOvalMap({
    super.key,
    required this.seats,
    required this.selectedColumn,
    required this.selectedTier,
    required this.onSectorTap,
  });

  final List<StadiumSeatEntity> seats;
  final int selectedColumn;
  final int selectedTier;
  final void Function(int column, int tier) onSectorTap;

  static const int sectorCount = 20;
  static const int tierRows = 15;
  // Ring radii as fractions of the outer ellipse radius.
  static const double _trackNorm = 0.45;
  static const double _midNorm = 0.72;
  static const double _outerNorm = 1.0;
  static const double _outerPadFrac = 0.06;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            final pick = _detectSector(size, details.localPosition);
            if (pick != null) {
              onSectorTap(pick.$1, pick.$2);
            }
          },
          child: CustomPaint(
            size: size,
            painter: _StadiumMapPainter(
              seats: seats,
              selectedColumn: selectedColumn,
              selectedTier: selectedTier,
              backgroundColor: Theme.of(context).colorScheme.surface,
              outlineColor: Theme.of(context)
                  .colorScheme
                  .outlineVariant
                  .withValues(alpha: 0.6),
            ),
          ),
        );
      },
    );
  }

  static (int, int)? _detectSector(Size size, Offset local) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outerRx = size.width / 2 * (1 - _outerPadFrac);
    final outerRy = size.height / 2 * (1 - _outerPadFrac);

    final dx = local.dx - cx;
    final dy = local.dy - cy;

    // Check if inside the outer ellipse.
    final norm = math.sqrt(
      (dx * dx) / (outerRx * outerRx) + (dy * dy) / (outerRy * outerRy),
    );
    if (norm > _outerNorm) {
      return null;
    }

    int? tier;
    if (norm >= _trackNorm && norm < _midNorm) {
      tier = 1;
    } else if (norm >= _midNorm && norm <= _outerNorm) {
      tier = 2;
    }
    if (tier == null) {
      return null;
    }

    // Angle 0 at top, clockwise.
    var angle = math.atan2(dy, dx) + math.pi / 2;
    if (angle < 0) angle += 2 * math.pi;

    final sectorIdx = (angle / (2 * math.pi / sectorCount))
        .floor()
        .clamp(0, sectorCount - 1);
    final column = sectorIdx + 1;
    return (column, tier);
  }
}

class _StadiumMapPainter extends CustomPainter {
  _StadiumMapPainter({
    required this.seats,
    required this.selectedColumn,
    required this.selectedTier,
    required this.backgroundColor,
    required this.outlineColor,
  });

  final List<StadiumSeatEntity> seats;
  final int selectedColumn;
  final int selectedTier;
  final Color backgroundColor;
  final Color outlineColor;

  static const int sectorCount = StadiumOvalMap.sectorCount;
  static const int tierRows = StadiumOvalMap.tierRows;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final pad = size.width / 2 * StadiumOvalMap._outerPadFrac;
    final outerRx = size.width / 2 - pad;
    final outerRy = size.height / 2 - pad;

    final midRx = outerRx * StadiumOvalMap._midNorm;
    final midRy = outerRy * StadiumOvalMap._midNorm;
    final trackRx = outerRx * StadiumOvalMap._trackNorm;
    final trackRy = outerRy * StadiumOvalMap._trackNorm;

    // Outer stadium shell (light gray outside border ring).
    final shellPaint = Paint()
      ..color = const Color(0xFFE5E7EB)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy),
        width: (outerRx + pad) * 2,
        height: (outerRy + pad) * 2,
      ),
      shellPaint,
    );

    // Group seats by (column, tier) for coloring.
    final groups = <String, List<StadiumSeatEntity>>{};
    for (final seat in seats) {
      final tier = seat.row <= tierRows ? 1 : 2;
      final key = '${seat.column}-$tier';
      groups.putIfAbsent(key, () => <StadiumSeatEntity>[]).add(seat);
    }

    final sweep = 2 * math.pi / sectorCount;
    // Tiny gap between wedges for visual separation.
    const gapRad = 0.012;

    for (int col = 1; col <= sectorCount; col++) {
      final start = (col - 1) * sweep - math.pi / 2 + gapRad / 2;
      final end = start + sweep - gapRad;

      for (int tier = 1; tier <= 2; tier++) {
        final innerRx = tier == 1 ? trackRx : midRx;
        final innerRy = tier == 1 ? trackRy : midRy;
        final outRx = tier == 1 ? midRx : outerRx;
        final outRy = tier == 1 ? midRy : outerRy;

        final group = groups['$col-$tier'] ?? const <StadiumSeatEntity>[];
        final isSelected = col == selectedColumn && tier == selectedTier;
        final fill = _sectorColor(group, selected: isSelected);

        final path = _wedgePath(
          cx: cx,
          cy: cy,
          innerRx: innerRx,
          innerRy: innerRy,
          outerRx: outRx,
          outerRy: outRy,
          startAngle: start,
          endAngle: end,
        );

        canvas.drawPath(path, Paint()..color = fill);
        canvas.drawPath(
          path,
          Paint()
            ..color = isSelected
                ? const Color(0xFFEAB308)
                : Colors.white.withValues(alpha: 0.6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = isSelected ? 2.2 : 0.8,
        );
      }
    }

    // Orange running track.
    final trackPaint = Paint()..color = const Color(0xFFEA580C);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy),
        width: trackRx * 2,
        height: trackRy * 2,
      ),
      trackPaint,
    );

    // Track lane markings.
    final laneLine = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    for (int i = 1; i <= 4; i++) {
      final lr = i / 6.5;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: trackRx * 2 * (1 - lr * 0.18),
          height: trackRy * 2 * (1 - lr * 0.18),
        ),
        laneLine,
      );
    }

    // Green pitch with stripes.
    final pitchRx = trackRx * 0.78;
    final pitchRy = trackRy * 0.72;
    final pitchRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: pitchRx * 2,
      height: pitchRy * 2,
    );
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(pitchRect, const Radius.circular(4)),
    );
    // Alternating stripes for a mown-pitch look.
    const stripes = 8;
    final stripeWidth = pitchRect.width / stripes;
    for (int i = 0; i < stripes; i++) {
      final paint = Paint()
        ..color = i.isEven
            ? const Color(0xFF16A34A)
            : const Color(0xFF15803D);
      canvas.drawRect(
        Rect.fromLTWH(
          pitchRect.left + i * stripeWidth,
          pitchRect.top,
          stripeWidth + 0.5,
          pitchRect.height,
        ),
        paint,
      );
    }
    canvas.restore();

    // Pitch border + center line + center circle + penalty boxes.
    final pitchLine = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    canvas.drawRRect(
      RRect.fromRectAndRadius(pitchRect, const Radius.circular(4)),
      pitchLine,
    );
    canvas.drawLine(
      Offset(cx, pitchRect.top),
      Offset(cx, pitchRect.bottom),
      pitchLine,
    );
    canvas.drawCircle(Offset(cx, cy), pitchRy * 0.22, pitchLine);
    // Penalty areas (left and right boxes).
    final boxW = pitchRx * 0.18;
    final boxH = pitchRy * 0.55;
    canvas.drawRect(
      Rect.fromLTWH(pitchRect.left, cy - boxH / 2, boxW, boxH),
      pitchLine,
    );
    canvas.drawRect(
      Rect.fromLTWH(pitchRect.right - boxW, cy - boxH / 2, boxW, boxH),
      pitchLine,
    );

    // Sector numbers on the outer ring (tier 2).
    for (int col = 1; col <= sectorCount; col++) {
      final mid = (col - 0.5) * sweep - math.pi / 2;
      final labelRx = (midRx + outerRx) / 2;
      final labelRy = (midRy + outerRy) / 2;
      final lx = cx + math.cos(mid) * labelRx;
      final ly = cy + math.sin(mid) * labelRy;
      final isSel = col == selectedColumn && selectedTier == 2;
      _drawLabel(
        canvas,
        '$col',
        lx,
        ly,
        color: isSel ? Colors.white : const Color(0xFF1E293B),
        bold: isSel,
        size: 10,
      );
    }
    // Sector numbers on tier 1 (smaller).
    for (int col = 1; col <= sectorCount; col++) {
      final mid = (col - 0.5) * sweep - math.pi / 2;
      final labelRx = (trackRx + midRx) / 2;
      final labelRy = (trackRy + midRy) / 2;
      final lx = cx + math.cos(mid) * labelRx;
      final ly = cy + math.sin(mid) * labelRy;
      final isSel = col == selectedColumn && selectedTier == 1;
      _drawLabel(
        canvas,
        '$col',
        lx,
        ly,
        color: isSel ? Colors.white : Colors.white.withValues(alpha: 0.85),
        bold: isSel,
        size: 8,
      );
    }
  }

  Color _sectorColor(List<StadiumSeatEntity> group, {required bool selected}) {
    if (selected) {
      return const Color(0xFFCFD650); // yellow-green highlight
    }
    if (group.isEmpty) {
      return const Color(0xFF94A3B8);
    }
    final avail = group
            .where((s) => s.availability == SeatAvailability.available)
            .length /
        group.length;

    // Color gradient: red (fully booked) → orange → yellow → blue → dark blue
    // Using a classic stadium palette.
    if (avail >= 0.75) {
      // Plenty available — brighter tone.
      return const Color(0xFF93B4E0);
    } else if (avail >= 0.5) {
      return const Color(0xFF6A85B8);
    } else if (avail >= 0.25) {
      return const Color(0xFF3B4E84);
    } else {
      return const Color(0xFF1E2A5E);
    }
  }

  Path _wedgePath({
    required double cx,
    required double cy,
    required double innerRx,
    required double innerRy,
    required double outerRx,
    required double outerRy,
    required double startAngle,
    required double endAngle,
  }) {
    const samples = 14;
    final path = Path();
    // Start at inner-start.
    path.moveTo(
      cx + math.cos(startAngle) * innerRx,
      cy + math.sin(startAngle) * innerRy,
    );
    // Line to outer-start.
    path.lineTo(
      cx + math.cos(startAngle) * outerRx,
      cy + math.sin(startAngle) * outerRy,
    );
    // Outer arc from start → end.
    for (int i = 1; i <= samples; i++) {
      final t = i / samples;
      final a = startAngle + (endAngle - startAngle) * t;
      path.lineTo(cx + math.cos(a) * outerRx, cy + math.sin(a) * outerRy);
    }
    // Line down to inner-end.
    path.lineTo(
      cx + math.cos(endAngle) * innerRx,
      cy + math.sin(endAngle) * innerRy,
    );
    // Inner arc back end → start.
    for (int i = 1; i <= samples; i++) {
      final t = i / samples;
      final a = endAngle - (endAngle - startAngle) * t;
      path.lineTo(cx + math.cos(a) * innerRx, cy + math.sin(a) * innerRy);
    }
    path.close();
    return path;
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    double x,
    double y, {
    required Color color,
    required bool bold,
    required double size,
  }) {
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
        ),
      ),
    )..layout();
    textPainter.paint(
      canvas,
      Offset(x - textPainter.width / 2, y - textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _StadiumMapPainter oldDelegate) {
    return oldDelegate.seats != seats ||
        oldDelegate.selectedColumn != selectedColumn ||
        oldDelegate.selectedTier != selectedTier ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
