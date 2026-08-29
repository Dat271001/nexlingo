import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/system_ui/system_ui.dart';

final class AppIntroPage extends StatelessWidget {
  const AppIntroPage({required this.onCompleted, super.key});

  final VoidCallback onCompleted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return StatusBarRegion(
      backgroundColor: theme.colorScheme.surface,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const SizedBox(height: AppSpacing.space6),
                    const _IntroIcon(),
                    const SizedBox(height: AppSpacing.space4),
                    _IntroText(
                      title: l10n.onboardingPage1Title,
                      body: l10n.onboardingPage1Description,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    _IntroText(
                      title: l10n.onboardingPage2Title,
                      body: l10n.onboardingPage2Description,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    _IntroText(
                      title: l10n.onboardingPage3Title,
                      body: l10n.onboardingPage3Description,
                    ),
                    const SizedBox(height: AppSpacing.space6),
                    FilledButton(
                      key: const Key('appIntroGetStartedButton'),
                      onPressed: onCompleted,
                      child: Text(l10n.onboardingGetStarted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _IntroIcon extends StatelessWidget {
  const _IntroIcon();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.center,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Icon(
            Icons.school_rounded,
            color: colors.onPrimaryContainer,
            size: AppSpacing.space12,
          ),
        ),
      ),
    );
  }
}

final class _IntroText extends StatelessWidget {
  const _IntroText({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(title, style: textTheme.titleLarge),
        const SizedBox(height: AppSpacing.space2),
        Text(body, style: textTheme.bodyLarge),
      ],
    );
  }
}
