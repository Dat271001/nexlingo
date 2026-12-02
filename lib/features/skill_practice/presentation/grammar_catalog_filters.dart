import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_filter_menu.dart';

import 'exercise_catalog_cubit.dart';

final class GrammarCatalogFilters extends StatelessWidget {
  const GrammarCatalogFilters({
    required this.state,
    required this.onLevel,
    required this.onTopic,
    super.key,
  });

  final ExerciseCatalogState state;
  final ValueChanged<String?> onLevel;
  final ValueChanged<int?> onTopic;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final vietnamese = Localizations.localeOf(context).languageCode == 'vi';
    final level = NexLingoFilterMenu<String?>(
      key: const Key('grammarLevelFilter'),
      title: l.rlgLevelFilter,
      selected: state.cefr,
      options: {
        null: l.rlgAllLevels,
        for (final value in ['A1', 'A2', 'B1', 'B2', 'C1', 'C2']) value: value,
      },
      onSelected: onLevel,
    );
    final topic = NexLingoFilterMenu<int?>(
      key: const Key('grammarTopicFilter'),
      title: l.rlgGrammarFilter,
      selected: state.grammarPointId,
      enabled: !state.loading && state.points.isNotEmpty,
      options: {
        null: l.rlgAllGrammar,
        for (final point in state.points)
          point.id: vietnamese ? point.nameVi : point.nameEn,
      },
      onSelected: onTopic,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
        if (constraints.maxWidth < 280 * scale) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              level,
              const SizedBox(height: AppSpacing.space2),
              topic,
            ],
          );
        }
        return Row(
          children: [
            Expanded(flex: 2, child: level),
            const SizedBox(width: AppSpacing.space2),
            Expanded(flex: 3, child: topic),
          ],
        );
      },
    );
  }
}
