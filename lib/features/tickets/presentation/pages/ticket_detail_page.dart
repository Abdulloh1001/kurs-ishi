import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:my_app/core/currency/money_formatter.dart';
import 'package:my_app/core/i18n/app_localizations.dart';
import 'package:my_app/features/tickets/domain/entities/ticket_entity.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

class TicketDetailPage extends StatelessWidget {
  const TicketDetailPage({super.key, required this.ticket});

  final TicketEntity ticket;

  Future<void> _downloadPdf(
    BuildContext context, {
    required String downloadingMsg,
    required String savedMsg,
    required String failMsg,
    required String openLabel,
  }) async {
    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(downloadingMsg),
        duration: const Duration(seconds: 30),
      ),
    );

    try {
      final response = await http.get(Uri.parse(ticket.pdfUrl));
      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        throw HttpException('HTTP ${response.statusCode}');
      }

      final file = await _writePdfToDevice(
        bytes: response.bodyBytes,
        ticketId: ticket.id,
      );

      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('$savedMsg\n${file.path}'),
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: openLabel,
            onPressed: () => OpenFilex.open(file.path),
          ),
        ),
      );
    } catch (_) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(failMsg)));
    }
  }

  Future<File> _writePdfToDevice({
    required Uint8List bytes,
    required String ticketId,
  }) async {
    final dir = await _resolveSaveDirectory();
    final fileName =
        'sport-arena-ticket-${ticketId.substring(0, ticketId.length < 8 ? ticketId.length : 8)}.pdf';
    final file = File('${dir.path}${Platform.pathSeparator}$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  Future<Directory> _resolveSaveDirectory() async {
    if (Platform.isAndroid) {
      final base = await getExternalStorageDirectory();
      if (base != null) {
        final downloads = Directory('${base.path}/Download');
        if (!await downloads.exists()) {
          await downloads.create(recursive: true);
        }
        return downloads;
      }
    }
    if (Platform.isLinux || Platform.isMacOS || Platform.isWindows) {
      final downloads = await getDownloadsDirectory();
      if (downloads != null) return downloads;
    }
    return getApplicationDocumentsDirectory();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final money = moneyFormatterOf(context);
    final date = DateFormat('EEE, d MMM yyyy').format(ticket.dateTime);
    final time = DateFormat('HH:mm').format(ticket.dateTime);
    final seatText = ticket.seatLabel ?? '#${ticket.seatNumber}';
    final sectionText = _sectionText(context, ticket.section);
    final downloadingMsg = context.tr('tickets.pdfDownloading');
    final savedMsg = context.tr('tickets.pdfSaved');
    final failMsg = context.tr('tickets.pdfDownloadFailed');
    final openLabel = context.tr('tickets.pdfOpen');

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('tickets.eTicket'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: colors.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colors.primary,
                            colors.primary.withValues(alpha: 0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(26),
                          topRight: Radius.circular(26),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.confirmation_number_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            ticket.matchName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ticket.stadiumName,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          _DetailBlock(
                              label: context.tr('tickets.date'), value: date),
                          _DetailBlock(
                              label: context.tr('tickets.time'), value: time),
                          _DetailBlock(
                              label: context.tr('tickets.seat'),
                              value: seatText),
                        ],
                      ),
                    ),
                    if (ticket.section != null || ticket.pricePaid != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        child: Row(
                          children: [
                            if (ticket.section != null)
                              _DetailBlock(
                                label: context.tr('tickets.section'),
                                value: sectionText,
                              ),
                            if (ticket.pricePaid != null)
                              _DetailBlock(
                                label: context.tr('tickets.paid'),
                                value: money.formatUsd(ticket.pricePaid!),
                              ),
                          ],
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: CustomPaint(
                        size: const Size(double.infinity, 1),
                        painter: _DashedPainter(color: colors.outlineVariant),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: colors.outlineVariant,
                              ),
                            ),
                            child: QrImageView(
                              data: ticket.qrPayload,
                              size: 220,
                              version: QrVersions.auto,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: Colors.black,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: Colors.black,
                              ),
                              errorStateBuilder: (context, error) => const Center(
                                child: Icon(
                                  Icons.qr_code_2_outlined,
                                  size: 80,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            context.tr('tickets.showCode'),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'ID: ${ticket.id}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontFamily: 'monospace',
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => _downloadPdf(
                                context,
                                downloadingMsg: downloadingMsg,
                                savedMsg: savedMsg,
                                failMsg: failMsg,
                                openLabel: openLabel,
                              ),
                              icon: const Icon(
                                Icons.download_rounded,
                              ),
                              label: Text(context.tr('tickets.downloadPdf')),
                            ),
                          ),
                        ],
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

String _sectionText(BuildContext context, String? section) {
  if (section == null || section.isEmpty) {
    return 'General';
  }
  if (section.startsWith('section.')) {
    return context.tr(section);
  }
  return section;
}

class _DetailBlock extends StatelessWidget {
  const _DetailBlock({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _DashedPainter extends CustomPainter {
  _DashedPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const dashWidth = 5.0;
    const dashGap = 4.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashWidth, 0), paint);
      x += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedPainter oldDelegate) =>
      oldDelegate.color != color;
}
