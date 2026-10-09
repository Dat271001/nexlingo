import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';

import '../domain/repositories/adaptive_learning_repository.dart';
import 'bloc/today_plan_cubit.dart';

/// Account-bound memory only. Logout/account replacement closes pending owners.
final class AdaptiveLearningScope extends StatelessWidget {
  const AdaptiveLearningScope({
    required this.repository,
    required this.child,
    super.key,
  });
  final AdaptiveLearningRepository? repository;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      BlocSelector<SessionBloc, SessionState, String?>(
        selector: (state) =>
            state is SessionAuthenticated ? state.user.id : null,
        builder: (context, account) => account == null || repository == null
            ? child
            : BlocProvider(
                key: ValueKey('today-plan-$account'),
                create: (_) => TodayPlanCubit(repository!),
                child: child,
              ),
      );
}
