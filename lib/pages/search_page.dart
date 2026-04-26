import 'package:flutter/material.dart';
import 'package:my_app/data/mock_data.dart';
import 'package:my_app/models/travel_ticket.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({
    super.key,
    this.initialQuery,
    required this.onSelectTicket,
  });

  final String? initialQuery;
  final ValueChanged<TravelTicket> onSelectTicket;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _controller.text.toLowerCase();
    final filtered = ticketOffers.where((ticket) {
      final hay = '${ticket.title} ${ticket.from} ${ticket.to}'.toLowerCase();
      return hay.contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Chipta qidirish')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: TextField(
              controller: _controller,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Masalan: Toshkent -> Samarqand',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
              itemBuilder: (context, index) {
                final ticket = filtered[index];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    title: Text(ticket.title),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '${ticket.from} -> ${ticket.to}\n'
                        '${ticket.date} | ${ticket.time} | ${ticket.duration}',
                      ),
                    ),
                    isThreeLine: true,
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${ticket.price.toInt()} so\'m',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        FilledButton(
                          onPressed: () => widget.onSelectTicket(ticket),
                          child: const Text('Tanlash'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
