import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import '../bloc/tutor_chat_cubit.dart';
import 'tutor_waiting_indicator.dart';

class TutorStatusFooter extends StatelessWidget {
  const TutorStatusFooter({required this.cubit, super.key});
  final TutorChatCubit cubit;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TutorChatCubit, TutorChatState>(
        bloc: cubit,
        buildWhen: (a, b) =>
            a.sending != b.sending ||
            a.streaming?.id != b.streaming?.id ||
            a.waiting != b.waiting ||
            a.refreshing != b.refreshing ||
            a.uploadUncertain != b.uploadUncertain ||
            a.uploading != b.uploading ||
            a.uploadProgress != b.uploadProgress,
        builder: (context, state) {
          final l = context.l10n;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.sending && state.streaming == null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space4,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TutorWaitingIndicator(label: l.tutorThinking),
                  ),
                ),
              if (state.waiting)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space4,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.tutorWaiting,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      IconButton(
                        tooltip: l.tutorCheck,
                        onPressed: state.refreshing ? null : cubit.recover,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                ),
              if (state.uploadUncertain)
                ListTile(
                  title: Text(
                    l.tutorUploadWaiting,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  trailing: IconButton(
                    tooltip: l.tutorCheck,
                    onPressed: cubit.reconcileAttachments,
                    icon: const Icon(Icons.refresh),
                  ),
                ),
              if (state.uploading)
                LinearProgressIndicator(
                  value: state.uploadProgress > 0 ? state.uploadProgress : null,
                ),
            ],
          );
        },
      );
}
