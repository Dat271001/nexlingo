import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/shared/mascot/mascot_reaction_overlay.dart';
import 'package:nexlingo/shared/mascot/nexlingo_mascot_state.dart';
import 'bloc/placement_test_bloc.dart';

/// Uses only accepted server feedback; never evaluates placement answers.
final class PlacementMascotReaction extends StatefulWidget {
  const PlacementMascotReaction({required this.bloc, super.key});
  final PlacementTestBloc bloc;
  @override
  State<PlacementMascotReaction> createState() =>
      _PlacementMascotReactionState();
}

final class _PlacementMascotReactionState
    extends State<PlacementMascotReaction> {
  final _controller = MascotReactionController();
  final _seen = <(int?, int?)>{};
  bool _greeted = false, _completed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _react(widget.bloc.state);
    });
  }

  void _react(PlacementTestState state) {
    if (state.status == PlacementTestStatus.initial) {
      _seen.clear();
      _greeted = false;
      _completed = false;
      _controller.dismiss();
      return;
    }
    if (state.isBusy ||
        state.isRecording ||
        state.failure != null ||
        state.status == PlacementTestStatus.syncRequired ||
        state.status == PlacementTestStatus.skipSucceeded) {
      _controller.dismiss();
      return;
    }
    final l = context.l10n;
    if (state.status == PlacementTestStatus.result && state.result != null) {
      if (_completed) return;
      _completed = true;
      _controller.show(
        MascotReaction(
          state: NexLingoMascotState.celebrating,
          message: l.mascotComplete,
          subtitle: l.setupCoachCorrect,
        ),
      );
      return;
    }
    final question = state.question;
    if (state.status != PlacementTestStatus.question ||
        question == null ||
        !_seen.add((question.sessionId, question.id))) {
      return;
    }
    if (!_greeted) {
      _greeted = true;
      _controller.show(
        MascotReaction(
          state: NexLingoMascotState.greeting,
          message: l.setupCoachReady,
          duration: const Duration(milliseconds: 1600),
        ),
      );
      return;
    }
    final coach = state.coach;
    if (coach.correct == true &&
        coach.correctStreak >= 3 &&
        coach.correctStreak % 3 == 0) {
      _controller.show(
        MascotReaction(
          state: NexLingoMascotState.celebrating,
          message: l.setupCoachStreak(coach.correctStreak),
          subtitle: l.setupCoachCorrect,
        ),
      );
    } else if (coach.correct == false &&
        coach.wrongStreak >= 2 &&
        coach.wrongStreak.isEven) {
      _controller.show(
        MascotReaction(
          state: NexLingoMascotState.encouraging,
          message: l.setupCoachEncourage,
          subtitle: l.setupCoachSupport,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<PlacementTestBloc, PlacementTestState>(
        bloc: widget.bloc,
        listenWhen: (a, b) =>
            a.status != b.status ||
            a.question != b.question ||
            a.coach != b.coach ||
            a.failure != b.failure ||
            a.isRecording != b.isRecording,
        listener: (_, state) => _react(state),
        child: MascotReactionOverlay(
          controller: _controller,
          keyPrefix: 'placement',
        ),
      );
}
