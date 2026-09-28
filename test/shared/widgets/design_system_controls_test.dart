import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/widgets/nexlingo_bottom_sheet.dart';
import 'package:nexlingo/shared/widgets/nexlingo_notice.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';

import '../../app/router/navigation_capture.dart';

void main() {
  setUpAll(loadNavigationCaptureFonts);
  testWidgets('primary label wraps; loading and disabled block callbacks', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var taps = 0;
    Future<void> pump({bool loading = false, bool enabled = true}) =>
        tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
              child: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: NexLingoPrimaryButton(
                    label: 'Continue with the selected learning activity',
                    loading: loading,
                    onPressed: enabled ? () => taps++ : null,
                  ),
                ),
              ),
            ),
          ),
        );
    await pump();
    final idleSize = tester.getSize(find.byType(FilledButton));
    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(52),
    );
    await tester.tap(find.byType(FilledButton));
    expect(taps, 1);
    await pump(loading: true);
    expect(tester.getSize(find.byType(FilledButton)), idleSize);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await pump(enabled: false);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'sheet keeps large text and bottom action reachable above keyboard',
    (tester) async {
      tester.view.physicalSize = const Size(320, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final boundary = GlobalKey();
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: navigationCaptureTheme(AppTheme.dark()),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => RepaintBoundary(
            key: boundary,
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.6),
                viewInsets: const EdgeInsets.only(bottom: 240),
              ),
              child: child!,
            ),
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                child: const Text('open'),
                onPressed: () async {
                  result = await showNexLingoBottomSheet<bool>(
                    context: context,
                    builder: (context) => Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.viewInsetsOf(context).bottom,
                      ),
                      child: SafeArea(
                        top: false,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Lựa chọn học tập',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 16),
                              const NexLingoNotice(
                                message:
                                    'Nội dung đã tải vẫn được giữ khi kết nối gián đoạn.',
                                tone: NexLingoNoticeTone.warning,
                              ),
                              const SizedBox(height: 16),
                              NexLingoPrimaryButton(
                                label: 'Tiếp tục',
                                onPressed: () => Navigator.pop(context, true),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.byType(FilledButton).hitTestable(), findsOneWidget);
      expect(
        tester.getRect(find.byType(FilledButton)).bottom,
        lessThanOrEqualTo(540),
      );
      await captureNavigation(tester, boundary, 'shared-sheet-320-dark-large');
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}
