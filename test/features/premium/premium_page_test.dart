import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/premium/presentation/premium_page.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../../app/router/navigation_capture.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  for (final (width, scale, dark, language) in [
    (320.0, 1.6, false, 'vi'),
    (390.0, 1.0, true, 'en'),
    (640.0, 1.3, false, 'en'),
  ]) {
    testWidgets(
      'Premium preserves selection and exits at $width/$scale/$language',
      (tester) async {
        tester.view.physicalSize = Size(width, 780);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        PremiumPlan? selected;
        var support = 0;
        var close = 0;
        final boundary = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            theme: navigationCaptureTheme(
              dark ? AppTheme.dark() : AppTheme.light(),
            ),
            locale: Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => RepaintBoundary(
              key: boundary,
              child: MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
            ),
            home: PremiumPage(
              onUpgradePressed: (plan) => selected = plan,
              onClose: () => close++,
              onSupportPressed: () => support++,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await captureNavigation(
          tester,
          boundary,
          'premium-$width-$language-$dark',
        );
        final action = find.byKey(const Key('premiumUpgrade'));
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        await tester.tap(action);
        expect(selected, PremiumPlan.oneYear);
        final lifetime = find.byKey(const ValueKey('premiumPlan-lifetime'));
        await tester.ensureVisible(lifetime);
        await tester.pumpAndSettle();
        await tester.tap(lifetime);
        await tester.pumpAndSettle();
        await tester.ensureVisible(action);
        await tester.pumpAndSettle();
        await captureNavigation(tester, boundary, 'premium-$width-actions');
        await tester.tap(action);
        expect(selected, PremiumPlan.lifetime);
        final supportAction = find.text(
          language == 'vi' ? 'Hỗ trợ' : 'Support',
        );
        await tester.ensureVisible(supportAction);
        await tester.pumpAndSettle();
        await tester.tap(supportAction);
        expect(support, 1);
        await tester.tap(find.byIcon(Icons.close_rounded));
        expect(close, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
