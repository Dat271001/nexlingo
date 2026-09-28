import 'package:flutter/widgets.dart';
import 'package:nexlingo/core/logging/boot_trace.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_event.dart';

/// Starts cached-session reconciliation only after the destination has painted.
final class SessionDestination extends StatefulWidget {
  const SessionDestination({
    required this.session,
    required this.child,
    super.key,
  });
  final SessionBloc session;
  final Widget child;
  @override
  State<SessionDestination> createState() => _SessionDestinationState();
}

final class _SessionDestinationState extends State<SessionDestination> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.session.isClosed) return;
      BootTrace.mark(BootMarker.destinationMounted);
      widget.session.add(const SessionDestinationMounted());
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
