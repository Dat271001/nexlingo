import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

Finder pronunciationContentScrollable(Key screenKey) => find.descendant(
  of: find.byKey(screenKey),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is Scrollable && widget.axisDirection == AxisDirection.down,
  ),
);

final class PronunciationLearningWidgetTestApp extends StatelessWidget {
  const PronunciationLearningWidgetTestApp({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    );
  }
}

Future<void> pumpPronunciationLearningWidget(
  WidgetTester tester, {
  required Widget child,
}) {
  return tester.pumpWidget(PronunciationLearningWidgetTestApp(child: child));
}

Future<List<FlutterErrorDetails>> captureFlutterErrors(
  WidgetTester tester,
  Future<void> Function() body,
) async {
  final errors = <FlutterErrorDetails>[];
  final previous = FlutterError.onError;
  FlutterError.onError = errors.add;
  try {
    await body();
  } finally {
    FlutterError.onError = previous;
  }
  return errors;
}

Future<void> resetPronunciationLearningWidgetTree(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}
