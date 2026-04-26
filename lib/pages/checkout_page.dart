import 'package:flutter/material.dart';
import 'package:my_app/models/travel_ticket.dart';
import 'package:my_app/navigation/app_routes.dart';

class CheckoutArgs {
  const CheckoutArgs({
    required this.ticket,
    required this.seatLabel,
    required this.passengerCount,
  });

  final TravelTicket ticket;
  final String seatLabel;
  final int passengerCount;
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.args});

  final CheckoutArgs args;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String _payment = 'card';

  @override
  Widget build(BuildContext context) {
    final total = widget.args.ticket.price * widget.args.passengerCount;

    return Scaffold(
      appBar: AppBar(title: const Text('To\'lov')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${widget.args.ticket.from} -> ${widget.args.ticket.to}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text('Sana: ${widget.args.ticket.date}'),
                  Text('Vaqt: ${widget.args.ticket.time}'),
                  Text('Joy: ${widget.args.seatLabel}'),
                  Text('Yo\'lovchi: ${widget.args.passengerCount}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'To\'lov usuli',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment<String>(
                value: 'card',
                icon: Icon(Icons.credit_card),
                label: Text('Bank karta'),
              ),
              ButtonSegment<String>(
                value: 'wallet',
                icon: Icon(Icons.account_balance_wallet_outlined),
                label: Text('Elektron hamyon'),
              ),
            ],
            selected: {_payment},
            onSelectionChanged: (selection) {
              setState(() {
                _payment = selection.first;
              });
            },
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF3FBF8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Jami: ${total.toInt()} so\'m',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: Color(0xFF116B5E),
              ),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () {
              final paidTicket = widget.args.ticket.copyWith(
                seatType: widget.args.seatLabel,
              );
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.ticketDetail,
                ModalRoute.withName(AppRoutes.shell),
                arguments: paidTicket,
              );
            },
            child: const Text('Tasdiqlash va to\'lash'),
          ),
        ],
      ),
    );
  }
}
