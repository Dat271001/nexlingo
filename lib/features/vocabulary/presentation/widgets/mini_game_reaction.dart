import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/mini_game_cubit.dart';
import 'package:nexlingo/shared/mascot/mascot_reaction_overlay.dart';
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

final class MiniGameReaction extends StatefulWidget {
  const MiniGameReaction({required this.cubit, super.key});
  final MiniGameCubit cubit;
  @override
  State<MiniGameReaction> createState() => _MiniGameReactionState();
}

final class _MiniGameReactionState extends State<MiniGameReaction> {
  final _controller = MascotReactionController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _greet();
    }
  }

  void _greet() => _controller.show(
    MascotReaction(
      state: NexLingoMascotState.greeting,
      message: context.l10n.miniGameReady,
      duration: const Duration(milliseconds: 1600),
    ),
  );

  void _react(MiniGameState state) {
    final l = context.l10n;
    if (state.status == MiniGameStatus.loading) {
      _greet();
    } else if (state.status == MiniGameStatus.failure ||
        (state.status == MiniGameStatus.ready && state.current == null)) {
      _controller.dismiss();
    } else if (state.status == MiniGameStatus.complete) {
      _controller.show(
        MascotReaction(
          state: NexLingoMascotState.celebrating,
          message: l.mascotComplete,
          subtitle: l.miniGameGreat,
        ),
      );
    } else if (state.status == MiniGameStatus.feedback) {
      final milestone =
          state.isCorrect == true &&
          state.consecutiveCorrect >= 3 &&
          state.consecutiveCorrect % 3 == 0;
      final encouragement =
          state.isCorrect == false &&
          state.consecutiveWrong >= 2 &&
          state.consecutiveWrong.isEven;
      if (milestone || encouragement) {
        _controller.show(
          MascotReaction(
            state: miniGameMascotState(state),
            message: milestone
                ? l.miniGameWinStreak(state.consecutiveCorrect)
                : l.miniGameKeepGoing,
            subtitle: milestone ? l.miniGameGreat : l.miniGameTryAgain,
          ),
        );
      } else {
        _controller.dismiss();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<MiniGameCubit, MiniGameState>(
        bloc: widget.cubit,
        listenWhen: (a, b) =>
            a.answerCount != b.answerCount || a.status != b.status,
        listener: (_, state) => _react(state),
        child: MascotReactionOverlay(
          controller: _controller,
          keyPrefix: 'miniGame',
        ),
      );
}
