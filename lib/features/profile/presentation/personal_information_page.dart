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
            padding: const EdgeInsets.all(AppSpacing.space5),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: ContentConstraints.formMaxWidth,
                ),
                child: BlocBuilder<SessionBloc, SessionState>(
                  builder: (context, state) {
                    final user = state is SessionAuthenticated
                        ? state.user
                        : null;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _InformationField(
                          label: context.l10n.fullNameLabel,
                          value: user?.fullName ?? '',
                          icon: Icons.person_outline,
                        ),
                        const Divider(height: AppSpacing.space8),
                        _InformationField(
                          label: context.l10n.emailLabel,
                          value: user?.email ?? '',
                          icon: Icons.mail_outline,
                        ),
                      ],
                    );
                  },
                ),
              ),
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: AppSpacing.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.space2),
              Text(
                value.trim().isEmpty ? context.l10n.profileNotProvided : value,
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
