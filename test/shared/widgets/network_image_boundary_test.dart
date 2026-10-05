import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('remote rendering stays in the shared image component', () {
    final direct = RegExp(
      r'\b(Image\.network|NetworkImage|FadeInImage\.assetNetwork|SvgPicture\.network)\s*\(',
    );
    final cached = RegExp(
      r'\b(CachedNetworkImage|CachedNetworkImageProvider)\s*\(',
    );
    final offenders = <String>[];
    for (final file in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      if (direct.hasMatch(source) ||
          (cached.hasMatch(source) &&
              !file.path.endsWith('app_network_image.dart'))) {
        offenders.add(file.path);
      }
    }
    expect(
      offenders,
      isEmpty,
      reason: 'Use AppNetworkImage/AppAvatar; assets and audio are unchanged.',
    );
  });
}
