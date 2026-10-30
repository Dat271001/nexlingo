import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _enabled = bool.fromEnvironment('NAVIGATION_CAPTURE');

Future<void> loadNavigationCaptureFonts({bool force = false}) async {
  if (!_enabled && !force) return;
  final config =
      jsonDecode(File('.dart_tool/package_config.json').readAsStringSync())
          as Map<String, dynamic>;
  final packages = config['packages'] as List<dynamic>;
  final root = Uri.file(File('.dart_tool/package_config.json').absolute.path)
      .resolve(
        (packages.cast<Map<String, dynamic>>().firstWhere(
              (p) => p['name'] == 'flutter',
            ))['rootUri']
            as String,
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
      Future.value(
        ByteData.sublistView(
          File.fromUri(fonts.resolve(name)).readAsBytesSync(),
        ),
      ),
    );
  }
  await roboto.load();
  await (FontLoader('packages/cupertino_icons/CupertinoIcons')..addFont(
        rootBundle.load('packages/cupertino_icons/assets/CupertinoIcons.ttf'),
      ))
      .load();
  await (FontLoader('MaterialIcons')..addFont(
        Future.value(
          ByteData.sublistView(
            File.fromUri(
              fonts.resolve('MaterialIcons-Regular.otf'),
            ).readAsBytesSync(),
          ),
        ),
      ))
      .load();
}

ThemeData navigationCaptureTheme(ThemeData theme, {bool force = false}) {
  if (!_enabled && !force) return theme;
  final text = theme.textTheme.apply(fontFamily: 'Roboto');
  return theme.copyWith(
    textTheme: text,
    primaryTextTheme: text,
    chipTheme: theme.chipTheme.copyWith(
      labelStyle: theme.chipTheme.labelStyle?.copyWith(fontFamily: 'Roboto'),
      secondaryLabelStyle: theme.chipTheme.secondaryLabelStyle?.copyWith(
        fontFamily: 'Roboto',
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: theme.segmentedButtonTheme.style?.copyWith(
        textStyle: WidgetStatePropertyAll(text.labelLarge),
      ),
    ),
    listTileTheme: theme.listTileTheme.copyWith(
      titleTextStyle: theme.listTileTheme.titleTextStyle?.copyWith(
        fontFamily: 'Roboto',
      ),
      subtitleTextStyle: theme.listTileTheme.subtitleTextStyle?.copyWith(
        fontFamily: 'Roboto',
      ),
    ),
    appBarTheme: theme.appBarTheme.copyWith(
      titleTextStyle: theme.appBarTheme.titleTextStyle?.copyWith(
        fontFamily: 'Roboto',
      ),
      toolbarTextStyle: theme.appBarTheme.toolbarTextStyle?.copyWith(
        fontFamily: 'Roboto',
      ),
    ),
    navigationRailTheme: theme.navigationRailTheme.copyWith(
      selectedLabelTextStyle: theme.navigationRailTheme.selectedLabelTextStyle
          ?.copyWith(fontFamily: 'Roboto'),
      unselectedLabelTextStyle: theme
          .navigationRailTheme
          .unselectedLabelTextStyle
          ?.copyWith(fontFamily: 'Roboto'),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: theme.filledButtonTheme.style?.copyWith(
        textStyle: WidgetStatePropertyAll(text.labelLarge),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: theme.outlinedButtonTheme.style?.copyWith(
        textStyle: WidgetStatePropertyAll(text.labelLarge),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: theme.textButtonTheme.style?.copyWith(
        textStyle: WidgetStatePropertyAll(text.labelLarge),
      ),
    ),
  );
}

Future<void> captureNavigation(
  WidgetTester tester,
  GlobalKey key,
  String name,
) async {
  if (!_enabled) return;
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pump();
  await tester.runAsync(() async {
    final image =
        await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
            .toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final directory = Directory(
      const String.fromEnvironment(
        'NAVIGATION_CAPTURE_DIR',
        defaultValue:
            'artifacts/ui-review/bottom-navigation-2026-09-19/rendered',
      ),
    )..createSync(recursive: true);
    File(
      '${directory.path}/$name.png',
    ).writeAsBytesSync(data!.buffer.asUint8List());
    image.dispose();
  });
}
