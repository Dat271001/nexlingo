import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/foundations/app_typography.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/shared/widgets/app_avatar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';

final class PersonalInformationPage extends StatelessWidget {
  const PersonalInformationPage({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final theme = Theme.of(context);
      final title = context.l10n.profilePersonalInformation;
      final titleStyle =
          theme.appBarTheme.titleTextStyle ??
          AppTypography.appBarTitle(theme.colorScheme.onPrimary);
      final painter =
          TextPainter(
            text: TextSpan(text: title, style: titleStyle),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(
            maxWidth:
                (constraints.maxWidth -
                        AppMetrics.appBarHeight -
                        AppSpacing.space4 * 2)
                    .clamp(1, double.infinity),
          );
      final titleLines = painter.computeLineMetrics().length;
      final toolbarHeight = (painter.height + AppSpacing.space4).clamp(
        AppMetrics.appBarHeight,
        double.infinity,
      );
      painter.dispose();
      return Scaffold(
        key: const Key('profileInformationPage'),
        backgroundColor: theme.colorScheme.surface,
        appBar: nexLingoAppBar(
          context,
          title: Text(title, style: titleStyle, maxLines: titleLines),
          centerTitle: false,
          actions: const [],
          leadingWidth: AppMetrics.appBarHeight,
          titleSpacing: AppSpacing.space4,
          toolbarHeight: toolbarHeight,
          leading: BackButton(
            key: const Key('profileInformationBack'),
            onPressed: () => context.canPop()
                ? context.pop()
                : context.go(AppRoutes.profile),
          ),
        ),
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: BlocBuilder<SessionBloc, SessionState>(
              builder: (context, state) {
                final user = state is SessionAuthenticated ? state.user : null;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ColoredBox(
                      color: Color.alphaBlend(
                        theme.colorScheme.primary.withValues(alpha: .06),
                        theme.colorScheme.surface,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: ContentConstraints.formMaxWidth,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.space5,
                              vertical: AppSpacing.space8,
                            ),
                            child: Column(
                              children: [
                                ExcludeSemantics(
                                  child: AppAvatar(
                                    key: const Key('profileInformationAvatar'),
                                    url: user?.avatarUrl,
                                    size: AppSpacing.space20,
                                    backgroundColor: theme.colorScheme.surface,
                                    fallback: Icon(
                                      Icons.person_rounded,
                                      size: AppSpacing.space10,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space4),
                                Text(
                                  user?.fullName.trim().isNotEmpty == true
                                      ? user!.fullName.trim()
                                      : context.l10n.profileTab,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: ContentConstraints.formMaxWidth,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.space5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                context.l10n.profileAccountSection,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.space2),
                              _InformationField(
                                label: context.l10n.fullNameLabel,
                                value: user?.fullName ?? '',
                                icon: Icons.badge_outlined,
                              ),
                              const Divider(height: 1),
                              _InformationField(
                                label: context.l10n.emailLabel,
                                value: user?.email ?? '',
                                icon: Icons.alternate_email_rounded,
                              ),
                              const Divider(height: 1),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
    },
  );
}

final class _InformationField extends StatelessWidget {
  const _InformationField({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label, value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.space2),
                SelectableText(
                  value.trim().isEmpty
                      ? context.l10n.profileNotProvided
                      : value,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space4),
          ExcludeSemantics(
            child: Icon(
              icon,
              size: AppMetrics.icon,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}
