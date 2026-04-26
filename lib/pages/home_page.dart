import 'package:flutter/material.dart';
import 'package:my_app/data/mock_data.dart';
import 'package:my_app/models/travel_ticket.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.onOpenSearch,
    required this.onOpenTicket,
  });

  final VoidCallback onOpenSearch;
  final ValueChanged<TravelTicket> onOpenTicket;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF8F4EA), Color(0xFFE5F5F0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _Header(onOpenSearch: onOpenSearch),
            const SizedBox(height: 18),
            _PromoCard(onOpenSearch: onOpenSearch),
            const SizedBox(height: 20),
            const Text(
              'Mashhur yo\'nalishlar',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: Color(0xFF183A34),
              ),
            ),
            const SizedBox(height: 12),
            ...ticketOffers.take(3).map(
                  (ticket) => _OfferTile(
                    ticket: ticket,
                    onTap: () => onOpenTicket(ticket),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onOpenSearch});

  final VoidCallback onOpenSearch;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 24,
          backgroundColor: Color(0xFF0E7A6C),
          child: Icon(Icons.travel_explore, color: Colors.white),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Salom, Abdulloh',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF183A34),
                ),
              ),
              Text(
                'Bugungi safaringizni tanlang',
                style: TextStyle(color: Color(0xFF55766F)),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onOpenSearch,
          icon: const Icon(Icons.search_rounded),
          tooltip: 'Qidirish',
        ),
      ],
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.onOpenSearch});

  final VoidCallback onOpenSearch;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF0F8A78), Color(0xFF215F55)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Yangi mavsum chegirmalari',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Har bir bron uchun 15% cashback va tezkor bekor qilish imkoni.',
            style: TextStyle(color: Color(0xFFE6FFFA)),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onOpenSearch,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF9C66C),
              foregroundColor: const Color(0xFF20332F),
            ),
            child: const Text('Hozir bron qilish'),
          ),
        ],
      ),
    );
  }
}

class _OfferTile extends StatelessWidget {
  const _OfferTile({required this.ticket, required this.onTap});

  final TravelTicket ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white.withValues(alpha: 0.9),
      child: ListTile(
        onTap: onTap,
        title: Text(ticket.title),
        subtitle: Text('${ticket.from} -> ${ticket.to} | ${ticket.time}'),
        trailing: Text(
          '${ticket.price.toInt()} so\'m',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F8A78),
          ),
        ),
      ),
    );
  }
}
