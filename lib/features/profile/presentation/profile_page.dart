import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/navigation/app_external_links.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_colors.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/authentication/presentation/show_delete_account_confirmation.dart';
import 'package:nexlingo/features/authentication/presentation/show_logout_confirmation.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/features/profile/presentation/profile_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_bottom_sheet.dart';
import 'package:nexlingo/shared/widgets/nexlingo_layered_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class ProfilePage extends StatefulWidget {
  const ProfilePage({
    this.repository,
    this.openExternalLink = openAppExternalLink,
    super.key,
  });
  final ProfileRepository? repository;
  final Future<bool> Function(Uri) openExternalLink;
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

final class _ProfilePageState extends State<ProfilePage> {
  ProfileCubit? _cubit;
  StreamSubscription<ProfileState>? _subscription;
  bool _openingLink = false;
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
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
    ),
    child: Builder(builder: _buildContent),
  );

  Widget _buildContent(BuildContext context) => VocabularyRouteScope(
    onReturn: _refresh,
    onResume: _refresh,
    child: _cubit == null
        ? _content(context)
        : BlocBuilder<ProfileCubit, ProfileState>(
            bloc: _cubit,
            builder: (context, state) => AppErrorFeedback(
              message: state.failure == null
                  ? null
                  : context.l10n.vocabLoadError,
              errorIdentity: state.failure,
              retryLabel: context.l10n.tryAgain,
              onRetry: () => _refresh(force: true),
              child: _content(context),
            ),
          ),
  );

  Widget _content(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: nexLingoTabAppBar(
        context,
        title: Text(context.l10n.profileNavigationTab),
      ),
      body: SafeArea(
        top: false,
        child: BlocConsumer<SessionBloc, SessionState>(
          listenWhen: (previous, current) =>
              previous is SessionAuthenticated &&
              previous.isDeletingAccount &&
              current is SessionAuthenticated &&
              current.accountDeletionFailure != null,
          listener: (context, _) => AppNotification.showError(
            message: context.l10n.deleteAccountFailed,
          ),
          builder: (context, state) {
            final user = state is SessionAuthenticated ? state.user : null;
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
                        headerPadding: const EdgeInsets.fromLTRB(
                          AppSpacing.space4,
                          AppSpacing.space2,
                          AppSpacing.space4,
                          0,
                        ),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.space4,
                          AppSpacing.space4,
                          AppSpacing.space4,
                          AppSpacing.space4,
                        ),
                        header: _ProfileIdentity(
                          name: name,
                          email: email,
                          onDetails: _showPersonalInformation,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _ProfileActions(
                              email: email,
                              onDetails: _showPersonalInformation,
                              onOpenLink: _openingLink ? null : _openLink,
                              deleting:
                                  state is SessionAuthenticated &&
                                  state.isDeletingAccount,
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

  Future<void> _openLink(Uri uri) async {
    if (_openingLink) return;
    setState(() => _openingLink = true);
    var opened = false;
    try {
      opened = await widget.openExternalLink(uri);
    } catch (_) {
      // Platform launch failures use the same recoverable notification.
    } finally {
      if (mounted) {
        setState(() => _openingLink = false);
        if (!opened) {
          AppNotification.showError(
            message: context.l10n.profileOpenLinkFailed,
          );
        }
      }
    }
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
    final l = context.l10n;
    final avatar = ExcludeSemantics(
      child: Container(
        width: AppSpacing.space12,
        height: AppSpacing.space12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.onPrimary.withValues(alpha: .16),
          border: Border.all(color: AppColors.onPrimary.withValues(alpha: .3)),
        ),
        child: const Icon(
          Icons.person_rounded,
          size: AppMetrics.icon,
          color: AppColors.onPrimary,
        ),
      ),
    );
    final details = IconButton.filledTonal(
      key: const Key('profileIdentityDetails'),
      tooltip: l.profilePersonalInformation,
      style:
          IconButton.styleFrom(
            iconSize: AppMetrics.iconSmall,
            minimumSize: const Size.square(AppMetrics.touchTarget),
            backgroundColor: AppColors.onPrimary.withValues(alpha: .14),
            foregroundColor: AppColors.onPrimary,
            shape: const CircleBorder(),
          ).copyWith(
            overlayColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.pressed)
                  ? Colors.transparent
                  : null,
            ),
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
          style: theme.textTheme.titleSmall?.copyWith(
            color: AppColors.onPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (name.isNotEmpty && email.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space1),
          Text(
            email,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.onPrimary,
            ),
          ),
        ],
      ],
    );
    return Container(
      key: const Key('profileIdentity'),
      padding: const EdgeInsets.all(AppSpacing.space4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xLarge),
        gradient: const LinearGradient(
          colors: [AppColors.blue90, AppColors.primary],
        ),
      ),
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
              const SizedBox(width: AppSpacing.space3),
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
  const _ProfileActions({
    required this.email,
    required this.onDetails,
    required this.deleting,
    required this.onOpenLink,
  });

  final String email;
  final VoidCallback onDetails;
  final bool deleting;
  final ValueChanged<Uri>? onOpenLink;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const separator = Divider(
      height: AppSpacing.space2,
      indent: AppSpacing.space10 + AppSpacing.space3,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.profileTab,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
        NexLingoCard(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space2),
            child: Column(
              children: [
                NexLingoNavigationRow(
                  key: const Key('profilePersonalInformation'),
                  compact: true,
                  tonalIcon: true,
                  icon: Icons.person_outline_rounded,
                  title: l.profilePersonalInformation,
                  subtitle: email.isEmpty ? null : email,
                  onTap: onDetails,
                ),
                separator,
                NexLingoNavigationRow(
                  key: const Key('profileSettings'),
                  compact: true,
                  tonalIcon: true,
                  icon: Icons.settings_outlined,
                  title: l.settingsTitle,
                  subtitle: l.profileSettingsSummary,
                  onTap: () => context.push(AppRoutes.settings),
                ),
                separator,
                NexLingoNavigationRow(
                  key: const Key('profileChangePassword'),
                  compact: true,
                  tonalIcon: true,
                  icon: Icons.lock_outline_rounded,
                  title: l.changePasswordAction,
                  onTap: () => context.push(AppRoutes.changePassword),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        Text(
          l.profileOtherSection,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
        NexLingoCard(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space2),
            child: Column(
              children: [
                NexLingoNavigationRow(
                  key: const Key('profileTerms'),
                  compact: true,
                  tonalIcon: true,
                  icon: Icons.description_outlined,
                  title: l.profileTermsOfService,
                  onTap: onOpenLink == null
                      ? null
                      : () => onOpenLink!(AppExternalLinks.terms),
                ),
                separator,
                NexLingoNavigationRow(
                  key: const Key('profilePrivacy'),
                  compact: true,
                  tonalIcon: true,
                  icon: Icons.privacy_tip_outlined,
                  title: l.profilePrivacyPolicy,
                  onTap: onOpenLink == null
                      ? null
                      : () => onOpenLink!(AppExternalLinks.privacy),
                ),
                separator,
                NexLingoNavigationRow(
                  key: const Key('profileSupport'),
                  compact: true,
                  tonalIcon: true,
                  icon: Icons.support_agent_rounded,
                  title: l.profileCustomerSupport,
                  onTap: onOpenLink == null
                      ? null
                      : () => onOpenLink!(AppExternalLinks.support),
                ),
                separator,
                NexLingoNavigationRow(
                  key: const Key('profileLogout'),
                  compact: true,
                  tonalIcon: true,
                  icon: Icons.logout_rounded,
                  title: l.logoutButton,
                  onTap: deleting
                      ? null
                      : () => showLogoutConfirmation(context),
                ),
                separator,
                NexLingoNavigationRow(
                  key: const Key('profileDeleteAccount'),
                  compact: true,
                  tonalIcon: true,
                  icon: Icons.person_remove_outlined,
                  title: l.deleteAccountButton,
                  onTap: deleting
                      ? null
                      : () => showDeleteAccountConfirmation(context),
                  trailing: deleting
                      ? SizedBox.square(
                          dimension: AppMetrics.iconSmall,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            semanticsLabel: l.loadingLabel,
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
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
