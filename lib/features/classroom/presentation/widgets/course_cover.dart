import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';

import '../../domain/entities/classroom.dart';
import '../course_cover_resolver.dart';

final class CourseCover extends StatelessWidget {
  const CourseCover({required this.course, required this.width, super.key});
  final StudentCourse course;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final asset = CourseCoverResolver.resolve(course);
    // Square crop of a 4:3 source needs enough decoded pixels for its height.
    final cacheWidth = (width * 4 / 3 * MediaQuery.devicePixelRatioOf(context))
        .ceil()
        .clamp(1, 800);
    Widget image(String path, {required bool isFallback}) => Image.asset(
      path,
      key: ValueKey(path),
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => isFallback
          ? ColoredBox(
              color: theme.colorScheme.surfaceContainerHighest,
              child: Icon(
                Icons.menu_book_outlined,
                color: theme.colorScheme.primary,
              ),
            )
          : image(CourseCoverResolver.fallback, isFallback: true),
    );
    return SizedBox.square(
      dimension: width,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        child: Stack(
          fit: StackFit.expand,
          children: [
            image(asset, isFallback: asset == CourseCoverResolver.fallback),
            if (course.cefr?.trim().isNotEmpty == true)
              PositionedDirectional(
                start: 6,
                bottom: 6,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: width - 12),
                  child: DecoratedBox(
                    key: const ValueKey('courseCoverLevel'),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          course.cefr!.trim(),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
