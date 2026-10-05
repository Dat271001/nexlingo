import 'package:flutter/material.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';

final class LearningPage extends StatelessWidget {
  const LearningPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: nexLingoAppBar(context, title: Text(context.l10n.learningTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Text(context.l10n.comingSoon, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
