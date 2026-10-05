import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/nexlingo_primary_button.dart';

import '../bloc/speaking_session_cubit.dart';

final class SpeakingTextSheet extends StatefulWidget {
  const SpeakingTextSheet({super.key});
  @override
  State<SpeakingTextSheet> createState() => _SpeakingTextSheetState();
}

final class _SpeakingTextSheetState extends State<SpeakingTextSheet> {
  final _text = TextEditingController();
  bool _invalid = false;
  bool _saveFailed = false;
  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<SpeakingSessionCubit, SpeakingSessionState>(
    builder: (context, state) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.speakingTextInput,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _text,
                autofocus: true,
                minLines: 2,
                maxLines: 4,
                maxLength: 4000,
                enabled: state.canRecord,
                decoration: InputDecoration(
                  labelText: context.l10n.speakingTextLabel,
                  errorText: _invalid
                      ? context.l10n.speakingTextValidation
                      : null,
                ),
                onChanged: (_) {
                  if (_invalid) setState(() => _invalid = false);
                },
              ),
              if (state.failure != null || _saveFailed)
                AppErrorFeedback(
                  message: context.l10n.speakingError,
                  errorIdentity: state.failure,
                ),
              NexLingoPrimaryButton(
                loading: state.phase == SpeakingPhase.uploading,
                onPressed: !state.canRecord
                    ? null
                    : () async {
                        if (_text.text.trim().isEmpty ||
                            _text.text.length > 4000) {
                          setState(() => _invalid = true);
                          return;
                        }
                        FocusScope.of(context).unfocus();
                        final cubit = context.read<SpeakingSessionCubit>();
                        setState(() => _saveFailed = false);
                        await cubit.submitText(_text.text);
                        if (!context.mounted) return;
                        if (cubit.state.failure != null &&
                            !cubit.state.pendingInput) {
                          // A failed local journal write must not discard the draft.
                          setState(() => _saveFailed = true);
                          await cubit.reconcile();
                        } else {
                          Navigator.pop(context);
                        }
                      },
                icon: Icons.send,
                label: context.l10n.speakingSend,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
