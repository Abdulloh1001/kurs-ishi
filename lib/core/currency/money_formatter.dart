import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:my_app/core/currency/currency_cubit.dart';

class MoneyFormatter {
  const MoneyFormatter({required this.currency, required this.usdToUzsRate});

  final AppCurrency currency;
  final double usdToUzsRate;

  String formatUsd(double usdAmount, {bool decimals = true}) {
    switch (currency) {
      case AppCurrency.uzs:
        final uzs = usdAmount * usdToUzsRate;
        final formatter = NumberFormat.decimalPattern('uz_UZ');
        return "${formatter.format(uzs.round())} so'm";
      case AppCurrency.usd:
        if (decimals) {
          return '\$${usdAmount.toStringAsFixed(2)}';
        }
        return '\$${usdAmount.toStringAsFixed(0)}';
    }
  }
}

MoneyFormatter moneyFormatterOf(BuildContext context) {
  final state = context.watch<CurrencyCubit>().state;
  return MoneyFormatter(
    currency: state.currency,
    usdToUzsRate: state.usdToUzsRate,
  );
}
