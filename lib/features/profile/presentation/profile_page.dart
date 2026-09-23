import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/authentication/presentation/show_logout_confirmation.dart';
import 'package:nexlingo/features/profile/domain/profile_repository.dart';
import 'package:nexlingo/features/profile/presentation/profile_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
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
            return RefreshIndicator(
              onRefresh: () => _refresh(force: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: ContentConstraints.pagePadding(
                  MediaQuery.sizeOf(context).width,
                ),
                children: [
                  if (_cubit?.state.failure != null)
                    ListTile(
                      title: Text(l.vocabLoadError),
                      trailing: TextButton(
                        onPressed: () => _refresh(force: true),
                        child: Text(l.tryAgain),
                      ),
                    ),
                  Row(
                    children: [
                      ExcludeSemantics(
                        child: CircleAvatar(
                          radius: 28,
                          backgroundColor: theme.colorScheme.primaryContainer,
                          foregroundColor: theme.colorScheme.onPrimaryContainer,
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
                              Text(
                                email,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const _ProfileActions(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

final class _ProfileActions extends StatelessWidget {
  const _ProfileActions();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        Text(l.profileAccountSection, style: theme.textTheme.titleSmall),
        NexLingoNavigationRow(
          key: const Key('profileChangePassword'),
          icon: Icons.password_rounded,
          title: l.changePasswordAction,
          onTap: () => context.push(AppRoutes.changePassword),
        ),
        const SizedBox(height: 24),
        Text(l.profileApplicationSection, style: theme.textTheme.titleSmall),
        NexLingoNavigationRow(
          key: const Key('profileSettings'),
          icon: Icons.settings_outlined,
          title: l.settingsTitle,
          subtitle: l.profileSettingsSummary,
          onTap: () => context.push(AppRoutes.settings),
        ),
        const Divider(),
        ListTile(
          key: const Key('profileLogout'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.logout),
          title: Text(l.logoutButton),
          onTap: () => showLogoutConfirmation(context),
        ),
      ],
    );
  }
}
