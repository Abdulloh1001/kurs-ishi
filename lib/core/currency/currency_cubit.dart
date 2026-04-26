import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AppCurrency { uzs, usd }

extension AppCurrencyX on AppCurrency {
  String get code {
    switch (this) {
      case AppCurrency.uzs:
        return 'UZS';
      case AppCurrency.usd:
        return 'USD';
    }
  }
}

@immutable
class CurrencyState {
  const CurrencyState({
    required this.currency,
    required this.usdToUzsRate,
  });

  final AppCurrency currency;
  final double usdToUzsRate;

  CurrencyState copyWith({AppCurrency? currency, double? usdToUzsRate}) {
    return CurrencyState(
      currency: currency ?? this.currency,
      usdToUzsRate: usdToUzsRate ?? this.usdToUzsRate,
    );
  }
}

class CurrencyCubit extends Cubit<CurrencyState> {
  CurrencyCubit()
      : super(const CurrencyState(
          currency: AppCurrency.uzs,
          usdToUzsRate: 12500,
        ));

  void setCurrency(AppCurrency currency) {
    emit(state.copyWith(currency: currency));
  }

  void setRate(double rate) {
    emit(state.copyWith(usdToUzsRate: rate));
  }
}
