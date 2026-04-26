import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/core/currency/money_formatter.dart';
import 'package:my_app/core/i18n/app_localizations.dart';
import 'package:my_app/features/events/domain/entities/sport_event_entity.dart';
import 'package:my_app/features/payment/presentation/pages/checkout_page.dart';
import 'package:my_app/features/stadium/domain/entities/stadium_seat_entity.dart';
import 'package:my_app/features/stadium/domain/usecases/calculate_seat_price_usecase.dart';
import 'package:my_app/features/stadium/domain/usecases/get_stadium_seats_page_usecase.dart';
import 'package:my_app/features/stadium/presentation/cubit/stadium_cubit.dart';
import 'package:my_app/features/stadium/presentation/cubit/stadium_state.dart';
import 'package:my_app/features/stadium/presentation/widgets/stadium_oval_map.dart';
import 'package:my_app/features/stadium/presentation/widgets/stadium_seat_tile.dart';
import 'package:my_app/shared/widgets/sport_style.dart';

const int _tierRowCount = 15;

int _tierOf(StadiumSeatEntity seat) => seat.row <= _tierRowCount ? 1 : 2;

class StadiumSeatPage extends StatelessWidget {
  const StadiumSeatPage({super.key, required this.event});

  final SportEventEntity event;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          StadiumCubit(context.read<GetStadiumSeatsPageUseCase>())
            ..loadInitial(event.id),
      child: _StadiumSeatView(event: event),
    );
  }
}

class _StadiumSeatView extends StatefulWidget {
  const _StadiumSeatView({required this.event});

  final SportEventEntity event;

  @override
  State<_StadiumSeatView> createState() => _StadiumSeatViewState();
}

class _StadiumSeatViewState extends State<_StadiumSeatView> {
  int _selectedColumn = 1;
  int _selectedTier = 1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = SportStyle.of(widget.event.sportType);
    final money = moneyFormatterOf(context);

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<StadiumCubit, StadiumState>(
          builder: (context, state) {
            final selectedSeats = state.selectedSeats;
            final priceCalculator = context.read<CalculateSeatPriceUseCase>();

            double totalPrice = 0;
            final prices = <int, double>{};
            for (final seat in selectedSeats) {
              final price = priceCalculator.call(
                eventBasePrice: widget.event.basePrice,
                totalRows: 30,
                seatRow: seat.row,
                section: seat.section,
              );
              prices[seat.id] = price;
              totalPrice += price;
            }

            if (state.status == StadiumStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == StadiumStatus.failure) {
              return Center(
                child: Text(state.message ?? context.tr('stadium.loadFail')),
              );
            }

            final sectorSeats = state.seats
                .where((s) =>
                    s.column == _selectedColumn &&
                    _tierOf(s) == _selectedTier)
                .toList()
              ..sort((a, b) => a.row.compareTo(b.row));

            return Column(
              children: [
                _Header(event: widget.event, style: style),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant
                                  .withValues(alpha: 0.4),
                            ),
                          ),
                          padding: const EdgeInsets.all(6),
                          child: AspectRatio(
                            aspectRatio: 4 / 3,
                            child: InteractiveViewer(
                              minScale: 1.0,
                              maxScale: 3.5,
                              child: StadiumOvalMap(
                                seats: state.seats,
                                selectedColumn: _selectedColumn,
                                selectedTier: _selectedTier,
                                onSectorTap: (col, tier) => setState(() {
                                  _selectedColumn = col;
                                  _selectedTier = tier;
                                }),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _Legend(colors: theme.colorScheme),
                        const SizedBox(height: 12),
                        _SectorHeader(
                          column: _selectedColumn,
                          tier: _selectedTier,
                          sectorSeats: sectorSeats,
                          accent: style.accent,
                        ),
                        const SizedBox(height: 8),
                        _SectorSeats(
                          seats: sectorSeats,
                          selectedSeats: selectedSeats,
                          onTap: (seat) =>
                              context.read<StadiumCubit>().toggleSeat(seat),
                        ),
                      ],
                    ),
                  ),
                ),
                _BottomBar(
                  event: widget.event,
                  selectedSeats: selectedSeats,
                  prices: prices,
                  totalPrice: totalPrice,
                  moneyFormatter: money,
                  onClear: () => context.read<StadiumCubit>().clearSelection(),
                  accent: style.accent,
                  colors: theme.colorScheme,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.event, required this.style});

