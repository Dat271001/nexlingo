import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/notifications/application/fcm_service.dart';
import 'package:nexlingo/features/premium/domain/billing_repository.dart';
import '../domain/chat.dart';
import 'chat_inbox_cubit.dart';

class ChatScope extends StatefulWidget {
  const ChatScope({
    required this.repository,
    required this.realtime,
    required this.session,
    required this.child,
    this.fcm,
    this.billing,
    super.key,
  });
  final ChatRepository repository;
  final ChatRealtime realtime;
  final SessionBloc session;
  final FcmService? fcm;
  final BillingRepository? billing;
  final Widget child;
  @override
  State<ChatScope> createState() => _ChatScopeState();
}

class _ChatScopeState extends State<ChatScope> with WidgetsBindingObserver {
  late final ChatInboxCubit inbox;
  late final StreamSubscription<SessionState> auth;
  @override
  void initState() {
    super.initState();
    inbox = ChatInboxCubit(
      widget.repository,
      widget.realtime,
      billing: widget.billing,
    );
    widget.realtime.setForeground(
      WidgetsBinding.instance.lifecycleState == null ||
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed,
    );
    auth = widget.session.stream.listen(_bind);
    _bind(widget.session.state);
    widget.fcm?.onChatForeground = (notice) {
      inbox.changed();
      final id = notice.target?.conversationId;
      if (id != null) widget.realtime.invalidateConversation(id);
    };
    WidgetsBinding.instance.addObserver(this);
  }

  void _bind(SessionState state) => inbox.bind(
    state is SessionAuthenticated ? state.user.id : null,
    role: state is SessionAuthenticated ? state.user.role : null,
  );
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    widget.realtime.setForeground(state == AppLifecycleState.resumed);
    if (state == AppLifecycleState.resumed) inbox.changed();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.fcm?.onChatForeground = null;
    unawaited(auth.cancel());
    inbox.bind(null);
    unawaited(inbox.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocProvider.value(value: inbox, child: widget.child);
}

class ChatConnectionBoundary extends StatefulWidget {
  const ChatConnectionBoundary({required this.child, super.key});
  final Widget child;
  @override
  State<ChatConnectionBoundary> createState() => _ChatConnectionBoundaryState();
}

class _ChatConnectionBoundaryState extends State<ChatConnectionBoundary> {
  void Function()? _release;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (visible) {
      _release ??= context.read<ChatInboxCubit>().retainConnection();
    } else {
      _release?.call();
      _release = null;
    }
  }

  @override
  void dispose() {
    _release?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
