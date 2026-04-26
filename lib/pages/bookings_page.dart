import 'package:flutter/material.dart';
import 'package:my_app/data/mock_data.dart';
import 'package:my_app/models/travel_ticket.dart';

class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key, required this.onOpenTicket});

  final ValueChanged<TravelTicket> onOpenTicket;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mening bronlarim')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bookingHistory.length,
        itemBuilder: (context, index) {
          final booking = bookingHistory[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              onTap: () => onOpenTicket(booking),
              title: Text('${booking.from} -> ${booking.to}'),
              subtitle: Text('${booking.date} | Joy: ${booking.seatType ?? '-'}'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
            ),
          );
        },
      ),
    );
  }
}
