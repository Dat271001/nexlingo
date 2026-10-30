import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

import '../domain/exercise_audio.dart';
import 'listening_cubit.dart';

final class ListeningControls extends StatefulWidget {
  const ListeningControls({
    required this.cubit,
    required this.listenCount,
    required this.recommended,
    required this.enabled,
    this.durationSeconds,
    super.key,
  });
  final ListeningCubit cubit;
  final int listenCount, recommended;
  final int? durationSeconds;
  final bool enabled;
  @override
  State<ListeningControls> createState() => _ListeningControlsState();
}

final class _ListeningControlsState extends State<ListeningControls>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(widget.cubit.pause());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<ListeningCubit, ExerciseAudioStatus>(
    bloc: widget.cubit,
    builder: (context, state) {
      final l = context.l10n, theme = Theme.of(context);
      return Container(
        padding: const EdgeInsets.all(AppSpacing.space4),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: .05),
          borderRadius: BorderRadius.circular(AppRadius.large),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: StreamBuilder<Duration>(
                    stream: widget.cubit.player.positions,
                    initialData: Duration.zero,
                    builder: (context, snapshot) => Text(
                      '${_time(snapshot.data!.inSeconds)} / ${_time(widget.durationSeconds ?? 0)}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                IconButton.filled(
                  key: const Key('exerciseAudioPlay'),
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(56),
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    shape: const CircleBorder(),
                  ),
                  onPressed:
                      widget.enabled && state != ExerciseAudioStatus.loading
                      ? () => widget.cubit.toggle()
                      : null,
                  tooltip: state == ExerciseAudioStatus.playing
                      ? l.rlgPause
                      : l.rlgPlay,
                  icon: state == ExerciseAudioStatus.loading
                      ? SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: theme.colorScheme.onPrimary,
                          ),
                        )
                      : Icon(
                          state == ExerciseAudioStatus.playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 30,
                          color: widget.enabled
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed:
                          widget.enabled && state != ExerciseAudioStatus.loading
                          ? () => widget.cubit.toggle(restart: true)
                          : null,
                      tooltip: l.rlgReplayAudio,
                      icon: const Icon(Icons.replay_rounded),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              l.rlgListeningCount(widget.listenCount, widget.recommended),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (widget.listenCount >= 100) Text(l.rlgListenLimit),
            if (state == ExerciseAudioStatus.error)
              Text(
                l.rlgAudioError,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      );
    },
  );
  String _time(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}
