import 'package:flutter_test/flutter_test.dart';

import 'flutter_sdk_fonts.dart';

void main() {
  for (final trailingSlash in ['', '/']) {
    test(
      'Linux absolute SDK root resolves fonts with suffix "$trailingSlash"',
      () {
        final fonts = flutterMaterialFontsUri(
          Uri.parse('file:///home/runner/app/.dart_tool/package_config.json'),
          'file:///opt/flutter/packages/flutter$trailingSlash',
        );
        expect(
          fonts,
          Uri.parse('file:///opt/flutter/bin/cache/artifacts/material_fonts/'),
        );
      },
    );

    test(
      'relative SDK root resolves against package config with suffix "$trailingSlash"',
      () {
        final fonts = flutterMaterialFontsUri(
          Uri.parse('file:///workspace/app/.dart_tool/package_config.json'),
          '../../flutter/packages/flutter$trailingSlash',
        );
        expect(
          fonts,
          Uri.parse(
            'file:///workspace/flutter/bin/cache/artifacts/material_fonts/',
          ),
        );
      },
    );

    test(
      'Windows SDK on another drive resolves fonts with suffix "$trailingSlash"',
      () {
        final fonts = flutterMaterialFontsUri(
          Uri.parse('file:///D:/app/.dart_tool/package_config.json'),
          'file:///C:/flutter/packages/flutter$trailingSlash',
        );
        expect(
          fonts,
          Uri.parse('file:///C:/flutter/bin/cache/artifacts/material_fonts/'),
        );
      },
    );
  }
}
