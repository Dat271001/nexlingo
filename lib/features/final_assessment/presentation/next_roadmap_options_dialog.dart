import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/final_assessment/domain/final_assessment.dart';

/// Optional overrides only: leaving fields empty retains backend defaults.
final class NextRoadmapOptionsDialog extends StatefulWidget {
  const NextRoadmapOptionsDialog({required this.achievedCefr, super.key});
  final String? achievedCefr;
  @override
  State<NextRoadmapOptionsDialog> createState() =>
      _NextRoadmapOptionsDialogState();
}

final class _NextRoadmapOptionsDialogState
    extends State<NextRoadmapOptionsDialog> {
  final _form = GlobalKey<FormState>();
  final _minutes = TextEditingController();
  final _skills = <String>{};
  String? _target;
  @override
  void dispose() {
    _minutes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final achieved = NextRoadmapOptions.levels.indexOf(
      widget.achievedCefr ?? '',
    );
    final labels = [
      l.goalSurveyFocusSkillVocabulary,
      l.goalSurveyFocusSkillSpeaking,
      l.goalSurveyFocusSkillPronunciation,
      l.goalSurveyFocusSkillReading,
      l.goalSurveyFocusSkillListening,
      l.goalSurveyFocusSkillGrammar,
    ];
    return AlertDialog(
      title: Text(l.finalAssessmentAdjust),
      titleTextStyle: Theme.of(context).textTheme.titleLarge,
      contentTextStyle: Theme.of(context).textTheme.bodyMedium,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: AppSpacing.space4,
      ),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.finalAssessmentDefaults),
            const SizedBox(height: AppSpacing.space4),
            if (achieved >= 0) ...[
              Text(l.finalAssessmentTarget),
              const SizedBox(height: AppSpacing.space2),
              DropdownButtonFormField<String>(
                key: const Key('nextRoadmapTarget'),
                isExpanded: true,
                decoration: const InputDecoration(),
                items: [
                  for (final level in NextRoadmapOptions.levels.skip(achieved))
                    DropdownMenuItem(value: level, child: Text(level)),
                ],
                onChanged: (value) => _target = value,
              ),
            ],
            const SizedBox(height: AppSpacing.space3),
            Text(l.goalDailyMinutesLabel),
            const SizedBox(height: AppSpacing.space2),
            TextFormField(
              key: const Key('nextRoadmapMinutes'),
              controller: _minutes,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                hintText: '5–120',
                errorMaxLines: 3,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) return null;
                final minutes = int.tryParse(value);
                return minutes == null || minutes < 5 || minutes > 120
                    ? l.finalAssessmentMinutesRange
                    : null;
              },
            ),
            const SizedBox(height: AppSpacing.space4),
            Text(l.goalFocusSkillsLabel),
            const SizedBox(height: AppSpacing.space2),
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space2,
              children: [
                for (var i = 0; i < NextRoadmapOptions.skills.length; i++)
                  FilterChip(
                    label: Text(labels[i]),
                    selected: _skills.contains(NextRoadmapOptions.skills[i]),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _skills.add(NextRoadmapOptions.skills[i]);
                      } else {
                        _skills.remove(NextRoadmapOptions.skills[i]);
                      }
                    }),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('nextRoadmapConfirm'),
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            Navigator.of(context).pop(
              NextRoadmapOptions(
                targetCefr: _target,
                dailyStudyMinutes: int.tryParse(_minutes.text),
                focusSkills: List.unmodifiable(_skills),
              ),
            );
          },
          child: Text(l.finalAssessmentGenerate),
        ),
      ],
    );
  }
}
