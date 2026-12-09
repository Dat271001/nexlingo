import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import '../../domain/tutor.dart';

Future<void> showTutorLimit(BuildContext context, TutorIssue issue) async {
  final l = context.l10n;
  final reset = issue.resetAt;
  final target = issue.upgradeTo?.trim();
  final upgrade = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      titleTextStyle: Theme.of(context).textTheme.titleLarge,
      contentTextStyle: Theme.of(context).textTheme.bodyMedium,
      icon: const Icon(Icons.auto_awesome_outlined),
      title: Text(l.tutorLimitTitle),
      content: Text(
        [
          l.tutorLimitBody,
          if (reset != null)
            l.tutorResetAt(
              DateFormat.yMd(
                Localizations.localeOf(context).toLanguageTag(),
              ).add_Hm().format(reset.toLocal()),
            ),
        ].join('\n\n'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
        if (target != null && target.isNotEmpty)
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.tutorUpgradeTo(target.replaceAll('_', ' '))),
          ),
      ],
    ),
  );
  if (upgrade == true && context.mounted) {
    await context.push<void>(AppRoutes.premium);
  }
}
