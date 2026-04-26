import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/core/i18n/app_localizations.dart';
import 'package:my_app/features/events/presentation/pages/home_events_page.dart';
import 'package:my_app/features/profile/presentation/pages/profile_page.dart';
import 'package:my_app/features/tickets/presentation/pages/tickets_page.dart';
import 'package:my_app/features/tickets/presentation/cubit/tickets_cubit.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    context.read<TicketsCubit>().refresh();
  }

  @override
  Widget build(BuildContext context) {
    const pages = <Widget>[
      HomeEventsPage(),
      TicketsPage(),
      ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (value) => setState(() => _index = value),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.stadium_outlined),
                  selectedIcon: const Icon(Icons.stadium_rounded),
                  label: context.tr('nav.events'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.confirmation_number_outlined),
                  selectedIcon: const Icon(Icons.confirmation_number_rounded),
                  label: context.tr('nav.tickets'),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person_outline_rounded),
                  selectedIcon: const Icon(Icons.person_rounded),
                  label: context.tr('nav.profile'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
