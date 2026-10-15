import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_bloc.dart';
import 'package:nexlingo/features/authentication/presentation/bloc/session/session_state.dart';
import 'package:nexlingo/features/home/data/home_season_repository.dart';
import 'package:nexlingo/features/home/domain/home_season.dart';
import 'package:nexlingo/features/home/presentation/seasonal/home_season_cubit.dart';

final class SeasonalHomeScope extends StatelessWidget {
  const SeasonalHomeScope({
    required this.child,
    this.repository = const SharedPreferencesHomeSeasonRepository(),
    super.key,
  });
  final Widget child;
  final HomeSeasonRepository repository;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<SessionBloc, SessionState, String?>(
        selector: (state) =>
            state is SessionAuthenticated ? state.user.id : null,
        builder: (context, account) => account == null || account.trim().isEmpty
            ? child
            : BlocProvider(
                key: ValueKey('home-season-$account'),
                create: (_) {
                  final cubit = HomeSeasonCubit(repository, account);
                  unawaited(cubit.load());
                  return cubit;
                },
                child: child,
              ),
      );
}
