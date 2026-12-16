import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/navigation/app_external_links.dart';
import 'package:nexlingo/core/preferences/ai_sharing_consent.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/authentication/presentation/show_delete_account_confirmation.dart';
import 'package:nexlingo/features/authentication/presentation/show_logout_confirmation.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/ai_sharing_dialog.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

import 'settings_section.dart';

final class SettingsAccountContent extends StatefulWidget {
  const SettingsAccountContent({
    required this.preferences,
    this.onChangePasswordPressed,
    this.openExternalLink = openAppExternalLink,
    super.key,
  });

  final Widget preferences;
  final Future<bool?> Function()? onChangePasswordPressed;
  final Future<bool> Function(Uri) openExternalLink;

  @override
  State<SettingsAccountContent> createState() => _SettingsAccountContentState();
}

final class _SettingsAccountContentState extends State<SettingsAccountContent> {
  bool _openingLink = false;

  @override
  Widget build(BuildContext context) => BlocConsumer<SessionBloc, SessionState>(
    listenWhen: (previous, current) =>
        previous is SessionAuthenticated &&
        previous.isDeletingAccount &&
        current is SessionAuthenticated &&
        current.accountDeletionFailure != null,
    listener: (context, _) =>
        AppNotification.showError(message: context.l10n.deleteAccountFailed),
    builder: (context, state) => _AccountActions(
      onDetails: () => context.push(AppRoutes.profileInformation),
      onOpenLink: _openingLink ? null : _openLink,
      deleting: state is SessionAuthenticated && state.isDeletingAccount,
      preferences: widget.preferences,
      onChangePassword: _changePassword,
    ),
  );

  Future<void> _changePassword() async {
    final changed = widget.onChangePasswordPressed != null
        ? await widget.onChangePasswordPressed!()
        : await context.push<bool>(AppRoutes.changePassword);
    if (changed == true && mounted) {
      AppNotification.showSuccess(
        message: context.l10n.changePasswordSuccessMessage,
      );
    }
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

final class _AccountActions extends StatelessWidget {
  const _AccountActions({
    required this.onDetails,
    required this.deleting,
    required this.onOpenLink,
    required this.preferences,
    required this.onChangePassword,
  });

  final VoidCallback onDetails;
  final bool deleting;
  final ValueChanged<Uri>? onOpenLink;
  final Widget preferences;
  final VoidCallback onChangePassword;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final consent = context.read<AiSharingConsent?>();
    final session = context.read<SessionBloc>().state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSection(
          key: const Key('settingsAccountSection'),
          title: l.profileAccountSection,
          children: [
            NexLingoNavigationRow(
              key: const Key('profilePersonalInformation'),
              compact: true,
              iconColor: theme.colorScheme.primary,
              icon: Icons.person_outline_rounded,
              title: l.profilePersonalInformation,
              onTap: onDetails,
            ),
            NexLingoNavigationRow(
              key: const Key('profileSubscription'),
              compact: true,
              iconColor: theme.colorScheme.primary,
              icon: Icons.workspace_premium_outlined,
              title: l.profileLearningPlan,
              onTap: () => context.push(AppRoutes.premium),
            ),
            NexLingoNavigationRow(
              key: const Key('settingsChangePasswordAction'),
              compact: true,
              iconColor: theme.colorScheme.primary,
              icon: Icons.lock_outline_rounded,
              title: l.changePasswordAction,
              onTap: onChangePassword,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space6),
        preferences,
        const SizedBox(height: AppSpacing.space6),
        SettingsSection(
          key: const Key('settingsSupportSection'),
          title: l.settingsSupportSection,
          children: [
            if (consent != null && session is SessionAuthenticated)
              ValueListenableBuilder<bool?>(
                valueListenable: consent.listen(session.user.id),
                builder: (context, allowed, _) {
                  final account = session.user.id;
                  return NexLingoNavigationRow(
                    key: const Key('settingsAiSharing'),
                    compact: true,
                    iconColor: theme.colorScheme.primary,
                    icon: Icons.privacy_tip_outlined,
                    title: l.aiSharingTitle,
                    subtitle: allowed == true ? l.aiSharingOn : l.aiSharingOff,
                    onTap: deleting
                        ? null
                        : () async {
                            try {
                              await consent.request(
                                account,
                                () => showAiSharingDialog(context),
                                fromSettings: true,
                              );
                            } on Object {
                              if (context.mounted) {
                                AppNotification.showError(
                                  message: l.aiSharingSaveError,
                                );
                              }
                            }
                          },
                  );
                },
              ),
            NexLingoNavigationRow(
              key: const Key('profileTerms'),
              compact: true,
              iconColor: theme.colorScheme.primary,
              icon: Icons.description_outlined,
              title: l.profileTermsOfService,
              onTap: onOpenLink == null
                  ? null
                  : () => onOpenLink!(AppExternalLinks.terms),
            ),
            NexLingoNavigationRow(
              key: const Key('profilePrivacy'),
              compact: true,
              iconColor: theme.colorScheme.primary,
              icon: Icons.privacy_tip_outlined,
              title: l.profilePrivacyPolicy,
              onTap: onOpenLink == null
                  ? null
                  : () => onOpenLink!(AppExternalLinks.privacy),
            ),
            NexLingoNavigationRow(
              key: const Key('profileSupport'),
              compact: true,
              iconColor: theme.colorScheme.primary,
              icon: Icons.support_agent_rounded,
              title: l.profileCustomerSupport,
              onTap: onOpenLink == null
                  ? null
                  : () => onOpenLink!(AppExternalLinks.support),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space6),
        SettingsSection(
          key: const Key('settingsManagementSection'),
          title: l.settingsManagementSection,
          children: [
            NexLingoNavigationRow(
              key: const Key('profileLogout'),
              compact: true,
              iconColor: theme.colorScheme.primary,
              icon: Icons.logout_rounded,
              title: l.logoutButton,
              onTap: deleting ? null : () => showLogoutConfirmation(context),
            ),
            NexLingoNavigationRow(
              key: const Key('profileDeleteAccount'),
              compact: true,
              iconColor: theme.colorScheme.primary,
              icon: Icons.person_remove_outlined,
              title: l.deleteAccountButton,
              onTap: deleting
                  ? null
                  : () => showDeleteAccountConfirmation(
                      context,
                      onManageSubscriptions: onOpenLink == null
                          ? null
                          : () => onOpenLink!(
                              AppExternalLinks.appleSubscriptions,
                            ),
                    ),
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
      ],
    );
  }
}
