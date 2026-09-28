import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/authentication/presentation/show_logout_confirmation.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/features/profile/presentation/profile_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/shared/widgets/nexlingo_bottom_sheet.dart';
import 'package:nexlingo/shared/widgets/nexlingo_layered_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_notice.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class ProfilePage extends StatefulWidget {
  const ProfilePage({this.repository, super.key});
  final ProfileRepository? repository;
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

final class _ProfilePageState extends State<ProfilePage> {
  ProfileCubit? _cubit;
  StreamSubscription<ProfileState>? _subscription;
  @override
  void initState() {
    super.initState();
    final session = context.read<SessionBloc>();
    final state = session.state;
    final repository = widget.repository;
    if (repository != null && state is SessionAuthenticated) {
      _cubit = ProfileCubit(repository, state.user);
      _subscription = _cubit!.stream.listen((value) {
        if (mounted && !session.isClosed) {
          session.add(SessionUserUpdated(value.user));
        }
      });
      unawaited(_refresh());
    }
  }

  Future<void> _refresh({bool force = false}) async =>
      _cubit?.load(force: force);
  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    unawaited(_cubit?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => VocabularyRouteScope(
    onReturn: _refresh,
    onResume: _refresh,
    child: _cubit == null
        ? _content(context)
        : BlocBuilder<ProfileCubit, ProfileState>(
            bloc: _cubit,
            builder: (context, _) => _content(context),
          ),
  );

  Widget _content(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: context.appColors.primarySubtle,
        title: Text(context.l10n.profileTab),
      ),
      body: SafeArea(
        top: false,
        child: BlocBuilder<SessionBloc, SessionState>(
          builder: (context, state) {
            final user = state is SessionAuthenticated ? state.user : null;
            final l = context.l10n;
            final name = user?.fullName.trim() ?? '';
            final email = user?.email.trim() ?? '';
            return RefreshIndicator(
              onRefresh: () => _refresh(force: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: ContentConstraints.formMaxWidth,
                      ),
                      child: NexLingoLayeredContent(
                        header: _ProfileIdentity(
                          name: name,
                          email: email,
                          onDetails: _showPersonalInformation,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_cubit?.state.failure != null) ...[
                              NexLingoNotice(
                                message: l.vocabLoadError,
                                tone: NexLingoNoticeTone.error,
                                action: TextButton(
                                  onPressed: () => _refresh(force: true),
                                  child: Text(l.tryAgain),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.space4),
                            ],
                            _ProfileActions(
                              email: email,
                              onDetails: _showPersonalInformation,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showPersonalInformation() {
    final session = context.read<SessionBloc>();
    unawaited(
      showNexLingoBottomSheet<void>(
        context: context,
        builder: (_) => BlocProvider.value(
          value: session,
          child: const _PersonalInformationSheet(),
        ),
      ),
    );
  }
}

final class _ProfileIdentity extends StatelessWidget {
  const _ProfileIdentity({
    required this.name,
    required this.email,
    required this.onDetails,
  });

  final String name, email;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l = context.l10n;
    final avatar = ExcludeSemantics(
      child: Container(
        width: AppSpacing.space16,
        height: AppSpacing.space16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.surface,
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Icon(
          Icons.person_rounded,
          size: AppSpacing.space8,
          color: colors.primary,
        ),
      ),
    );
    final details = IconButton.filledTonal(
      key: const Key('profileIdentityDetails'),
      tooltip: l.profilePersonalInformation,
      style: IconButton.styleFrom(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurfaceVariant,
      ),
      onPressed: onDetails,
      icon: const Icon(Icons.badge_outlined),
    );
    final identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name.isNotEmpty ? name : (email.isNotEmpty ? email : l.profileTab),
          key: const Key('profileDisplayName'),
          style: theme.textTheme.titleLarge,
        ),
        if (name.isNotEmpty && email.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space1),
          Text(
            email,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
    return Container(
      key: const Key('profileIdentity'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Keep room for readable identity text beside both fixed-size icons.
          final stacked =
              constraints.maxWidth < 280 ||
              MediaQuery.textScalerOf(context).scale(16) > 20;
          if (stacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [avatar, const Spacer(), details]),
                const SizedBox(height: AppSpacing.space3),
                identity,
              ],
            );
          }
          return Row(
            children: [
              avatar,
              const SizedBox(width: AppSpacing.space4),
              Expanded(child: identity),
              const SizedBox(width: AppSpacing.space2),
              details,
            ],
          );
        },
      ),
    );
  }
}

final class _ProfileActions extends StatelessWidget {
  const _ProfileActions({required this.email, required this.onDetails});

  final String email;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const separator = Divider(
      height: AppSpacing.space4,
      indent: AppMetrics.touchTarget + AppSpacing.space4,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.profileTab,
          style: theme.textTheme.labelLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
        Material(
          color: colors.surface,
          child: Padding(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                NexLingoNavigationRow(
                  key: const Key('profilePersonalInformation'),
                  icon: Icons.person_outline_rounded,
                  title: l.profilePersonalInformation,
                  subtitle: email.isEmpty ? null : email,
                  onTap: onDetails,
                ),
                separator,
                NexLingoNavigationRow(
                  key: const Key('profileSettings'),
                  icon: Icons.settings_outlined,
                  title: l.settingsTitle,
                  subtitle: l.profileSettingsSummary,
                  onTap: () => context.push(AppRoutes.settings),
                ),
                separator,
                NexLingoNavigationRow(
                  key: const Key('profileChangePassword'),
                  icon: Icons.lock_outline_rounded,
                  title: l.changePasswordAction,
                  onTap: () => context.push(AppRoutes.changePassword),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space6),
        OutlinedButton.icon(
          key: const Key('profileLogout'),
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.error,
            side: BorderSide(color: colors.error.withValues(alpha: .5)),
            minimumSize: const Size(0, AppMetrics.buttonHeight),
          ),
          icon: const Icon(Icons.logout_rounded, size: AppMetrics.iconSmall),
          label: Text(l.logoutButton),
          onPressed: () => showLogoutConfirmation(context),
        ),
      ],
    );
  }
}

final class _PersonalInformationSheet extends StatelessWidget {
  const _PersonalInformationSheet();

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      key: const Key('profileInformationSheet'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space6,
        0,
        AppSpacing.space6,
        AppSpacing.space6,
      ),
      child: BlocBuilder<SessionBloc, SessionState>(
        builder: (context, state) {
          final user = state is SessionAuthenticated ? state.user : null;
          final l = context.l10n;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.profilePersonalInformation,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    key: const Key('profileInformationClose'),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space5),
              _InformationField(
                label: l.fullNameLabel,
                value: user?.fullName ?? '',
              ),
              const SizedBox(height: AppSpacing.space5),
              _InformationField(label: l.emailLabel, value: user?.email ?? ''),
            ],
          );
        },
      ),
    ),
  );
}

final class _InformationField extends StatelessWidget {
  const _InformationField({required this.label, required this.value});
  final String label, value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.space1),
        Text(
          value.trim().isEmpty ? context.l10n.profileNotProvided : value,
          style: theme.textTheme.bodyLarge,
        ),
      ],
    );
  }
}
