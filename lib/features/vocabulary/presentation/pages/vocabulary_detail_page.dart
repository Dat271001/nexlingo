import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_audio_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_detail_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/widgets/nexlingo_surfaces.dart';

final class VocabularyDetailPage extends StatefulWidget {
  const VocabularyDetailPage({
    required this.repository,
    required this.playbackRepository,
    required this.wordId,
    super.key,
  });
  final VocabularyRepository repository;
  final AudioPlaybackRepository playbackRepository;
  final int wordId;
  @override
  State<VocabularyDetailPage> createState() => _VocabularyDetailPageState();
}

final class _VocabularyDetailPageState extends State<VocabularyDetailPage> {
  late final cubit = VocabularyDetailCubit(
    repository: widget.repository,
    wordId: widget.wordId,
  )..load();
  late final audio = VocabularyAudioCubit(
    playbackRepository: widget.playbackRepository,
  );
  int revision = VocabularyRevision.shared.state;
  void _onReturn() {
    if (revision != VocabularyRevision.shared.state) {
      revision = VocabularyRevision.shared.state;
      unawaited(cubit.load());
    }
  }

  @override
  void dispose() {
    unawaited(cubit.close());
    unawaited(audio.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => VocabularyRouteScope(
    audio: audio,
    onReturn: _onReturn,
    child: Scaffold(
      appBar: AppBar(title: Text(context.l10n.vocabTitle)),
      body: VocabularyBody(
        child: BlocBuilder<VocabularyDetailCubit, VocabularyDetailState>(
          bloc: cubit,
          builder: (context, state) => RefreshIndicator(
            onRefresh: () => cubit.load(force: true),
            child: ListView(
              padding: ContentConstraints.pagePadding(
                MediaQuery.sizeOf(context).width,
              ),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (state.loading) const LinearProgressIndicator(),
                if (state.failure != null)
                  VocabularyNotice(
                    message: context.l10n.vocabLoadError,
                    error: true,
                    onRetry: () => cubit.load(force: true),
                  ),
                if (state.word case final word?) ...[
                  NexLingoSummaryBand(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        VocabularyImage(url: word.imageUrl),
                        const SizedBox(height: AppSpacing.space5),
                        Semantics(
                          header: true,
                          child: Text(
                            word.word,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                        if (word.ipaTranscription != null)
                          Text(word.ipaTranscription!),
                        Wrap(
                          spacing: AppSpacing.space3,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (word.cefrLevel != null) Text(word.cefrLevel!),
                            if (word.progress != null)
                              Text(
                                vocabularyStatusLabel(
                                  context,
                                  word.progress!.status,
                                ),
                              ),
                            VocabularyAudioButton(
                              audio: audio,
                              actionKey: 'vocabDetailUs',
                              showLabel: true,
                              label: context.l10n.vocabAudioUs,
                              url: word.audioUsUrl,
                            ),
                            VocabularyAudioButton(
                              audio: audio,
                              actionKey: 'vocabDetailUk',
                              showLabel: true,
                              label: context.l10n.vocabAudioUk,
                              url: word.audioUkUrl,
                            ),
                          ],
                        ),
                        VocabularyAudioFailure(audio: audio),
                        const SizedBox(height: AppSpacing.space4),
                        Text(
                          word.definitionVi ?? context.l10n.vocabNoDefinition,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space5),
                  FilledButton.icon(
                    key: const Key('vocabPracticeWord'),
                    onPressed: () => context.push(
                      '${AppRoutes.vocabularyFlashcards}?wordId=${word.id}',
                    ),
                    icon: const Icon(Icons.style_outlined),
                    label: Text(context.l10n.vocabPracticeWord),
                  ),
                  const SizedBox(height: AppSpacing.space6),
                  VocabularyContextContent(word: word),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

final class VocabularyContextContent extends StatelessWidget {
  const VocabularyContextContent({required this.word, super.key});
  final VocabularyWord word;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (word.exampleSentences.isNotEmpty) ...[
        _heading(context, context.l10n.vocabExamples),
        for (final example in word.exampleSentences)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(example.sentence),
                if (example.translationVi != null)
                  Text(
                    example.translationVi!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
      ],
      if (word.collocations.isNotEmpty) ...[
        _heading(context, context.l10n.vocabCollocations),
        for (final item in word.collocations)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(item.phrase),
            subtitle: item.meaningVi == null ? null : Text(item.meaningVi!),
          ),
      ],
      if (word.nuanceNote != null)
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(context.l10n.vocabNuance),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space4),
              child: Text(word.nuanceNote!),
            ),
          ],
        ),
      if (word.dialogue.isNotEmpty)
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(context.l10n.vocabDialogue),
          children: [
            for (final line in word.dialogue)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${line.speaker == null ? '' : '${line.speaker}: '}${line.text}',
                ),
                subtitle: line.translationVi == null
                    ? null
                    : Text(line.translationVi!),
              ),
          ],
        ),
    ],
  );
  Widget _heading(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
    child: Semantics(
      header: true,
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}
