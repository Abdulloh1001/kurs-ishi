import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/core/currency/currency_cubit.dart';
import 'package:my_app/core/currency/money_formatter.dart';
import 'package:my_app/core/i18n/app_localizations.dart';
import 'package:my_app/features/cards/domain/entities/bank_card_entity.dart';
import 'package:my_app/features/cards/presentation/cubit/cards_cubit.dart';

Future<void> showTransferDialog(
  BuildContext context, {
  BankCardEntity? preselect,
}) async {
  final cards = context.read<CardsCubit>().state.bankCards;
  if (cards.isEmpty) {
    return;
  }
  await showDialog<void>(
    context: context,
    builder: (_) => _TransferDialog(
      preselectId: preselect?.id ?? cards.first.id,
    ),
  );
}

class _TransferDialog extends StatefulWidget {
  const _TransferDialog({required this.preselectId});

  final String preselectId;

  @override
  State<_TransferDialog> createState() => _TransferDialogState();
}

class _TransferDialogState extends State<_TransferDialog> {
  late String _selectedId = widget.preselectId;
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cards = context.watch<CardsCubit>().state.bankCards;
    final currencyState = context.watch<CurrencyCubit>().state;
    final money = MoneyFormatter(
      currency: currencyState.currency,
      usdToUzsRate: currencyState.usdToUzsRate,
    );
    final currencyLabel =
        currencyState.currency == AppCurrency.uzs ? "so'm" : '\$';

    return AlertDialog(
      title: Text(context.tr('cards.transferTitle')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('cards.fromCard'),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _selectedId,
            items: cards
                .map(
                  (c) => DropdownMenuItem<String>(
                    value: c.id,
                    child: Text(
                      '${c.maskedNumber} • ${money.formatUsd(c.balanceUsd)}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => _selectedId = v ?? _selectedId),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: context.tr(
                'cards.amount',
                {'currency': currencyLabel},
              ),
              prefixIcon: const Icon(Icons.payments_rounded),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr('cards.cancel')),
        ),
        FilledButton(
          onPressed: () => _send(money, currencyState),
          child: Text(context.tr('cards.send')),
        ),
      ],
    );
  }

  void _send(MoneyFormatter money, CurrencyState currency) {
    final raw = double.tryParse(_amount.text.replaceAll(',', '.'));
    if (raw == null || raw <= 0) {
      _showError(context.tr('transfer.errorInvalid'));
      return;
    }
    final amountUsd = currency.currency == AppCurrency.uzs
        ? raw / currency.usdToUzsRate
        : raw;
    final errorKey = context.read<CardsCubit>().transferToSportGames(
          cardId: _selectedId,
          amountUsd: amountUsd,
        );
    if (errorKey != null) {
      _showError(context.tr(errorKey));
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          context.tr(
            'cards.transferSuccess',
            {'amount': money.formatUsd(amountUsd)},
          ),
        ),
        backgroundColor: const Color(0xFF22C55E),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }
}
