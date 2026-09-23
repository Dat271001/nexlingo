import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_reads.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_audio_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_list_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class VocabularyListPage extends StatefulWidget {
  const VocabularyListPage({
    required this.repository,
    required this.playbackRepository,
    this.topicId,
    super.key,
  });
  final VocabularyRepository repository;
  final AudioPlaybackRepository playbackRepository;
  final int? topicId;
  @override
  State<VocabularyListPage> createState() => _VocabularyListPageState();
}

final class _VocabularyListPageState extends State<VocabularyListPage> {
  late final cubit = VocabularyListCubit(
    repository: widget.repository,
    topicId: widget.topicId,
  )..load();
  late final audio = VocabularyAudioCubit(
    playbackRepository: widget.playbackRepository,
  );
  final search = TextEditingController();
  VocabularyTopic? topic;
  bool topicFailed = false;
  int revision = VocabularyRevision.shared.state;
  void _onReturn() {
    if (revision == VocabularyRevision.shared.state) return;
    revision = VocabularyRevision.shared.state;
    unawaited(cubit.load());
    if (widget.topicId != null) unawaited(_loadTopic());
  }

  @override
  void initState() {
    super.initState();
    if (widget.topicId != null) unawaited(_loadTopic());
  }

  Future<void> _loadTopic({bool force = false}) async {
    await for (final result in widget.repository.watchTopic(
      widget.topicId!,
      force: force,
    )) {
      if (mounted) {
        setState(() {
          topic = result.dataOrNull ?? topic;
          topicFailed = result.isFailure;
        });
      }
    }
  }

  @override
  void dispose() {
    unawaited(cubit.close());
    unawaited(audio.close());
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => VocabularyRouteScope(
    audio: audio,
    onReturn: _onReturn,
    child: Scaffold(
      backgroundColor: Color.alphaBlend(
        Theme.of(context).colorScheme.primary.withValues(alpha: .025),
        Theme.of(context).colorScheme.surface,
      ),
      appBar: AppBar(
        centerTitle: true,
        // Reserve the same space as Back so long titles stay centered.
        actions: const [SizedBox(width: kToolbarHeight)],
        title: Text(
          (Localizations.localeOf(context).languageCode == 'vi'
                  ? topic?.nameVi
                  : topic?.nameEn) ??
              context.l10n.vocabTitle,
        ),
      ),
      body: VocabularyPagedBody<VocabularyWord>(
        cubit: cubit,
        emptyMessage: context.l10n.vocabEmptyWords,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (topic != null) ...[
              NexLingoSummaryBand(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      topic!.nameEn,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (topic!.vocabularyCount != null)
                      Text(
                        context.l10n.vocabWordCount(topic!.vocabularyCount!),
                      ),
                    if (topic!.masteredCount != null &&
                        (topic!.vocabularyCount ?? 0) > 0) ...[
                      const SizedBox(height: AppSpacing.space2),
                      LinearProgressIndicator(
                        value: (topic!.masteredCount! / topic!.vocabularyCount!)
                            .clamp(0, 1),
                      ),
                      Text(
                        context.l10n.vocabMasteryCount(
                          topic!.masteredCount!,
                          topic!.vocabularyCount!,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space4),
            ],
            if (topicFailed)
              VocabularyNotice(
                message: context.l10n.vocabLoadError,
                error: true,
                onRetry: () => _loadTopic(force: true),
              ),
            VocabularySearchField(
              controller: search,
              onChanged: cubit.search,
              label: context.l10n.vocabSearch,
            ),
            BlocBuilder<
              VocabularyListCubit,
              VocabularyPageState<VocabularyWord>
            >(
              bloc: cubit,
              builder: (context, _) => _LevelFilter(
                selected: cubit.level,
                onSelected: cubit.selectLevel,
              ),
            ),
            Wrap(
              spacing: AppSpacing.space2,
              children: [
                TextButton.icon(
                  onPressed: () => context.push(
                    Uri(
                      path: AppRoutes.vocabularyFlashcards,
                      queryParameters: {
                        if (widget.topicId != null)
                          'topicId': '${widget.topicId}',
                      },
                    ).toString(),
                  ),
                  icon: const Icon(Icons.style_outlined),
                  label: Text(context.l10n.vocabFlashcards),
                ),
                TextButton.icon(
                  onPressed: () => context.push(
                    Uri(
                      path: AppRoutes.vocabularyGames,
                      queryParameters: {
                        if (widget.topicId != null)
                          'topicId': '${widget.topicId}',
                      },
                    ).toString(),
                  ),
                  icon: const Icon(Icons.sports_esports_outlined),
                  label: Text(context.l10n.vocabGames),
                ),
              ],
            ),
            VocabularyAudioFailure(audio: audio),
          ],
        ),
        itemBuilder: (context, word) => VocabularyWordTile(
          word: word,
          audio: audio,
          onTap: () => context.push(AppRoutes.vocabularyDetail(word.id)),
        ),
      ),
    ),
  );
}

final class _LevelFilter extends StatelessWidget {
  const _LevelFilter({required this.selected, required this.onSelected});
  final CefrLevel? selected;
  final ValueChanged<CefrLevel?> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      container: true,
      label: context.l10n.vocabLevelFilter,
      child: SingleChildScrollView(
        key: const Key('vocabLevelFilter'),
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: AppSpacing.space2,
          children: [
            for (final level in [null, ...CefrLevel.values])
              ChoiceChip(
                key: Key('vocabLevel-${level?.backendValue ?? 'all'}'),
                label: Text(level?.backendValue ?? context.l10n.vocabAllLevels),
                selected: selected == level,
                onSelected: (_) => onSelected(level),
                showCheckmark: true,
                checkmarkColor: colors.primary,
                iconTheme: const IconThemeData(size: 16),
                labelStyle: theme.textTheme.labelLarge?.copyWith(
                  color: selected == level
                      ? colors.primary
                      : colors.onSurfaceVariant,
                ),
                backgroundColor: colors.surface,
                selectedColor: Color.alphaBlend(
                  colors.primary.withValues(alpha: .08),
                  colors.surface,
                ),
                side: BorderSide(
                  color: selected == level
                      ? Colors.transparent
                      : colors.outlineVariant.withValues(alpha: .5),
                  width: .5,
                ),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                visualDensity: VisualDensity.standard,
                elevation: 0,
                pressElevation: 0,
                shadowColor: Colors.transparent,
                selectedShadowColor: Colors.transparent,
              ),
          ],
        ),
      ),
    );
  }
}
