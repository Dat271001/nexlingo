import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/shared/widgets/app_avatar.dart';
import 'package:nexlingo/shared/widgets/app_network_image.dart';

import '../../app/router/navigation_capture.dart';
import '../../helpers/fakes/fake_network_image_cache.dart';

const _url = 'https://images.example.test/word.png?v=1&signature=a%2Bb';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'precache provider shares URL validation and preserves signed queries',
    () {
      for (final url in <String?>[
        null,
        '',
        'file:///avatar.png',
        'https://user:secret@host/avatar.png',
        'https://bad host/avatar.png',
      ]) {
        expect(AppNetworkImage.precacheProvider(url, cacheWidth: 224), isNull);
      }
      final provider =
          AppNetworkImage.precacheProvider('  $_url  ', cacheWidth: 224)!
              as ResizeImage;
      expect(provider.width, 224);
      expect((provider.imageProvider as CachedNetworkImageProvider).url, _url);
    },
  );
  late Uint8List bytes;
  setUpAll(() async {
    bytes = (await rootBundle.load(
      'assets/logo/generated/nexlingo_splash_logo.png',
    )).buffer.asUint8List();
    await loadNavigationCaptureFonts();
  });

  for (final url in <String?>[
    null,
    '',
    '   ',
    'not-a-url',
    'ftp://host/image.png',
    'https://',
    'https://bad host/image.png',
    'https://user:secret@host/image.png',
    'http://[broken',
  ]) {
    testWidgets('invalid URL uses a stable fallback without a request: $url', (
      tester,
    ) async {
      final cache = installNetworkImageCache();
      await tester.pumpWidget(
        _app(
          AppNetworkImage(
            url: url,
            width: 120,
            height: 80,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
      expect(find.byType(CachedNetworkImage), findsNothing);
      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
      expect(tester.getSize(find.byType(AppNetworkImage)), const Size(120, 80));
      expect(
        tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius,
        BorderRadius.circular(8),
      );
      expect(cache.requests, isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'valid URL preserves query, uses DPR and keeps failure in the same slot',
    (tester) async {
      final cache = installNetworkImageCache(pending: true);
      await tester.pumpWidget(
        _app(
          const AppNetworkImage(
            url: '  $_url  ',
            width: 80,
            height: 60,
            semanticLabel: 'Vocabulary picture',
          ),
          dpr: 3,
        ),
      );
      await tester.pump();
      final before = tester.getRect(find.byType(AppNetworkImage));
      final image = tester.widget<CachedNetworkImage>(
        find.byType(CachedNetworkImage),
      );
      expect(image.imageUrl, _url);
      expect(image.memCacheWidth, 240);
      expect(image.memCacheHeight, isNull);
      expect(image.maxWidthDiskCache, isNull);
      expect(image.cacheManager, isNull);
      expect(image.fadeInDuration, AppMetrics.stateChange);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byIcon(Icons.image_outlined), findsNothing);
      cache.fail(_url);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.image_outlined), findsOneWidget);
      expect(tester.getRect(find.byType(AppNetworkImage)), before);
      await tester.pumpWidget(
        _app(
          const AppNetworkImage(
            url: _url,
            width: 80,
            height: 60,
            semanticLabel: 'Vocabulary picture',
          ),
          dpr: 3,
        ),
      );
      await tester.pump();
      expect(cache.requests, [_url]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'successful image decodes at target size and reuses memory on return',
    (tester) async {
      final cache = installNetworkImageCache(bytes: bytes);
      const widget = AppNetworkImage(url: _url, width: 72, height: 72);
      await tester.pumpWidget(_app(widget, dpr: 2));
      await _waitForDecodedImage(tester);
      final image = tester.widget<RawImage>(find.byType(RawImage)).image!;
      expect(image.width, lessThanOrEqualTo(144));
      expect(tester.getSize(find.byType(AppNetworkImage)), const Size(72, 72));
      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pumpWidget(_app(widget, dpr: 2));
      await _waitForDecodedImage(tester);
      expect(cache.requests, [_url]);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('new URL clears previous avatar; malformed bytes use fallback', (
    tester,
  ) async {
    final cache = installNetworkImageCache(pending: true);
    await tester.pumpWidget(
      _app(const AppAvatar(url: _url, size: 48, initials: 'NL')),
    );
    await tester.pump();
    cache.succeed(_url, bytes);
    await _waitForDecodedImage(tester);
    const next = 'https://images.example.test/avatar-v2.png';
    await tester.pumpWidget(
      _app(const AppAvatar(url: next, size: 48, initials: 'AB')),
    );
    await tester.pump();
    expect(find.text('AB'), findsOneWidget);
    expect(_decoded(tester), isFalse);
    cache.succeed(next, Uint8List.fromList([1, 2, 3]));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('AB'), findsOneWidget);
    expect(find.byType(ClipOval), findsOneWidget);
    expect(tester.getSize(find.byType(AppAvatar)), const Size(48, 48));
    expect(cache.requests, [_url, next]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'avatar supports initials, person and an existing custom asset fallback',
    (tester) async {
      final cache = installNetworkImageCache();
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppAvatar(initials: 'NL'),
              const AppAvatar(),
              AppAvatar(
                fallback: Image.asset(
                  'assets/logo/generated/nexlingo_splash_logo.png',
                  width: 24,
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('NL'), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
      expect(find.byType(ClipOval), findsNWidgets(3));
      expect(tester.widget<Image>(find.byType(Image)).image, isA<AssetImage>());
      expect(cache.requests, isEmpty);
    },
  );

  testWidgets('explicit decode dimensions and reduced motion are honored', (
    tester,
  ) async {
    installNetworkImageCache();
    await tester.pumpWidget(
      _app(
        const AppNetworkImage(
          url: _url,
          width: 100,
          height: 60,
          cacheWidth: 320,
          cacheHeight: 192,
        ),
        reduceMotion: true,
      ),
    );
    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.memCacheWidth, 320);
    expect(image.memCacheHeight, 192);
    expect(image.fadeInDuration, Duration.zero);
    await tester.pumpAndSettle();
  });

  testWidgets(
    'constraint sizing keeps detail resolution and zero-size slots do not fetch',
    (tester) async {
      final cache = installNetworkImageCache(pending: true);
      await tester.pumpWidget(
        _app(
          const SizedBox(width: 600, child: AppNetworkImage(url: _url)),
          dpr: 3,
        ),
      );
      await tester.pump();
      expect(
        tester.getSize(find.byType(AppNetworkImage)),
        const Size(600, 337.5),
      );
      expect(
        tester
            .widget<CachedNetworkImage>(find.byType(CachedNetworkImage))
            .memCacheWidth,
        1800,
      );
      await tester.pumpWidget(
        _app(
          const AppNetworkImage(
            url: 'https://images.example.test/hidden',
            width: 0,
            height: 0,
          ),
        ),
      );
      await tester.pump();
      expect(cache.requests, [_url]);
    },
  );

  for (final dark in [false, true]) {
    testWidgets('render image and avatar states dark=$dark', (tester) async {
      tester.view.physicalSize = const Size(390, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final cache = installNetworkImageCache(pending: true);
      final boundary = GlobalKey();
      await tester.pumpWidget(
        _app(
          RepaintBoundary(
            key: boundary,
            child: ColoredBox(
              color: dark
                  ? AppTheme.dark().colorScheme.surface
                  : AppTheme.light().colorScheme.surface,
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Network images'),
                    SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        AppAvatar(initials: 'NL'),
                        AppAvatar(),
                        AppAvatar(url: _url),
                      ],
                    ),
                    SizedBox(height: 16),
                    AppNetworkImage(url: null, width: 280, height: 120),
                    SizedBox(height: 16),
                    AppNetworkImage(
                      url: 'https://images.example.test/loading.png',
                      width: 280,
                      height: 120,
                    ),
                  ],
                ),
              ),
            ),
          ),
          dark: dark,
        ),
      );
      await tester.pump();
      cache.succeed(_url, bytes);
      await _waitForDecodedImage(tester);
      await tester.pump(const Duration(milliseconds: 200));
      if (const bool.fromEnvironment('NAVIGATION_CAPTURE')) {
        await tester.runAsync(() async {
          final image =
              await (boundary.currentContext!.findRenderObject()!
                      as RenderRepaintBoundary)
                  .toImage();
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          final directory = Directory('.dart_tool/network-image-ui')
            ..createSync(recursive: true);
          File(
            '${directory.path}/states-$dark.png',
          ).writeAsBytesSync(png!.buffer.asUint8List());
          image.dispose();
        });
      }
      expect(tester.takeException(), isNull);
    });
  }
}

bool _decoded(WidgetTester tester) => tester
    .widgetList<RawImage>(find.byType(RawImage))
    .any((image) => image.image != null);

Future<void> _waitForDecodedImage(WidgetTester tester) async {
  for (var i = 0; i < 60 && !_decoded(tester); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  expect(_decoded(tester), isTrue);
  await tester.pump(const Duration(milliseconds: 200));
}

Widget _app(
  Widget child, {
  double dpr = 1,
  bool reduceMotion = false,
  bool dark = false,
}) => MaterialApp(
  theme: navigationCaptureTheme(dark ? AppTheme.dark() : AppTheme.light()),
  home: MediaQuery(
    data: MediaQueryData(
      devicePixelRatio: dpr,
      disableAnimations: reduceMotion,
    ),
    child: Scaffold(body: Center(child: child)),
  ),
);
