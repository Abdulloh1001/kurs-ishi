import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:my_app/core/currency/money_formatter.dart';
import 'package:my_app/core/i18n/app_localizations.dart';
import 'package:my_app/features/events/domain/entities/sport_event_entity.dart';
import 'package:my_app/features/payment/presentation/pages/ticket_success_page.dart';
import 'package:my_app/features/stadium/domain/entities/stadium_seat_entity.dart';
import 'package:my_app/features/stadium/domain/usecases/book_stadium_seat_usecase.dart';
import 'package:my_app/features/tickets/domain/entities/ticket_entity.dart';
import 'package:my_app/features/tickets/domain/usecases/create_ticket_usecase.dart';
import 'package:my_app/features/tickets/presentation/cubit/tickets_cubit.dart';
import 'package:my_app/shared/widgets/sport_style.dart';
import 'package:uuid/uuid.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({
    super.key,
    required this.event,
    required this.seats,
    required this.seatPrices,
  });

  final SportEventEntity event;
  final List<StadiumSeatEntity> seats;
  final Map<int, double> seatPrices;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool _loading = false;

  double get _subtotal =>
      widget.seats.fold<double>(0, (sum, s) => sum + (widget.seatPrices[s.id] ?? 0));

  double get _fee => _subtotal * 0.05;

  double get _total => _subtotal + _fee;

  Future<void> _payNow() async {
    setState(() => _loading = true);
    final bookSeat = context.read<BookStadiumSeatUseCase>();
    final createTicket = context.read<CreateTicketUseCase>();
    final ticketsCubit = context.read<TicketsCubit>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final createdTickets = <TicketEntity>[];
      for (final seat in widget.seats) {
        await bookSeat.call(eventId: widget.event.id, seatId: seat.id);

        final price = widget.seatPrices[seat.id] ?? 0;
        final ticket = TicketEntity(
          id: const Uuid().v4(),
          eventId: widget.event.id,
          matchName: widget.event.eventName,
          stadiumName: widget.event.stadiumName,
          seatNumber: seat.id,
          dateTime: widget.event.dateTime,
          section: seat.section.translationKey,
          pricePaid: price,
          seatLabel: seat.seatCode,
          city: widget.event.city,
          sportType: widget.event.sportType.label,
        );
        final created = await createTicket.call(ticket);
        createdTickets.add(created);
      }

      await ticketsCubit.refresh();
      if (!mounted) {
        return;
      }
      navigator.pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => TicketSuccessPage(
            tickets: createdTickets,
            totalPaid: _total,
          ),
        ),
        (route) => route.isFirst,
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text('${context.tr('checkout.failed')}: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final style = SportStyle.of(widget.event.sportType);
    final money = moneyFormatterOf(context);
    final seatCount = widget.seats.length;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('checkout.title'))),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: style.linear,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            style.icon,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.event.eventName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                '${widget.event.stadiumName} • ${widget.event.city}',
                                style: TextStyle(
                                  color:
                                      Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                DateFormat(
                                  'EEE, d MMM • HH:mm',
                                ).format(widget.event.dateTime),
                                style: TextStyle(
                                  color:
                                      Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr(
                              'checkout.yourSeats',
                              {'count': seatCount},
                            ),
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          for (int i = 0; i < widget.seats.length; i++) ...[
                            _SeatLine(
                              seat: widget.seats[i],
                              price: widget.seatPrices[widget.seats[i].id] ?? 0,
                              money: money,
                            ),
                            if (i != widget.seats.length - 1)
                              const Divider(height: 20),
                          ],
                          const Divider(height: 24, thickness: 1.2),
                          _Line(
                            label: context.tr('stadium.subtotal'),
                            value: money.formatUsd(_subtotal),
                          ),
                          const SizedBox(height: 8),
                          _Line(
                            label: context.tr('checkout.fee'),
                            value: money.formatUsd(_fee),
                          ),
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                context.tr('checkout.total'),
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                money.formatUsd(_total),
                                style: TextStyle(
                                  color: style.accent,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 22,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.shield_rounded, color: colors.primary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            seatCount == 1
                                ? context.tr('checkout.secureOne')
                                : context.tr('checkout.secure',
                                    {'count': seatCount}),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                MediaQuery.of(context).padding.bottom + 12,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  top: BorderSide(
                    color: colors.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
              ),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: style.accent,
                  foregroundColor: Colors.white,
                ),
                onPressed: _loading ? null : _payNow,
                icon: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : const Icon(Icons.lock_rounded),
                label: Text(
                  _loading
                      ? context.tr('checkout.processing')
                      : context.tr('checkout.pay',
                          {'total': money.formatUsd(_total)}),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeatLine extends StatelessWidget {
  const _SeatLine({
    required this.seat,
    required this.price,
    required this.money,
  });

  final StadiumSeatEntity seat;
  final double price;
  final MoneyFormatter money;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.event_seat_rounded,
            size: 18,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                seat.seatCode,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                context.tr(seat.section.translationKey),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Text(
          money.formatUsd(price),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
