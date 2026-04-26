import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/features/matches/domain/entities/match_entity.dart';
import 'package:my_app/features/seats/domain/usecases/book_seat_usecase.dart';
import 'package:my_app/features/seats/domain/usecases/get_seats_page_usecase.dart';
import 'package:my_app/features/seats/presentation/cubit/seat_selection_cubit.dart';
import 'package:my_app/features/seats/presentation/cubit/seat_selection_state.dart';
import 'package:my_app/features/seats/presentation/widgets/seat_tile.dart';
import 'package:my_app/features/tickets/domain/usecases/create_ticket_usecase.dart';
import 'package:my_app/features/tickets/presentation/cubit/tickets_cubit.dart';
import 'package:my_app/features/tickets/presentation/pages/ticket_detail_page.dart';
import 'package:intl/intl.dart';

class SeatSelectionPage extends StatelessWidget {
  const SeatSelectionPage({super.key, required this.match});

  final MatchEntity match;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SeatSelectionCubit(
        context.read<GetSeatsPageUseCase>(),
        context.read<BookSeatUseCase>(),
        context.read<CreateTicketUseCase>(),
      )..loadInitial(match.id),
      child: _SeatSelectionView(match: match),
    );
  }
}

class _SeatSelectionView extends StatelessWidget {
  const _SeatSelectionView({required this.match});

  final MatchEntity match;

  @override
  Widget build(BuildContext context) {
    final subtitle =
        '${match.stadiumName} • ${DateFormat('d MMM, HH:mm').format(match.dateTime)}';

    return Scaffold(
      appBar: AppBar(
        title: Text(match.matchName),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(28),
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        ),
      ),
      body: BlocConsumer<SeatSelectionCubit, SeatSelectionState>(
        listenWhen: (previous, current) =>
            previous.message != current.message ||
            previous.createdTicket != current.createdTicket,
        listener: (context, state) {
          final message = state.message;
          if (message != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(message)));
          }

          final createdTicket = state.createdTicket;
          if (createdTicket != null) {
            context.read<TicketsCubit>().refresh();
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => TicketDetailPage(ticket: createdTicket),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state.status == SeatSelectionStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == SeatSelectionStatus.failure &&
              state.visibleSeats.isEmpty) {
            return Center(
              child: FilledButton(
                onPressed: () =>
                    context.read<SeatSelectionCubit>().loadInitial(match.id),
                child: const Text('Retry loading seats'),
              ),
            );
          }

          return Column(
            children: [
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: const [
                    _LegendChip(label: 'Available', color: Colors.green),
                    SizedBox(width: 8),
                    _LegendChip(label: 'Booked', color: Colors.red),
                    SizedBox(width: 8),
                    _LegendChip(label: 'Selected', color: Colors.blue),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: state.visibleSeats.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1,
                  ),
                  itemBuilder: (context, index) {
                    final seat = state.visibleSeats[index];
                    return SeatTile(
                      seat: seat,
                      onTap: () => context
                          .read<SeatSelectionCubit>()
                          .selectSeat(seat.id),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    if (state.hasMore)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed:
                              state.status == SeatSelectionStatus.loadingMore
                              ? null
                              : () => context
                                    .read<SeatSelectionCubit>()
                                    .loadNextPage(),
                          child: state.status == SeatSelectionStatus.loadingMore
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Next 20 seats'),
                        ),
                      ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: state.status == SeatSelectionStatus.booking
                            ? null
                            : () => context
                                  .read<SeatSelectionCubit>()
                                  .buyTicket(match),
                        child: state.status == SeatSelectionStatus.booking
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Buy Ticket'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: color.withValues(alpha: 0.12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
    );
  }
}
