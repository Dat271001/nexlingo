import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/features/classroom/presentation/course_cover_resolver.dart';
import 'package:nexlingo/features/home/domain/home_season.dart';
import 'package:nexlingo/features/home/presentation/seasonal/home_season_presentation.dart';
import 'package:nexlingo/shared/widgets/learning_artwork.dart';

// Retained in the repository for design history and native branding generation.
// Any change to this list needs a runtime-reference audit, not just a size check.
const _sourceOnly = {
  'assets/images/home_banner_games.png',
  'assets/images/practice_pronunciation.png',
  'assets/images/practice_vocabulary.png',
  'assets/images/seasons/README.md',
  'assets/logo/README.md',
  'assets/logo/logo_app_source.png',
  'assets/logo/generated/nexlingo_app_icon.png',
  'assets/logo/generated/nexlingo_adaptive_foreground.png',
  'assets/logo/generated/nexlingo_monochrome.png',
  'assets/logo/generated/nexlingo_splash_android12.png',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'bundle contains every reviewed runtime asset and no source-only files',
    () async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final bundled = manifest.listAssets().toSet();
      final files = Directory('assets')
          .listSync(recursive: true)
          .whereType<File>()
          .map((file) => file.path.replaceAll('\\', '/'))
          .toSet();

      expect(files, containsAll(_sourceOnly));
      expect(
        bundled.where((path) => path.startsWith('assets/')),
        unorderedEquals(files.difference(_sourceOnly)),
        reason:
            'New assets must be explicitly bundled or reviewed as source-only.',
      );
      expect(
        bundled,
        isNot(
          contains('android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png'),
        ),
        reason:
            'The native launcher resource must not be duplicated in Flutter.',
      );
      for (final path in files.difference(_sourceOnly)) {
        expect(
          (await rootBundle.load(path)).lengthInBytes,
          greaterThan(0),
          reason: path,
        );
      }
    },
  );

  test('dynamic artwork families and mascot fallback stay bundled', () async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    expect(
      manifest.listAssets(),
      containsAll([
        ...LearningArtwork.values.map((art) => art.assetPath),
        ...HomeSeason.values.map((season) => season.artwork),
        ...CourseCoverResolver.assets,
        'assets/rive/nexlingo_mascot.riv',
        'assets/rive/image.png',
        'assets/logo/generated/nexlingo_splash_logo.png',
        'assets/audio/game_correct.wav',
        'assets/audio/game_incorrect.wav',
      ]),
    );
  });
}
