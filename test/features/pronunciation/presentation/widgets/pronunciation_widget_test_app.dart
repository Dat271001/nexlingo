import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

final class PronunciationWidgetTestApp extends StatelessWidget {
  const PronunciationWidgetTestApp({this.child, this.router, super.key})
      : assert(child != null || router != null);

  final Widget? child;
  final GoRouter? router;

  @override
  Widget build(BuildContext context) {
    if (router != null) {
      return MaterialApp.router(
        routerConfig: router!,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      );
    }
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );
  }
}
