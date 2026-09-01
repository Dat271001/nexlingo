import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';

final class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    const bottomNavigationClearance = 104.0;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final colors = _appColors(Theme.of(context));

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        bottom: false,
        child: ResponsiveBuilder(
          builder: (context, info) => ListView(
            padding: ContentConstraints.pagePadding(
              info.width,
            ).copyWith(bottom: bottom + bottomNavigationClearance),
            children: <Widget>[
              Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  key: const Key('homeContentContainer'),
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const _HomeHeader(),
                      const SizedBox(height: AppSpacing.space6),
                      _PronunciationHero(
                        onStart: () => context.go(AppRoutes.pronunciationList),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _homeGreeting(AppLocalizations l10n, SessionState state) {
  if (state is! SessionAuthenticated) return l10n.homeGenericGreeting;
  final fullName = state.user.fullName.trim();
  if (fullName.isNotEmpty) return l10n.homeGreetingWithName(fullName);
  final email = state.user.email.trim();
  if (email.isNotEmpty) return l10n.homeGreetingWithName(email);
  return l10n.homeGenericGreeting;
}

AppColorScheme _appColors(ThemeData theme) =>
    theme.extension<AppColorScheme>() ?? AppColorScheme.light();

final class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _appColors(theme);
    final l10n = context.l10n;
    return BlocBuilder<SessionBloc, SessionState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _homeGreeting(l10n, state),
            key: const Key('homeGreetingText'),
            style: theme.textTheme.headlineSmall?.copyWith(
              color: colors.title,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.space1),
          Text(
            l10n.homePracticePrompt,
            style: theme.textTheme.bodyLarge?.copyWith(color: colors.muted),
          ),
        ],
      ),
    );
  }
}

final class _PronunciationHero extends StatelessWidget {
  const _PronunciationHero({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Container(
      key: const Key('homePronunciationHero'),
      padding: const EdgeInsets.all(AppSpacing.space5),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              const Icon(Icons.mic_rounded, color: AppColors.white),
              Text(
                l10n.homeHeroEyebrow,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space4),
          Text(
            l10n.pronunciationHomeTitle,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(
            l10n.pronunciationHomeSubtitle,
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(
            l10n.practicePronunciationLearningDescription,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.white.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: AppSpacing.space5),
          Semantics(
            button: true,
            label: l10n.homeSentencePronunciationSemantics,
            child: FilledButton.icon(
              key: const Key('homeSentencePronunciationCta'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.primary,
              ),
              onPressed: onStart,
              icon: const Icon(Icons.mic_rounded),
              label: Text(l10n.practicePronunciationLearningAction),
            ),
          ),
        ],
      ),
    );
  }
}
