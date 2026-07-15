import 'package:flutter/material.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

final class PronunciationWidgetTestApp extends StatelessWidget {
  const PronunciationWidgetTestApp({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );
  }
}
