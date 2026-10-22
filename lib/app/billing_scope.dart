import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/premium/presentation/billing_cubit.dart';

final class BillingScope extends StatefulWidget {
  const BillingScope({
    required this.session,
    required this.cubit,
    required this.child,
    super.key,
  });
  final SessionBloc session;
  final BillingCubit cubit;
  final Widget child;
  @override
  State<BillingScope> createState() => _BillingScopeState();
}

final class _BillingScopeState extends State<BillingScope> {
  late final StreamSubscription<SessionState> _subscription;
  @override
  void initState() {
    super.initState();
    _subscription = widget.session.stream.listen(_sync);
    _sync(widget.session.state);
  }

  void _sync(SessionState state) {
    final user = switch (state) {
      SessionAuthenticated(:final user) ||
      SessionOnboardingResolving(:final user) ||
      SessionOnboardingRequired(:final user) ||
      SessionOnboardingStatusFailure(:final user) => user,
      _ => null,
    };
    unawaited(widget.cubit.setAccount(user?.id.toString()));
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    unawaited(widget.cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocProvider.value(value: widget.cubit, child: widget.child);
}
