import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';
import 'package:nexlingo/features/speaking/presentation/widgets/speaking_chat_primitives.dart';
import 'package:nexlingo/shared/widgets/app_avatar.dart';

import '../../../helpers/fakes/fake_network_image_cache.dart';

void main() {
  testWidgets(
    'scenario and chat avatars retain initials/logo through remote failure',
    (tester) async {
      final cache = installNetworkImageCache();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: Row(
              children: [
                SpeakingAvatar(
                  name: 'Minh Anh',
                  url: 'https://images.example.test/student.png',
                ),
                SpeakingAvatar(
                  ai: true,
                  url: 'https://images.example.test/ai.png',
                ),
                SpeakingAvatar(),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppAvatar), findsNWidgets(3));
      expect(find.text('MA'), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
      expect(
        tester
            .widgetList<Image>(find.byType(Image))
            .where((image) => image.image is AssetImage)
            .map((image) => (image.image as AssetImage).assetName),
        ['assets/logo/generated/nexlingo_splash_logo.png'],
      );
      expect(cache.requests, [
        'https://images.example.test/student.png',
        'https://images.example.test/ai.png',
      ]);
      for (final element in find.byType(SpeakingAvatar).evaluate()) {
        expect(
          tester.getSize(find.byWidget(element.widget)),
          const Size.square(AppMetrics.speakingAvatar),
        );
      }
      expect(tester.takeException(), isNull);
    },
  );
}
