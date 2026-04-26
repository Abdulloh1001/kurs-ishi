import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_app/core/i18n/app_translations.dart';
import 'package:my_app/core/i18n/locale_cubit.dart';

class AppLocalizations {
  const AppLocalizations(this.language);

  final AppLanguage language;

  static AppLocalizations of(BuildContext context) {
    final language = context.read<LocaleCubit>().state;
    return AppLocalizations(language);
  }

  String t(String key, [Map<String, Object?> params = const {}]) {
    final table = appTranslations[language.code] ?? appTranslations['en']!;
    var value = table[key] ?? appTranslations['en']?[key] ?? key;
    params.forEach((k, v) {
      value = value.replaceAll('{$k}', '${v ?? ''}');
    });
    return value;
  }
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String tr(String key, [Map<String, Object?> params = const {}]) =>
      l10n.t(key, params);
}
