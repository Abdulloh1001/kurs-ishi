import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/core/currency/currency_cubit.dart';
import 'package:my_app/core/i18n/app_localizations.dart';
import 'package:my_app/features/cards/presentation/cubit/cards_cubit.dart';

Future<void> showAddCardDialog(BuildContext context) async {
  await showDialog<void>(
    context: context,
    builder: (_) => const _AddCardDialog(),
  );
}

class _AddCardDialog extends StatefulWidget {
  const _AddCardDialog();

  @override
  State<_AddCardDialog> createState() => _AddCardDialogState();
}

class _AddCardDialogState extends State<_AddCardDialog> {
  final _formKey = GlobalKey<FormState>();
  final _holder = TextEditingController();
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _balance = TextEditingController();

  @override
  void dispose() {
    _holder.dispose();
    _number.dispose();
    _expiry.dispose();
    _balance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currency = context.watch<CurrencyCubit>().state;
    final currencyLabel = currency.currency == AppCurrency.uzs ? "so'm" : '\$';

    return AlertDialog(
      title: Text(context.tr('cards.addCard')),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _holder,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: context.tr('cards.form.holder'),
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                validator: (v) =>
                    (v == null || v.trim().length < 2) ? '!' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _number,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(16),
                ],
                decoration: InputDecoration(
                  labelText: context.tr('cards.form.number'),
                  prefixIcon: const Icon(Icons.credit_card_rounded),
                ),
                validator: (v) {
                  final digits = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                  return digits.length == 16 ? null : '!';
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _expiry,
                      keyboardType: TextInputType.datetime,
                      inputFormatters: [
                        _ExpiryFormatter(),
                        LengthLimitingTextInputFormatter(5),
                      ],
                      decoration: InputDecoration(
                        labelText: context.tr('cards.form.expiry'),
                        hintText: '12/29',
                      ),
                      validator: (v) {
                        final value = v ?? '';
                        final reg = RegExp(r'^(0[1-9]|1[0-2])/\d{2}$');
                        return reg.hasMatch(value) ? null : '!';
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _balance,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: context.tr(
                          'cards.form.balance',
                          {'currency': currencyLabel},
                        ),
                      ),
                      validator: (v) {
                        final parsed = double.tryParse(
                          (v ?? '').replaceAll(',', '.'),
                        );
                        return (parsed != null && parsed >= 0) ? null : '!';
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr('cards.cancel')),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(context.tr('cards.form.save')),
        ),
      ],
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final currency = context.read<CurrencyCubit>().state;
    final entered = double.parse(_balance.text.replaceAll(',', '.'));
    final balanceUsd = currency.currency == AppCurrency.uzs
        ? entered / currency.usdToUzsRate
        : entered;

    context.read<CardsCubit>().addCard(
          holderName: _holder.text.trim(),
          number: _number.text.trim(),
          expiry: _expiry.text.trim(),
          balanceUsd: balanceUsd,
        );
    Navigator.pop(context);
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final trimmed = digits.length > 4 ? digits.substring(0, 4) : digits;
    String formatted;
    if (trimmed.length >= 3) {
      formatted = '${trimmed.substring(0, 2)}/${trimmed.substring(2)}';
    } else {
      formatted = trimmed;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
