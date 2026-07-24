import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class PracticePage extends StatelessWidget {
  const PracticePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.practiceTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: <Widget>[
          Card(
            child: ListTile(
              leading: const Icon(Icons.mic),
              title: Text(context.l10n.pronunciationPractice),
              subtitle: Text(context.l10n.pronunciationExercises),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(AppRoutes.pronunciationList),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => context.go(AppRoutes.pronunciationHistory),
            icon: const Icon(Icons.history),
            label: Text(context.l10n.viewHistory),
          ),
        ],
      ),
    );
  }
}
