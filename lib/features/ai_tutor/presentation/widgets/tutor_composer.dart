import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import '../bloc/tutor_chat_cubit.dart';
import 'tutor_appearance.dart';

class TutorComposerPanel extends StatelessWidget {
  const TutorComposerPanel({
    required this.cubit,
    required this.controller,
    super.key,
  });
  final TutorChatCubit cubit;
  final TextEditingController controller;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TutorChatCubit, TutorChatState>(
        bloc: cubit,
        buildWhen: (a, b) =>
            a.canSend != b.canSend ||
            a.config != b.config ||
            a.conversation?.documentRemoved !=
                b.conversation?.documentRemoved ||
            a.loading != b.loading ||
            a.accessLost != b.accessLost ||
            a.unavailable != b.unavailable ||
            a.uncertain != b.uncertain ||
            a.sending != b.sending ||
            a.stopping != b.stopping ||
            a.streaming?.id != b.streaming?.id ||
            a.uploading != b.uploading ||
            a.uploadUncertain != b.uploadUncertain ||
            a.conversation?.id != b.conversation?.id ||
            a.conversation?.attachments.length !=
                b.conversation?.attachments.length,
        builder: (context, state) => TutorComposer(
          controller: controller,
          state: state,
          send: () => cubit.ask(controller.text),
          stop: cubit.stop,
          attach: cubit.attach,
        ),
      );
}

class TutorComposer extends StatelessWidget {
  const TutorComposer({
    super.key,
    required this.controller,
    required this.state,
    required this.send,
    required this.stop,
    required this.attach,
  });
  final TextEditingController controller;
  final TutorChatState state;
  final VoidCallback send, stop, attach;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space3,
        AppSpacing.space2,
        AppSpacing.space3,
        AppSpacing.space2,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.tutorPaper,
              border: Border.all(color: colors.tutorEdge),
              borderRadius: BorderRadius.circular(AppRadius.xLarge),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: l.tutorAttachment,
                  color: colors.primary,
                  disabledColor: colors.primary,
                  onPressed:
                      state.conversation != null &&
                          !state.uploading &&
                          !state.uploadUncertain &&
                          !state.unavailable &&
                          !state.accessLost &&
                          state.config?.enabled == true &&
                          !state.conversation!.documentRemoved &&
                          state.conversation!.attachments.length <
                              state.config!.attachment.maxPerConversation
                      ? attach
                      : null,
                  icon: const Icon(Icons.attach_file),
                ),
                Expanded(
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, _) => TextField(
                      key: const Key('tutorComposer'),
                      controller: controller,
                      onTapOutside: (_) =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      minLines: 1,
                      maxLines: 5,
                      enabled:
                          ((state.isDraft && state.loading) ||
                              (!state.loading &&
                                  state.config?.enabled == true)) &&
                          state.conversation?.documentRemoved != true &&
                          !state.accessLost &&
                          !state.unavailable &&
                          !state.uncertain &&
                          !state.sending,
                      maxLength: state.config?.maxMessageChars,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: l.tutorComposer,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        counterText:
                            state.config != null &&
                                value.text.length >=
                                    state.config!.maxMessageChars * .9
                            ? '${value.text.length}/${state.config!.maxMessageChars}'
                            : '',
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.space3,
                        ),
                      ),
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                    ),
                  ),
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (context, value, _) => IconButton(
                    tooltip: state.streaming != null
                        ? l.tutorStop
                        : l.tutorSend,
                    onPressed: state.streaming != null
                        ? (state.stopping ? null : stop)
                        : state.canSend &&
                              value.text.trim().isNotEmpty &&
                              value.text.trim().length <=
                                  state.config!.maxMessageChars
                        ? send
                        : null,
                    color: colors.tutorAccent,
                    disabledColor: colors.primary.withValues(alpha: .38),
                    icon: Icon(
                      state.streaming != null
                          ? Icons.stop_rounded
                          : Icons.send_rounded,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space1),
          Text(
            l.tutorDisclaimer,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.normal,
              fontSize: 11,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
