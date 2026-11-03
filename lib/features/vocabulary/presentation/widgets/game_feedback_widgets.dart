import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';

import '../bloc/game_feedback_cubit.dart';

final class GameSoundButton extends StatelessWidget {
  const GameSoundButton({required this.feedback, super.key});
  final GameFeedbackCubit feedback;

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<GameFeedbackCubit, GameFeedbackState>(
        bloc: feedback,
        listenWhen: (a, b) => a.saveError != b.saveError,
        listener: (_, _) =>
            AppNotification.showError(message: context.l10n.gameSoundSaveError),
        builder: (context, state) => Semantics(
          toggled: state.enabled,
          child: IconButton(
            key: const Key('gameSoundToggle'),
            tooltip: state.enabled
                ? context.l10n.gameSoundMute
                : context.l10n.gameSoundUnmute,
            onPressed: state.ready && !state.saving ? feedback.toggle : null,
            icon: Icon(
              state.enabled
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
              size: 22,
            ),
          ),
        ),
      );
}

/// A reserved header line, not an overlay: questions never move or lose focus.
final class GameFeedbackNotice extends StatelessWidget {
  const GameFeedbackNotice({required this.feedback, super.key});
  final GameFeedbackCubit feedback;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<GameFeedbackCubit, GameFeedbackState>(
        bloc: feedback,
        builder: (context, state) {
          final l = context.l10n;
          final message = state.streak > 0
              ? l.gameCorrectStreak(state.streak)
              : state.encouragement
              ? l.miniGameKeepGoing
              : state.greeting
              ? l.miniGameReady
              : null;
          final color = state.streak > 0
              ? context.appColors.success
              : Theme.of(context).colorScheme.primary;
          final style = Theme.of(context).textTheme.labelMedium;
          Widget line(String text) => Row(
            children: [
              Icon(
                state.streak > 0
                    ? Icons.auto_awesome
                    : Icons.sentiment_satisfied,
                size: 16,
                color: color,
              ),
              const SizedBox(width: AppSpacing.space2),
              Expanded(
                child: Text(text, style: style?.copyWith(color: color)),
              ),
            ],
          );
          return IgnorePointer(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.space2),
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  ExcludeSemantics(
                    child: Opacity(
                      opacity: 0,
                      child: Stack(
                        children: [
                          line(l.gameCorrectStreak(99)),
                          line(l.miniGameKeepGoing),
                          line(l.miniGameReady),
                        ],
                      ),
                    ),
                  ),
                  if (message != null)
                    Semantics(
                      liveRegion: true,
                      child: KeyedSubtree(
                        key: const Key('gameFeedbackNotice'),
                        child: line(message),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
}
