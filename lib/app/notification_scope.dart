import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/notifications/application/fcm_service.dart';
import 'package:nexlingo/features/notifications/domain/notification_repository.dart';
import 'package:nexlingo/features/notifications/domain/push_gateway.dart';
import 'package:nexlingo/features/notifications/presentation/notification_cubit.dart';
import 'package:nexlingo/features/notifications/presentation/notification_navigation.dart';
import 'package:nexlingo/l10n/generated/app_localizations.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';

final class NotificationScope extends StatefulWidget {
  const NotificationScope({
    required this.repository,
    required this.service,
    required this.session,
    required this.router,
    required this.child,
    super.key,
  });
  final NotificationRepository repository;
  final FcmService service;
  final SessionBloc session;
  final GoRouter router;
  final Widget child;
  @override
  State<NotificationScope> createState() => _NotificationScopeState();
}

final class _NotificationScopeState extends State<NotificationScope>
    with WidgetsBindingObserver {
  late final NotificationCubit _cubit;
  late final StreamSubscription<SessionState> _subscription;
  String? _account;
  bool _loginPermissionScheduled = false;
  @override
  void initState() {
    super.initState();
    _cubit = NotificationCubit(widget.repository);
    widget.service.onForeground = _foreground;
    widget.service.onTap = _tap;
    _subscription = widget.session.stream.listen(_sessionChanged);
    widget.router.routerDelegate.addListener(_routeChanged);
    _sessionChanged(widget.session.state);
    _routeChanged();
    WidgetsBinding.instance.addObserver(this);
    unawaited(widget.service.start());
  }

  bool get _isLogin =>
      mounted &&
      (widget.session.state is SessionUnauthenticated ||
          widget.session.state is SessionExpired) &&
      widget.router.routerDelegate.currentConfiguration.uri.path ==
          AppRoutes.login;

  void _routeChanged() {
    if (!_isLogin || _loginPermissionScheduled) return;
    _loginPermissionScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isLogin) {
        _loginPermissionScheduled = false;
        return;
      }
      unawaited(
        widget.service
            .requestPermissionForLogin(isCurrent: () => _isLogin)
            .then((requested) {
              if (mounted && !requested) _loginPermissionScheduled = false;
            }),
      );
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _sessionChanged(SessionState state) {
    final account = switch (state) {
      SessionAuthenticated(:final user) ||
      SessionOnboardingRequired(:final user) ||
      SessionOnboardingResolving(:final user) ||
      SessionOnboardingStatusFailure(:final user) => user.id,
      _ => null,
    };
    if (_account != account) {
      _account = account;
      AppNotification.dismissCurrent();
      _cubit.bindAccount(account);
      widget.service.bindAccount(account);
    }
    widget.service.setNavigationReady(false);
    _routeChanged();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.service.setNavigationReady(
          widget.session.state is SessionAuthenticated,
        );
      }
    });
  }

  void _foreground() {
    _cubit.onForeground();
    if (_account == null || !mounted) return;
    final locale = AppNotification.scaffoldMessengerKey.currentContext;
    final l = locale == null ? null : AppLocalizations.of(locale);
    if (l == null) return;
    // No push text is displayed: a delayed delivery can belong to a previous
    // login. Authenticated backend reads are the authoritative content.
    AppNotification.show(
      AppNotificationData(
        type: AppNotificationType.information,
        title: l.notificationsTitle,
        message: l.notificationsNewMessage,
        actionLabel: l.notificationsOpen,
        onAction: () => _tap(const PushNotice(id: 'foreground-inbox')),
      ),
    );
  }

  void _tap(PushNotice notice) {
    if (!mounted || widget.session.state is! SessionAuthenticated) return;
    _cubit.onForeground();
    final location =
        notificationLocation(notice.refUrl) ?? AppRoutes.notifications;
    if (widget.router.state.uri.path == location) {
      return;
    }
    unawaited(widget.router.push<void>(location));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || _account == null) return;
    _cubit.onForeground();
    unawaited(widget.service.start());
    unawaited(widget.service.synchronize());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.router.routerDelegate.removeListener(_routeChanged);
    unawaited(_subscription.cancel());
    unawaited(_cubit.close());
    unawaited(widget.service.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocProvider.value(value: _cubit, child: widget.child);
}
