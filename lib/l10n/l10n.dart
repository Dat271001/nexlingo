import 'package:flutter/widgets.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

abstract final class L10n {
  static const List<Locale> supportedLocales =
      AppLocalizations.supportedLocales;

  static const LocalizationsDelegate<AppLocalizations> delegate =
      AppLocalizations.delegate;
}
