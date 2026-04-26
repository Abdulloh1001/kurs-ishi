import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/features/matches/presentation/cubit/matches_cubit.dart';
import 'package:my_app/features/matches/presentation/cubit/matches_state.dart';
import 'package:my_app/features/matches/presentation/widgets/match_card.dart';
import 'package:my_app/features/seats/presentation/pages/seat_selection_page.dart';
import 'package:my_app/features/tickets/presentation/pages/tickets_page.dart';

class MatchesPage extends StatefulWidget {
  const MatchesPage({super.key});

  @override
  State<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends State<MatchesPage> {
  @override
  void initState() {
    super.initState();
    context.read<MatchesCubit>().loadMatches();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sport Matches'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const TicketsPage()),
              );
            },
            icon: const Icon(Icons.confirmation_number_outlined),
            tooltip: 'My Tickets',
          ),
        ],
      ),
      body: BlocConsumer<MatchesCubit, MatchesState>(
        listenWhen: (previous, current) =>
            previous.snackMessage != current.snackMessage &&
            current.snackMessage != null,
        listener: (context, state) {
          final text = state.snackMessage;
          if (text != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(text)));
          }
        },
        builder: (context, state) {
          if (state.status == MatchesStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == MatchesStatus.failure) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.errorMessage ?? 'Unknown error'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.read<MatchesCubit>().loadMatches(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => context.read<MatchesCubit>().loadMatches(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.matches.length,
              separatorBuilder: (_, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final match = state.matches[index];
                return MatchCard(
                  match: match,
                  onSelectSeat: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => SeatSelectionPage(match: match),
                      ),
                    );
                  },
                  onSetReminder: () {
                    context.read<MatchesCubit>().scheduleReminder(match);
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