  final SportEventEntity event;
  final SportStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: style.linear,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.stadiumName.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  event.eventName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(style.icon, color: Colors.white, size: 26),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.colors});

  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        _LegendPill(
          label: context.tr('stadium.available'),
          color: const Color(0xFF22C55E),
        ),
        _LegendPill(
          label: context.tr('stadium.booked'),
          color: const Color(0xFFEF4444),
        ),
        _LegendPill(
          label: context.tr('stadium.selected'),
          color: const Color(0xFFEAB308),
        ),
        _LegendPill(
          label: context.tr('stadium.disabled'),
          color: const Color(0xFF94A3B8),
        ),
      ],
    );
  }
}

class _LegendPill extends StatelessWidget {
  const _LegendPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectorHeader extends StatelessWidget {
  const _SectorHeader({
    required this.column,
    required this.tier,
    required this.sectorSeats,
    required this.accent,
  });

  final int column;
  final int tier;
  final List<StadiumSeatEntity> sectorSeats;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final avail = sectorSeats
        .where((s) => s.availability == SeatAvailability.available)
        .length;
    final total = sectorSeats.length;
    final sectionLabel = sectorSeats.isNotEmpty
        ? context.tr(sectorSeats.first.section.translationKey)
        : '';
    final tierLabel = context.tr('stadium.tierLabel', {'n': tier});

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '$column',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.tr('stadium.sector')} $column • $tierLabel',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  sectionLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Text(
              context.tr('stadium.sectorAvail', {
                'avail': avail,
                'total': total,
              }),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectorSeats extends StatelessWidget {
  const _SectorSeats({
    required this.seats,
    required this.selectedSeats,
    required this.onTap,
  });

  final List<StadiumSeatEntity> seats;
  final List<StadiumSeatEntity> selectedSeats;
  final ValueChanged<StadiumSeatEntity> onTap;

  @override
  Widget build(BuildContext context) {
    if (seats.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          context.tr('stadium.tapSector'),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    // 15 seats arranged as 5 cols x 3 rows for compact display.
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      itemCount: seats.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 5,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        final seat = seats[index];
        final isSelected = selectedSeats.any((s) => s.id == seat.id);
        return StadiumSeatTile(
          seat: seat,
          isSelected: isSelected,
          onTap: () => onTap(seat),
        );
      },
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.event,
    required this.selectedSeats,
    required this.prices,
    required this.totalPrice,
    required this.moneyFormatter,
    required this.onClear,
    required this.accent,
    required this.colors,
  });

  final SportEventEntity event;
  final List<StadiumSeatEntity> selectedSeats;
  final Map<int, double> prices;
  final double totalPrice;
  final MoneyFormatter moneyFormatter;
  final VoidCallback onClear;
  final Color accent;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final count = selectedSeats.length;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        14,
        10,
        14,
        MediaQuery.of(context).padding.bottom + 10,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (count == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                context.tr('stadium.tapHint'),
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: accent.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.event_seat_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          count == 1
                              ? context.tr(
                                  'stadium.seatSelected',
                                  {'count': count},
                                )
                              : context.tr(
                                  'stadium.seatsSelected',
                                  {'count': count},
                                ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          selectedSeats.map((s) => s.seatCode).join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onClear,
                    icon: const Icon(Icons.close_rounded, size: 18),
                    tooltip: context.tr('clear'),
                  ),
                  Text(
                    moneyFormatter.formatUsd(totalPrice),
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
              ),
              onPressed: count == 0
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => CheckoutPage(
                            event: event,
                            seats: selectedSeats,
                            seatPrices: prices,
                          ),
                        ),
                      );
                    },
              icon: const Icon(Icons.payment_rounded),
              label: Text(
                count == 0
                    ? context.tr('stadium.proceed')
                    : context.tr('stadium.checkoutBtn', {
                        'count': count,
                        'total': moneyFormatter.formatUsd(totalPrice),
                      }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
