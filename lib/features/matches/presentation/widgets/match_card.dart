import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_app/features/matches/domain/entities/match_entity.dart';

class MatchCard extends StatelessWidget {
  const MatchCard({
    super.key,
    required this.match,
    required this.onSelectSeat,
    required this.onSetReminder,
  });

  final MatchEntity match;
  final VoidCallback onSelectSeat;
  final VoidCallback onSetReminder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateText = DateFormat('EEE, d MMM • HH:mm').format(match.dateTime);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              match.matchName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(match.stadiumName, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(dateText, style: theme.textTheme.bodySmall),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: onSelectSeat,
                    child: const Text('Select Seat'),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  onPressed: onSetReminder,
                  icon: const Icon(Icons.notifications_active_outlined),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
