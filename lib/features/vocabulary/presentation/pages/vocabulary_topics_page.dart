import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_list_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';

final class VocabularyTopicsPage extends StatefulWidget {
  const VocabularyTopicsPage({required this.repository, super.key});
  final VocabularyRepository repository;
  @override
  State<VocabularyTopicsPage> createState() => _VocabularyTopicsPageState();
}

final class _VocabularyTopicsPageState extends State<VocabularyTopicsPage> {
  late final cubit = VocabularyTopicsCubit(repository: widget.repository)
    ..load();
  final search = TextEditingController();
  Future<void> _openTopic(int id) async {
    final revision = VocabularyRevision.shared.state;
    await context.push<void>(AppRoutes.vocabularyTopic(id));
    if (mounted && revision != VocabularyRevision.shared.state) {
      await cubit.refresh();
    }
  }

  @override
  void dispose() {
    search.dispose();
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: nexLingoAppBar(context, title: Text(context.l10n.vocabAllTopics)),
    body: VocabularyPagedBody<VocabularyTopic>(
      cubit: cubit,
      emptyMessage: context.l10n.vocabEmptyTopics,
      header: VocabularySearchField(
        controller: search,
        onChanged: cubit.search,
        label: context.l10n.vocabSearchTopics,
      ),
      itemBuilder: (context, topic) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.space3),
        child: VocabularyTopicTile(
          topic: topic,
          onTap: () => _openTopic(topic.id),
        ),
      ),
    ),
  );
}
