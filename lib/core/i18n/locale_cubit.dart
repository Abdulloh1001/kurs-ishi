import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AppLanguage { uz, en, ru }

extension AppLanguageX on AppLanguage {
  String get code {
    switch (this) {
      case AppLanguage.uz:
        return 'uz';
      case AppLanguage.en:
        return 'en';
      case AppLanguage.ru:
        return 'ru';
    }
  }

  String get nativeLabel {
    switch (this) {
      case AppLanguage.uz:
        return 'O‘zbekcha';
      case AppLanguage.en:
        return 'English';
      case AppLanguage.ru:
        return 'Русский';
    }
  }

  Locale get locale => Locale(code);
}

class LocaleCubit extends Cubit<AppLanguage> {
  LocaleCubit() : super(AppLanguage.uz);

  void setLanguage(AppLanguage language) => emit(language);
}
