import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/audio_playback_repository.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_audio_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_detail_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_revision.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';

import '../../domain/repositories/review_repository.dart';
import '../widgets/review_word_history.dart';

final class VocabularyDetailPage extends StatefulWidget {
  const VocabularyDetailPage({
    required this.repository,
    required this.playbackRepository,
    required this.wordId,
    this.reviewRepository,
    super.key,
  });
  final VocabularyRepository repository;
  final AudioPlaybackRepository playbackRepository;
  final int wordId;
  final ReviewRepository? reviewRepository;
  @override
  State<VocabularyDetailPage> createState() => _VocabularyDetailPageState();
}

final class _VocabularyDetailPageState extends State<VocabularyDetailPage> {
  bool _openingKnown = false;
  Future<void> _known() async {
    if (_openingKnown) return;
    setState(() => _openingKnown = true);
    try {
      await context.push(
        '${AppRoutes.vocabularyReview}?wordId=${widget.wordId}',
      );
    } finally {
      if (mounted) {
        setState(() => _openingKnown = false);
        _onReturn();
      }
    }
  }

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
      unawaited(cubit.load(force: true));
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
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: nexLingoAppBar(
        context,
        title: Text(context.l10n.vocabDetailTitle),
      ),
      body: VocabularyBody(
        child: BlocBuilder<VocabularyDetailCubit, VocabularyDetailState>(
          bloc: cubit,
          builder: (context, state) => NexLingoRefreshIndicator(
            onRefresh: () => cubit.load(force: true),
            child: ListView(
              key: PageStorageKey('vocabDetail-${widget.wordId}'),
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
                  _DetailSummary(word: word, audio: audio),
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
                  if (widget.reviewRepository != null &&
                      (word.progress == null ||
                          word.progress?.status == VocabularyStatus.newWord))
                    TextButton.icon(
                      key: const Key('review-known-word'),
                      onPressed: _openingKnown ? null : _known,
                      icon: const Icon(Icons.task_alt),
                      label: Text(context.l10n.reviewV2Known),
                    ),
                  if (widget.reviewRepository != null)
                    ReviewWordHistoryView(
                      key: ValueKey((word.id, revision)),
                      repository: widget.reviewRepository!,
                      wordId: word.id,
                    ),
                  _DetailContext(key: ValueKey(word.id), word: word),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Color _contextSurface(BuildContext context) =>
    Theme.of(context).colorScheme.surfaceContainerLow;

final class _DetailSummary extends StatelessWidget {
  const _DetailSummary({required this.word, required this.audio});
  final VocabularyWord word;
  final VocabularyAudioCubit audio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: VocabularyImage(
            url: word.imageUrl,
            radius: AppRadius.xLarge,
            placeholderColor: theme.colorScheme.surfaceContainer,
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        Semantics(
          header: true,
          child: Text(word.word, style: theme.textTheme.headlineSmall),
        ),
        if (word.ipaTranscription != null) ...[
          const SizedBox(height: AppSpacing.space1),
          Text(
            word.ipaTranscription!,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        VocabularyWordTypes(partsOfSpeech: word.partsOfSpeech),
        if (word.cefrLevel != null || word.progress != null) ...[
          const SizedBox(height: AppSpacing.space3),
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space2,
            children: [
              if (word.cefrLevel != null)
                _DetailBadge(label: word.cefrLevel!, primary: true),
              if (word.progress != null)
                _DetailBadge(
                  label: vocabularyStatusLabel(context, word.progress!.status),
                ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.space3),
        Text(
          word.definitionVi ?? context.l10n.vocabNoDefinition,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.space2),
        Wrap(
          spacing: AppSpacing.space2,
          runSpacing: AppSpacing.space1,
          children: [
            for (final (region, label, url, key) in [
              (
                'US',
                context.l10n.vocabAudioUs,
                word.audioUsUrl,
                'vocabDetailUs',
              ),
              (
                'UK',
                context.l10n.vocabAudioUk,
                word.audioUkUrl,
                'vocabDetailUk',
              ),
            ])
              Tooltip(
                message: url == null
                    ? context.l10n.vocabAudioUnavailable
                    : label,
                child: Semantics(
                  label: label,
                  child: VocabularyAudioButton(
                    audio: audio,
                    actionKey: key,
                    showLabel: true,
                    label: region,
                    url: url,
                  ),
                ),
              ),
          ],
        ),
        VocabularyAudioFailure(audio: audio),
      ],
    );
  }
}

final class _DetailBadge extends StatelessWidget {
  const _DetailBadge({required this.label, this.primary = false});
  final String label;
  final bool primary;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: primary
            ? Color.alphaBlend(
                colors.primary.withValues(alpha: .08),
                colors.surface,
              )
            : _contextSurface(context),
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space3,
          vertical: AppSpacing.space1,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: primary ? colors.primary : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

// Detail owns its section surfaces; flashcard context below stays unframed.
final class _DetailContext extends StatelessWidget {
  const _DetailContext({required this.word, super.key});
  final VocabularyWord word;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.space5,
    children: [
      if (word.exampleSentences.isNotEmpty)
        _DetailSection(
          icon: Icons.format_quote_rounded,
          title: context.l10n.vocabExamples,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.space3,
            children: [
              for (final example in word.exampleSentences)
                _TranslatedText(
                  text: example.sentence,
                  translation: example.translationVi,
                ),
            ],
          ),
        ),
      if (word.collocations.isNotEmpty)
        _DetailSection(
          icon: Icons.link_rounded,
          title: context.l10n.vocabCollocations,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.space3,
            children: [
              for (final phrase in word.collocations)
                _TranslatedText(
                  text: phrase.phrase,
                  translation: phrase.meaningVi,
                ),
            ],
          ),
        ),
      if (word.nuanceNote != null)
        _DetailSection(
          icon: Icons.lightbulb_outline_rounded,
          title: context.l10n.vocabNuance,
          expansionKey: PageStorageKey('vocabDetailNotes-${word.id}'),
          child: Text(word.nuanceNote!),
        ),
      if (word.dialogue.isNotEmpty)
        _DetailSection(
          icon: Icons.forum_outlined,
          title: context.l10n.vocabDialogue,
          expansionKey: PageStorageKey('vocabDetailDialogue-${word.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.space4,
            children: [
              for (final line in word.dialogue)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (line.speaker case final speaker?) ...[
                      Tooltip(
                        message: speaker,
                        child: Container(
                          width: 32,
                          height: 32,
                          padding: const EdgeInsets.all(AppSpacing.space1),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Theme.of(context).colorScheme.surface,
                          ),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                speaker,
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space3),
                    ],
                    Expanded(
                      child: _TranslatedText(
                        text: line.text,
                        translation: line.translationVi,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
    ],
  );
}

final class _TranslatedText extends StatelessWidget {
  const _TranslatedText({required this.text, this.translation});
  final String text;
  final String? translation;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(text, style: Theme.of(context).textTheme.titleSmall),
      if (translation != null) ...[
        const SizedBox(height: AppSpacing.space1),
        Text(
          translation!,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ],
  );
}

final class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.icon,
    required this.title,
    required this.child,
    this.expansionKey,
  });
  final IconData icon;
  final String title;
  final Widget child;
  final PageStorageKey<String>? expansionKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.xLarge),
    );
    final heading = Semantics(
      header: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Icon(icon, size: 20, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: AppSpacing.space2),
          Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
        ],
      ),
    );
    return Material(
      color: _contextSurface(context),
      shape: shape,
      child: expansionKey != null
          ? Theme(
              data: theme.copyWith(
                splashFactory: NoSplash.splashFactory,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
              ),
              child: ExpansionTile(
                key: expansionKey,
                maintainState: true,
                shape: shape,
                collapsedShape: shape,
                minTileHeight: 48,
                tilePadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space4,
                  vertical: AppSpacing.space2,
                ),
                childrenPadding: const EdgeInsets.fromLTRB(
                  AppSpacing.space4,
                  0,
                  AppSpacing.space4,
                  AppSpacing.space4,
                ),
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                title: heading,
                children: [child],
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  heading,
                  const SizedBox(height: AppSpacing.space3),
                  child,
                ],
              ),
            ),
    );
  }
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
