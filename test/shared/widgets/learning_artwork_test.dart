import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nexlingo/shared/widgets/learning_artwork.dart';

void main() {
  for (final artwork in LearningArtwork.values) {
    testWidgets('${artwork.name} reserves size and decodes bundled artwork', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: LearningArt(artwork, size: 48))),
        ),
      );
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<ResizeImage>());
      final provider = image.image as ResizeImage;
      expect(
        (provider.imageProvider as AssetImage).assetName,
        artwork.assetPath,
      );
      final errors = <Object>[];
      await tester.runAsync(() async {
        await precacheImage(
          image.image,
          tester.element(find.byType(LearningArt)),
          onError: (error, stack) => errors.add(error),
        );
      });
      await tester.pump();
      expect(errors, isEmpty);
      expect(tester.getSize(find.byType(LearningArt)), const Size(48, 48));
      expect(find.byType(Icon), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
