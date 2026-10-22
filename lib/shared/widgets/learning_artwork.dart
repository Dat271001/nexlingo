import 'package:flutter/material.dart';

enum LearningArtwork {
  streak('streak_flame', Icons.local_fire_department_outlined),
  studyTime('study_stopwatch', Icons.schedule_rounded),
  xp('vocabulary_xp', Icons.bolt_outlined),
  mastery('vocabulary_mastery', Icons.school_outlined),
  flashcards('vocabulary_flashcards', Icons.style_outlined),
  pronunciation('pronunciation_headphones', Icons.headphones_outlined),
  assignment('learning_assignment', Icons.assignment_outlined),
  conversation('learning_conversation', Icons.forum_outlined),
  vocabulary('learning_vocabulary', Icons.menu_book_outlined),
  roadmap('learning_roadmap', Icons.map_outlined);

  const LearningArtwork(this.assetName, this.fallback);
  final String assetName;
  final IconData fallback;
  String get assetPath => 'assets/images/$assetName.png';
}

/// Decorative artwork with a stable footprint and display-sized decoding.
class LearningArt extends StatelessWidget {
  const LearningArt(this.artwork, {this.size = 64, super.key});
  final LearningArtwork artwork;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(
      artwork.assetPath,
      width: size,
      height: size,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      fit: BoxFit.contain,
      errorBuilder: (_, error, stack) => SizedBox.square(
        dimension: size,
        child: Icon(
          artwork.fallback,
          color: Theme.of(context).colorScheme.primary,
          size: size * .6,
        ),
      ),
    ),
  );
}
