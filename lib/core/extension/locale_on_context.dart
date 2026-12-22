import 'package:flutter/widgets.dart';
import 'package:weider/core/constants/language_enum.dart';

extension LocaleOnContext on BuildContext {
  Locale get locale => Localizations.localeOf(this);
  AppLanguage get langCode => AppLanguage.values.firstWhere(
    (element) => element.name == locale.languageCode,
  );
}
