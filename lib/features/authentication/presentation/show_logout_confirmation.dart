import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';

final _openLogoutDialogs = Expando<bool>();

Future<void> showLogoutConfirmation(BuildContext context) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  if (_openLogoutDialogs[navigator] == true) return;
  final session = context.read<SessionBloc>();
  final previousSession = session.state;
  final l10n = context.l10n;
  _openLogoutDialogs[navigator] = true;
  try {
    await showNexLingoDialog(
      context: context,
      dialogKey: const Key('logoutConfirmationDialog'),
      title: l10n.logoutConfirmationTitle,
      message: l10n.logoutConfirmationMessage,
      icon: Icons.logout_rounded,
      primaryLabel: l10n.logoutButton,
      destructive: true,
      primaryKey: const Key('logoutConfirmButton'),
      secondaryLabel: l10n.placementLogoutCancel,
      secondaryKey: const Key('logoutCancelButton'),
      onPrimary: () async {
        if (session.isClosed || session.state != previousSession) return true;
        final settled = session.stream.firstWhere(
          (state) => state != previousSession,
          orElse: () => session.state,
        );
        session.add(const SessionLogoutRequested());
        await settled;
        return true;
      },
    );
  } finally {
    _openLogoutDialogs[navigator] = false;
  }
}
