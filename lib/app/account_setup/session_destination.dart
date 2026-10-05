import 'package:flutter/widgets.dart';
import 'package:nexlingo/core/logging/boot_trace.dart';

/// Records the first destination frame without triggering route resolution.
final class SessionDestination extends StatefulWidget {
  const SessionDestination({required this.child, super.key});
  final Widget child;
  @override
  State<SessionDestination> createState() => _SessionDestinationState();
}

final class _SessionDestinationState extends State<SessionDestination> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      BootTrace.mark(BootMarker.destinationMounted);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
