import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import '../bloc/tutor_chat_cubit.dart';

/// Context and actionable status only; usage limits are enforced by the server.
class TutorChatContext extends StatelessWidget {
  const TutorChatContext({required this.cubit, this.onNew, super.key});
  final TutorChatCubit cubit;
  final VoidCallback? onNew;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TutorChatCubit, TutorChatState>(
        bloc: cubit,
        buildWhen: (a, b) =>
            a.config != b.config ||
            a.loading != b.loading ||
            a.refreshing != b.refreshing ||
            a.unavailable != b.unavailable ||
            a.accessLost != b.accessLost ||
            a.questionContext != b.questionContext ||
            a.contextRejected != b.contextRejected ||
            a.sending != b.sending ||
            a.uncertain != b.uncertain ||
            a.retryAt != b.retryAt ||
            a.conversation?.documentRemoved != b.conversation?.documentRemoved,
        builder: (context, state) {
          if (state.loading || state.accessLost) return const SizedBox.shrink();
          final l = context.l10n, theme = Theme.of(context);
          Widget? status;
          if (state.conversation?.documentRemoved == true) {
            status = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.tutorRemoved),
                TextButton.icon(
                  onPressed: onNew,
                  icon: const Icon(Icons.add),
                  label: Text(l.tutorNew),
                ),
              ],
            );
          } else if (state.config == null || state.unavailable) {
            status = TextButton.icon(
              onPressed: state.refreshing ? null : cubit.load,
              icon: const Icon(Icons.refresh),
              label: Text(l.tutorConfigRetry),
            );
          } else if (state.contextRejected) {
            status = TextButton.icon(
              onPressed: cubit.clearContext,
              icon: const Icon(Icons.link_off),
              label: Text(l.tutorWithoutContext),
            );
          } else if (state.questionContext != null) {
            status = Row(
              children: [
                const Icon(Icons.quiz_outlined, size: 18),
                const SizedBox(width: AppSpacing.space2),
                Expanded(child: Text(l.tutorQuestionContext)),
                IconButton(
                  onPressed: state.sending || state.uncertain
                      ? null
                      : cubit.clearContext,
                  tooltip: l.tutorWithoutContext,
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            );
          }
          final retryAt = state.retryAt;
          if (status == null && retryAt == null) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
            child: DefaultTextStyle(
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ?status,
                  if (retryAt != null && state.coolingDown)
                    Text(
                      l.tutorRetryAt(
                        DateFormat.Hms(
                          Localizations.localeOf(context).toLanguageTag(),
                        ).format(retryAt.toLocal()),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
}
