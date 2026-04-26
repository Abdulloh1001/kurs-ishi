import 'package:flutter/material.dart';
import 'package:my_app/models/travel_ticket.dart';
import 'package:my_app/navigation/app_routes.dart';
import 'package:my_app/pages/checkout_page.dart';

class SeatSelectionPage extends StatefulWidget {
  const SeatSelectionPage({super.key, required this.ticket});

  final TravelTicket ticket;

  @override
  State<SeatSelectionPage> createState() => _SeatSelectionPageState();
}

class _SeatSelectionPageState extends State<SeatSelectionPage> {
  final List<String> _seats = const [
    'A1', 'A2', 'A3', 'A4',
    'B1', 'B2', 'B3', 'B4',
    'C1', 'C2', 'C3', 'C4',
    'D1', 'D2', 'D3', 'D4',
  ];
  String? _selectedSeat;
  int _passengers = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Joy tanlash')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.ticket.from} -> ${widget.ticket.to}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text('${widget.ticket.date} | ${widget.ticket.time}'),
            const SizedBox(height: 16),
            const Text('Bo\'sh joylar'),
            const SizedBox(height: 8),
            Expanded(
              child: GridView.builder(
                itemCount: _seats.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemBuilder: (_, index) {
                  final seat = _seats[index];
                  final isSelected = _selectedSeat == seat;
                  return InkWell(
                    onTap: () => setState(() => _selectedSeat = seat),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: isSelected
                            ? const Color(0xFF0F8A78)
                            : const Color(0xFFF0F4F3),
                        border: Border.all(color: const Color(0xFFB6D7CF)),
                      ),
                      child: Text(
                        seat,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: isSelected ? Colors.white : const Color(0xFF244B44),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Row(
              children: [
                const Text('Yo\'lovchilar soni:'),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: _passengers > 1
                      ? () => setState(() => _passengers--)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_passengers'),
                IconButton(
                  onPressed: () => setState(() => _passengers++),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _selectedSeat == null
                    ? null
                    : () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.checkout,
                          arguments: CheckoutArgs(
                            ticket: widget.ticket,
                            seatLabel: _selectedSeat!,
                            passengerCount: _passengers,
                          ),
                        );
                      },
                child: const Text('Davom etish'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
