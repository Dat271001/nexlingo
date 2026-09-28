import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/mini_game_cubit.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot.dart';

NexLingoMascotState miniGameMascotState(MiniGameState state) {
  if (state.status == MiniGameStatus.complete) {
    return NexLingoMascotState.celebrating;
  }
  if (state.isCorrect == false) return NexLingoMascotState.encouraging;
  if (state.isCorrect == true) {
    return state.consecutiveCorrect >= 3
        ? NexLingoMascotState.celebrating
        : NexLingoMascotState.success;
  }
  return NexLingoMascotState.idle;
}

/// Reaction settling rebuilds only this header, not the active question.
final class MiniGameReaction extends StatefulWidget {
  const MiniGameReaction({required this.cubit, super.key});
  final MiniGameCubit cubit;
  @override
  State<MiniGameReaction> createState() => _MiniGameReactionState();
}

final class _MiniGameReactionState extends State<MiniGameReaction> {
  NexLingoMascotState _mode = NexLingoMascotState.idle;
  bool _wrongStreak = false;
  Timer? _settle;
  @override
  void dispose() {
    _settle?.cancel();
    super.dispose();
  }

  void _react(MiniGameState state) {
    _settle?.cancel();
    setState(() {
      _mode = miniGameMascotState(state);
      _wrongStreak = state.consecutiveWrong >= 2;
    });
    if (state.status != MiniGameStatus.complete) {
      _settle = Timer(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => _mode = NexLingoMascotState.idle);
      });
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<MiniGameCubit, MiniGameState>(
    bloc: widget.cubit,
    listenWhen: (a, b) =>
        a.answerCount != b.answerCount ||
        (a.status != b.status &&
            (b.status == MiniGameStatus.complete ||
                b.status == MiniGameStatus.loading)),
    listener: (_, state) => _react(state),
    child: Row(
      children: [
        NexLingoMascot(
          key: const Key('miniGameMascot'),
          state: _mode,
          size: AppSpacing.space20,
        ),
        const SizedBox(width: AppSpacing.space3),
        Expanded(
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              // Reserve natural localized feedback height, including large text.
              ExcludeSemantics(
                child: Opacity(
                  opacity: 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.l10n.miniGameKeepGoing),
                      Text(context.l10n.miniGameGreat),
                    ],
                  ),
                ),
              ),
              Semantics(
                liveRegion: true,
                child: Text(
                  switch (_mode) {
                    NexLingoMascotState.success => context.l10n.vocabCorrect,
                    NexLingoMascotState.celebrating =>
                      context.l10n.miniGameGreat,
                    NexLingoMascotState.encouraging =>
                      _wrongStreak
                          ? context.l10n.miniGameKeepGoing
                          : context.l10n.miniGameNextTry,
                    _ => '',
                  },
                  key: const Key('miniGameReactionText'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
