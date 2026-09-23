import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class PracticePage extends StatelessWidget {
  const PracticePage({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.practiceTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const PageStorageKey('practiceOverview'),
          padding: ContentConstraints.pagePadding(
            MediaQuery.sizeOf(context).width,
          ),
          children: [
            NexLingoFeatureCard(
              key: const Key('practicePronunciation'),
              icon: Icons.mic_rounded,
              title: l.practicePronunciationLearningTitle,
              subtitle: l.practicePronunciationLearningDescription,
              onTap: () => context.push(AppRoutes.pronunciationList),
            ),
            const SizedBox(height: AppSpacing.lg),
            NexLingoFeatureCard(
              key: const Key('practiceSpeaking'),
              icon: Icons.record_voice_over_rounded,
              title: l.speakingTitle,
              subtitle: l.practiceSpeakingDescription,
              onTap: () => context.push(AppRoutes.speaking),
            ),
          ],
        ),
      ),
    );
  }
}
