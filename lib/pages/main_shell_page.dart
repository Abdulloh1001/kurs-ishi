import 'package:flutter/material.dart';
import 'package:my_app/models/travel_ticket.dart';
import 'package:my_app/navigation/app_routes.dart';
import 'package:my_app/pages/bookings_page.dart';
import 'package:my_app/pages/home_page.dart';
import 'package:my_app/pages/profile_page.dart';
import 'package:my_app/pages/search_page.dart';

class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _currentIndex = 0;

  void _openTicketDetail(TravelTicket ticket) {
    Navigator.pushNamed(
      context,
      AppRoutes.ticketDetail,
      arguments: ticket,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        onOpenSearch: () => setState(() => _currentIndex = 1),
        onOpenTicket: _openTicketDetail,
      ),
      SearchPage(
        onSelectTicket: (ticket) {
          Navigator.pushNamed(
            context,
            AppRoutes.seatSelection,
            arguments: ticket,
          );
        },
      ),
      BookingsPage(onOpenTicket: _openTicketDetail),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Bosh sahifa',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Qidiruv',
          ),
          NavigationDestination(
            icon: Icon(Icons.confirmation_number_outlined),
            selectedIcon: Icon(Icons.confirmation_number),
            label: 'Bronlar',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
