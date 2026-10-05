import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/features/authentication/domain/repositories/oauth_browser.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/login/login_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';

/// Binds the app-owned login state to SessionBloc, independently of LoginPage.
final class AuthenticationFlow extends StatefulWidget {
  const AuthenticationFlow({
    required this.loginBloc,
    required this.sessionBloc,
    required this.child,
    this.oauthBrowser,
    super.key,
  });

  final LoginBloc loginBloc;
  final SessionBloc sessionBloc;
  final OAuthBrowser? oauthBrowser;
  final Widget child;

  @override
  State<AuthenticationFlow> createState() => _AuthenticationFlowState();
}

final class _AuthenticationFlowState extends State<AuthenticationFlow> {
  StreamSubscription<void>? _callbacks;
  bool _resuming = false;

  @override
  void initState() {
    super.initState();
    _callbacks = widget.oauthBrowser?.callbacks.listen((_) {
      unawaited(_resumePendingCallback());
    });
    unawaited(_resumePendingCallback());
  }

  Future<void> _resumePendingCallback() async {
    final browser = widget.oauthBrowser;
    if (_resuming || browser == null) return;
    _resuming = true;
    try {
      if (!await browser.hasPendingCallback() || !mounted) return;
      final login = widget.loginBloc;
      if (login.state.isBusy && login.state.status != LoginStatus.success) {
        // A different sign-in already owns authentication; don't queue a switch.
        await browser.takePendingCallback();
        return;
      }
      widget.sessionBloc.add(const SessionLoginRequested());
      login
        ..add(const LoginFlowResetRequested())
        ..add(const LoginOAuthCallbackResumed());
    } finally {
      _resuming = false;
    }
  }

  @override
  void dispose() {
    unawaited(_callbacks?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider<LoginBloc>.value(
    value: widget.loginBloc,
    child: MultiBlocListener(
      listeners: [
        BlocListener<LoginBloc, LoginState>(
          bloc: widget.loginBloc,
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              current.status == LoginStatus.success,
          listener: (context, state) {
            final user = state.user;
            if (user != null) {
              widget.sessionBloc.add(
                SessionAuthenticatedDetected(user, snapshot: state.snapshot),
              );
            }
          },
        ),
        BlocListener<SessionBloc, SessionState>(
          bloc: widget.sessionBloc,
          listenWhen: (_, current) => current is SessionUnauthenticated,
          listener: (context, state) {
            if (widget.loginBloc.state.status == LoginStatus.success) {
              widget.loginBloc.add(const LoginFlowResetRequested());
            }
          },
        ),
      ],
      child: widget.child,
    ),
  );
}
