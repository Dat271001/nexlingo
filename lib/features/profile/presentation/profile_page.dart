import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';

final class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.profileTitle)),
      body: SafeArea(
        top: false,
        child: BlocBuilder<SessionBloc, SessionState>(
          builder: (context, state) {
            final user = state is SessionAuthenticated ? state.user : null;
            final l = context.l10n;
            final theme = Theme.of(context);
            final name = user?.fullName.trim() ?? '';
            final email = user?.email ?? '';
            final display = name.isEmpty ? email : name;
            return ListView(
              padding: ContentConstraints.pagePadding(
                MediaQuery.sizeOf(context).width,
              ),
              children: [
                Row(
                  children: [
                    ExcludeSemantics(
                      child: CircleAvatar(
                        radius: 28,
                        child: Text(
                          display.isEmpty
                              ? ''
                              : display.characters.first.toUpperCase(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(display, style: theme.textTheme.titleLarge),
                          if (name.isNotEmpty)
                            Text(email, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Text(
                  l.profileAccountSection,
                  style: theme.textTheme.titleSmall,
                ),
                ListTile(
                  key: const Key('profileChangePassword'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.password_rounded),
                  title: Text(l.changePasswordAction),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go(AppRoutes.changePassword),
                ),
                const Divider(),
                Text(
                  l.profileApplicationSection,
                  style: theme.textTheme.titleSmall,
                ),
                ListTile(
                  key: const Key('profileSettings'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.settings_outlined),
                  title: Text(l.settingsTitle),
                  subtitle: Text(l.profileSettingsSummary),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go(AppRoutes.settings),
                ),
                const Divider(),
                ListTile(
                  key: const Key('profileLogout'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.logout),
                  title: Text(l.logoutButton),
                  onTap: () => context.read<SessionBloc>().add(
                    const SessionLogoutRequested(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
