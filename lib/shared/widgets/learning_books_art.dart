import 'package:flutter/material.dart';

class LearningBooksArt extends StatelessWidget {
  const LearningBooksArt({this.size = 72, super.key});
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(
      'assets/images/learning_books.png',
      width: size,
      height: size,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      fit: BoxFit.contain,
      errorBuilder: (_, error, stack) => SizedBox.square(
        dimension: size,
        child: Icon(
          Icons.auto_stories_rounded,
          color: Theme.of(context).colorScheme.primary,
          size: size * .6,
        ),
      ),
    ),
  );
}
