import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_app/core/currency/money_formatter.dart';
import 'package:my_app/core/i18n/app_localizations.dart';
import 'package:my_app/features/tickets/domain/entities/ticket_entity.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class TicketSuccessPage extends StatelessWidget {
  const TicketSuccessPage({
    super.key,
    required this.tickets,
    required this.totalPaid,
  });

  final List<TicketEntity> tickets;
  final double totalPaid;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final money = moneyFormatterOf(context);
    final first = tickets.first;
    final date = DateFormat('EEE, d MMM').format(first.dateTime);
    final time = DateFormat('HH:mm').format(first.dateTime);
    final count = tickets.length;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4F46E5), Color(0xFFF97316)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_rounded,
                        color: Colors.white,
                        size: 72,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      count == 1
                          ? context.tr('success.confirmedOne')
                          : context.tr('success.confirmedMany',
                              {'count': count}),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      context.tr('success.totalPaid',
                          {'total': money.formatUsd(totalPaid)}),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('success.seeYou'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          Text(
                            first.matchName,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$date • $time',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 18),
                          for (int i = 0; i < tickets.length; i++) ...[
                            _TicketBlock(
                              ticket: tickets[i],
                              money: money,
                            ),
                            if (i != tickets.length - 1)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 14),
                                child: Divider(height: 1),
                              ),
                          ],
                          const Divider(height: 28, thickness: 1.2),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                context.tr('checkout.total'),
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                money.formatUsd(totalPaid),
                                style: TextStyle(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                        ),
                        onPressed: () => Navigator.of(context)
                            .popUntil((route) => route.isFirst),
                        icon: const Icon(Icons.home_rounded),
                        label: Text(context.tr('success.back')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TicketBlock extends StatelessWidget {
  const _TicketBlock({required this.ticket, required this.money});

  final TicketEntity ticket;
  final MoneyFormatter money;

  Future<void> _downloadPdf(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final failMsg = context.tr('tickets.pdfOpenFailed');
    try {
      final uri = Uri.parse(ticket.pdfUrl);
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        messenger.showSnackBar(SnackBar(content: Text(failMsg)));
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failMsg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: QrImageView(
            data: ticket.qrPayload,
            size: 160,
            version: QrVersions.auto,
            eyeStyle: const QrEyeStyle(
              eyeShape: QrEyeShape.square,
              color: Colors.black,
            ),
            dataModuleStyle: const QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          context.tr('tickets.showCode'),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _downloadPdf(context),
            icon: const Icon(Icons.download_rounded, size: 18),
            label: Text(context.tr('tickets.downloadPdf')),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _Stat(
              label: context.tr('success.seat'),
              value: ticket.seatLabel ?? '#${ticket.seatNumber}',
            ),
            _Stat(
              label: context.tr('success.section'),
              value: _sectionLabel(context, ticket.section),
            ),
            _Stat(
              label: context.tr('success.price'),
              value: ticket.pricePaid != null
                  ? money.formatUsd(ticket.pricePaid!)
                  : '-',
            ),
          ],
        ),
      ],
    );
  }
}

String _sectionLabel(BuildContext context, String? section) {
  if (section == null || section.isEmpty) {
    return 'General';
  }
  if (section.startsWith('section.')) {
    return context.tr(section);
  }
  return section;
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 1.3,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        ),
      ],
    );
  }
}
