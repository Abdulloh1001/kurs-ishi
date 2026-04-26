import 'package:flutter/material.dart';
import 'package:my_app/models/travel_ticket.dart';

class TicketDetailPage extends StatelessWidget {
  const TicketDetailPage({super.key, required this.ticket});

  final TravelTicket ticket;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Elektron chipta')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF11584D), Color(0xFF0B8C78)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'CHIPTA TASDIQLANDI',
                  style: TextStyle(
                    color: Color(0xFFDFFEF7),
                    fontSize: 12,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${ticket.from} -> ${ticket.to}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${ticket.date} | ${ticket.time}',
                  style: const TextStyle(color: Color(0xFFE8FFFB)),
                ),
                Text(
                  'Joy: ${ticket.seatType ?? '-'} | ID: ${ticket.id}',
                  style: const TextStyle(color: Color(0xFFE8FFFB)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFD7EAE4)),
            ),
            alignment: Alignment.center,
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.qr_code_2_rounded, size: 82, color: Color(0xFF1A5F55)),
                SizedBox(height: 8),
                Text('Skaner uchun QR kod'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Orqaga qaytish'),
          ),
        ],
      ),
    );
  }
}
