import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/speaking/data/dto/speaking_dtos.dart';
import 'package:nexlingo/features/speaking/presentation/widgets/speaking_improvement_sheet.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

import '../speaking_fixtures.dart';

final _captureKey = GlobalKey();

void main() {
  setUpAll(() async {
    if (!const bool.fromEnvironment('SPEAKING_CAPTURE')) return;
    final config =
        jsonDecode(File('.dart_tool/package_config.json').readAsStringSync())
            as Map<String, dynamic>;
    final packages = (config['packages'] as List).cast<Map<String, dynamic>>();
    final root = Uri.parse(
      packages.firstWhere((p) => p['name'] == 'flutter')['rootUri'] as String,
    );
    final fonts = root
        .replace(path: '${root.path}/')
        .resolve('../../bin/cache/artifacts/material_fonts/');
    final roboto = FontLoader('Roboto');
    for (final name in [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
    ]) {
      roboto.addFont(
        File.fromUri(
          fonts.resolve(name),
        ).readAsBytes().then(ByteData.sublistView),
      );
    }
    await roboto.load();
    await (FontLoader('MaterialIcons')..addFont(
          File.fromUri(
            fonts.resolve('MaterialIcons-Regular.otf'),
          ).readAsBytes().then(ByteData.sublistView),
        ))
        .load();
  });
  Future<void> mount(
    WidgetTester tester, {
    String status = 'COMPLETED',
    List<Map<String, String>> items = const [],
    double scale = 1,
  }) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final turn = SpeakingTurnDto.fromJson({
      ...speakingTurnJson(id: 102, index: 2, speaker: 'STUDENT'),
      'evaluationStatus': status,
      'vocabularySuggestions': items,
    }).toDomain();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: RepaintBoundary(key: _captureKey, child: child!),
        ),
        home: Scaffold(body: SpeakingImprovementAction(turn: turn)),
      ),
    );
  }

  const suggestion = {
    'original': "I'm done",
    'suggestion': "I'd like to check in",
    'reason': 'Use a check-in request.',
  };
  testWidgets('only completed actionable feedback shows Improve', (
    tester,
  ) async {
    await mount(tester, status: 'PENDING', items: [suggestion]);
    expect(find.byType(OutlinedButton), findsNothing);
    await mount(tester, items: const []);
    expect(find.byType(OutlinedButton), findsNothing);
    await mount(
      tester,
      items: const [
        {'original': 'Hello', 'suggestion': 'Hello'},
      ],
    );
    expect(find.byType(OutlinedButton), findsNothing);
    await mount(tester, items: [suggestion]);
    expect(find.text('Cải thiện'), findsOneWidget);
    expect(find.text(suggestion['reason']!), findsNothing);
  });
  for (final scale in [1.0, 1.6]) {
    testWidgets('sheet opens and dismisses at 320px / $scale', (tester) async {
      await mount(tester, items: [suggestion], scale: scale);
      await tester.tap(find.text('Cải thiện'));
      await tester.pumpAndSettle();
      expect(find.text('Cải thiện câu'), findsOneWidget);
      expect(find.text(suggestion['original']!), findsOneWidget);
      expect(find.text(suggestion['suggestion']!), findsOneWidget);
      expect(find.text(suggestion['reason']!), findsOneWidget);
      expect(tester.takeException(), isNull);
      if (const bool.fromEnvironment('SPEAKING_CAPTURE')) {
        await tester.runAsync(() async {
          final boundary =
              _captureKey.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await boundary.toImage();
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          final file = File(
            'artifacts/ui-review/speaking-improvement-$scale.png',
          );
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('speakingImprovementSheet')), findsNothing);
    });
  }
}
