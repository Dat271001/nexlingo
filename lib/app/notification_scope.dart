import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/notifications/application/fcm_service.dart';
import 'package:nexlingo/features/notifications/domain/notification_repository.dart';
import 'package:nexlingo/features/notifications/domain/notification_target.dart';
import 'package:nexlingo/features/notifications/domain/push_gateway.dart';
import 'package:nexlingo/features/notifications/presentation/notification_cubit.dart';
import 'package:nexlingo/features/notifications/presentation/notification_navigation.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';

final class NotificationScope extends StatefulWidget {
  const NotificationScope({
    required this.repository,
    required this.service,
    required this.session,
    required this.router,
    required this.child,
    this.assignmentRepository,
    super.key,
  });
  final NotificationRepository repository;
  final FcmService service;
  final SessionBloc session;
  final GoRouter router;
  final Widget child;
  final MinigameRepository? assignmentRepository;
  @override
  State<NotificationScope> createState() => _NotificationScopeState();
}

final class _NotificationScopeState extends State<NotificationScope>
    with WidgetsBindingObserver {
  late final NotificationCubit _cubit;
  late final StreamSubscription<SessionState> _subscription;
  String? _account;
  bool _loginPermissionScheduled = false;
  bool _openingNotification = false;
  String? _openingChatLocation;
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
    if (widget.session.state is SessionAuthenticated) {
      final account = _account;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted ||
            account != _account ||
            widget.session.state is! SessionAuthenticated) {
          return;
        }
        final path = widget.router.state.uri.path;
        if (path != AppRoutes.home && path != AppRoutes.splash) {
          unawaited(_cubit.loadDeferredCount());
        }
      });
    }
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
      _cubit.bindAccount(account, deferInitialCount: true);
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
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _foreground(PushNotice notice) {
    final chat = notice.target?.route == NotificationRoute.chat;
    if (!chat) _cubit.onForeground();
    final account = _account;
    if (!mounted ||
        account == null ||
        widget.session.state is! SessionAuthenticated) {
      return;
    }
    if (chat &&
        widget.router.routerDelegate.currentConfiguration.uri.path ==
            notificationLocation(notice.refUrl, target: notice.target)) {
      return;
    }
    unawaited(widget.service.presentForeground(notice));
  }

  Future<void> _tap(PushNotice notice) async {
    if (!mounted ||
        (_openingNotification &&
            notice.target?.route != NotificationRoute.chat) ||
        widget.session.state is! SessionAuthenticated) {
      return;
    }
    if (notice.target?.route != NotificationRoute.chat) {
      unawaited(_cubit.refreshCount());
      unawaited(_cubit.refresh());
    }
    final location =
        notificationLocation(notice.refUrl, target: notice.target) ??
        AppRoutes.notifications;
    if (notice.target?.route == NotificationRoute.chat) {
      if (_openingChatLocation == location ||
          widget.router.routerDelegate.currentConfiguration.uri.toString() ==
              location) {
        return;
      }
      _openingChatLocation = location;
      unawaited(widget.router.push<void>(location));
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _openingChatLocation == location) {
          _openingChatLocation = null;
        }
      });
      return;
    }
    if (widget.router.state.uri.toString() == location) {
      return;
    }
    final account = _account;
    final origin = widget.router.routerDelegate.currentConfiguration;
    _openingNotification = true;
    try {
      await openNotificationLocation(
        widget.router,
        location,
        assignmentRepository: widget.assignmentRepository,
        isCurrent: () =>
            mounted &&
            account == _account &&
            widget.session.state is SessionAuthenticated &&
            widget.router.routerDelegate.currentConfiguration == origin,
        onUnavailable: () {
          final routeContext =
              widget.router.routerDelegate.navigatorKey.currentContext;
          if (routeContext != null) {
            AppNotification.showError(
              message: routeContext.l10n.notificationsOpenError,
            );
          }
        },
      );
    } finally {
      _openingNotification = false;
    }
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
