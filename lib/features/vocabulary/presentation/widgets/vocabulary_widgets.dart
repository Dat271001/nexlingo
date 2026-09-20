import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_audio_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_list_cubit.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';

String vocabularyStatusLabel(BuildContext context, VocabularyStatus status) =>
    switch (status) {
      VocabularyStatus.newWord => context.l10n.vocabNew,
      VocabularyStatus.learning => context.l10n.vocabLearning,
      VocabularyStatus.reviewing => context.l10n.vocabReviewing,
      VocabularyStatus.mastered => context.l10n.vocabMastered,
      VocabularyStatus.unknown => context.l10n.vocabUnknownStatus,
    };
String vocabularyGameLabel(BuildContext context, MiniGameType type) =>
    switch (type) {
      MiniGameType.listenChoose => context.l10n.vocabListenChoose,
      MiniGameType.wordScramble => context.l10n.vocabWordScramble,
      MiniGameType.fillContext => context.l10n.vocabFillContext,
      MiniGameType.matchingFlash => context.l10n.vocabMatchingFlash,
    };
String vocabularyGameDescription(BuildContext context, MiniGameType type) =>
    switch (type) {
      MiniGameType.listenChoose => context.l10n.vocabListenChooseDescription,
      MiniGameType.wordScramble => context.l10n.vocabWordScrambleDescription,
      MiniGameType.fillContext => context.l10n.vocabFillContextDescription,
      MiniGameType.matchingFlash => context.l10n.vocabMatchingFlashDescription,
    };
IconData vocabularyGameIcon(MiniGameType type) => switch (type) {
  MiniGameType.listenChoose => Icons.headphones_outlined,
  MiniGameType.wordScramble => Icons.abc,
  MiniGameType.fillContext => Icons.short_text,
  MiniGameType.matchingFlash => Icons.compare_arrows,
};

final class VocabularyBody extends StatelessWidget {
  const VocabularyBody({required this.child, this.maxWidth = 760, super.key});
  final Widget child;
  final double maxWidth;
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    ),
  );
}

final class VocabularyNotice extends StatelessWidget {
  const VocabularyNotice({
    required this.message,
    this.onRetry,
    this.error = false,
    super.key,
  });
  final String message;
  final VoidCallback? onRetry;
  final bool error;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.space5),
    child: Column(
      children: [
        Icon(
          error ? Icons.cloud_off_outlined : Icons.menu_book_outlined,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: AppSpacing.space3),
        Text(message, textAlign: TextAlign.center),
        if (onRetry != null)
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(context.l10n.vocabRetry),
          ),
      ],
    ),
  );
}

final class VocabularyImage extends StatelessWidget {
  const VocabularyImage({this.url, this.aspectRatio = 16 / 9, super.key});
  final String? url;
  final double aspectRatio;
  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: const Center(child: Icon(Icons.image_outlined)),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.small),
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: url == null
            ? fallback
            : Image.network(
                url!,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                cacheWidth: aspectRatio == 1 ? 160 : 1024,
                errorBuilder: (_, _, _) => fallback,
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : fallback,
              ),
      ),
    );
  }
}

final class VocabularyAudioButton extends StatelessWidget {
  const VocabularyAudioButton({
    required this.audio,
    required this.actionKey,
    required this.label,
    this.showLabel = false,
    this.url,
    super.key,
  });
  final VocabularyAudioCubit audio;
  final String actionKey, label;
  final bool showLabel;
  final String? url;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<VocabularyAudioCubit, VocabularyAudioState>(
        bloc: audio,
        builder: (context, state) {
          final active = state.activeKey == actionKey;
          final loading =
              active && state.status == VocabularyAudioStatus.loading;
          final icon = loading
              ? const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  active && state.status == VocabularyAudioStatus.playing
                      ? Icons.stop_circle_outlined
                      : Icons.volume_up_outlined,
                );
          if (showLabel) {
            return TextButton.icon(
              key: Key(actionKey),
              onPressed: url == null ? null : () => audio.play(actionKey, url),
              icon: icon,
              label: Text(label),
            );
          }
          return IconButton(
            key: Key(actionKey),
            tooltip: url == null
                ? context.l10n.vocabAudioUnavailable
                : active
                ? context.l10n.vocabStopAudio
                : label,
            onPressed: url == null ? null : () => audio.play(actionKey, url),
            icon: icon,
          );
        },
      );
}

final class VocabularyAudioFailure extends StatelessWidget {
  const VocabularyAudioFailure({required this.audio, super.key});
  final VocabularyAudioCubit audio;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<VocabularyAudioCubit, VocabularyAudioState>(
        bloc: audio,
        builder: (context, state) =>
            state.status == VocabularyAudioStatus.failure
            ? Semantics(
                liveRegion: true,
                child: Text(
                  context.l10n.vocabAudioError,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              )
            : const SizedBox.shrink(),
      );
}

final class VocabularyWordTile extends StatelessWidget {
  const VocabularyWordTile({
    required this.word,
    required this.onTap,
    required this.audio,
    super.key,
  });
  final VocabularyWord word;
  final VoidCallback onTap;
  final VocabularyAudioCubit audio;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.space3),
    child: Material(
      color: Theme.of(context).colorScheme.surface,
      child: InkWell(
        key: Key('vocabWord-${word.id}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: AppSpacing.space12,
                child: VocabularyImage(url: word.imageUrl, aspectRatio: 1),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      word.word,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (word.ipaTranscription != null)
                      Text(word.ipaTranscription!),
                    if (word.definitionVi != null) Text(word.definitionVi!),
                    Wrap(
                      spacing: AppSpacing.space2,
                      children: [
                        if (word.cefrLevel != null)
                          Text(
                            word.cefrLevel!,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        if (word.progress != null)
                          Text(
                            vocabularyStatusLabel(
                              context,
                              word.progress!.status,
                            ),
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              VocabularyAudioButton(
                audio: audio,
                actionKey: 'vocabAudio-${word.id}',
                label: context.l10n.vocabPlayWord(word.word),
                url: word.audioUsUrl ?? word.audioUkUrl,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

final class VocabularyTopicTile extends StatelessWidget {
  const VocabularyTopicTile({
    required this.topic,
    required this.onTap,
    super.key,
  });
  final VocabularyTopic topic;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final vi = Localizations.localeOf(context).languageCode == 'vi';
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        key: Key('vocabTopic-${topic.id}'),
        borderRadius: BorderRadius.circular(AppRadius.small),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: AppSpacing.space10,
                child: VocabularyImage(url: topic.iconUrl, aspectRatio: 1),
              ),
              const SizedBox(height: AppSpacing.space3),
              Text(
                vi ? topic.nameVi : topic.nameEn,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                vi ? topic.nameEn : topic.nameVi,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (topic.vocabularyCount != null) ...[
                const SizedBox(height: AppSpacing.space3),
                Text(context.l10n.vocabWordCount(topic.vocabularyCount!)),
                if (topic.masteredCount != null &&
                    topic.vocabularyCount! > 0) ...[
                  const SizedBox(height: AppSpacing.space2),
                  LinearProgressIndicator(
                    value: (topic.masteredCount! / topic.vocabularyCount!)
                        .clamp(0, 1),
                  ),
                  Text(
                    context.l10n.vocabMasteryCount(
                      topic.masteredCount!,
                      topic.vocabularyCount!,
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

final class VocabularyPagedBody<T> extends StatelessWidget {
  const VocabularyPagedBody({
    required this.cubit,
    required this.itemBuilder,
    required this.emptyMessage,
    this.header,
    super.key,
  });
  final VocabularyPagedCubit<T> cubit;
  final Widget Function(BuildContext, T) itemBuilder;
  final Widget? header;
  final String emptyMessage;
  @override
  Widget build(BuildContext context) => VocabularyBody(
    child: BlocBuilder<VocabularyPagedCubit<T>, VocabularyPageState<T>>(
      bloc: cubit,
      builder: (context, state) => RefreshIndicator(
        onRefresh: cubit.refresh,
        child: ListView.builder(
          key: const PageStorageKey('vocabularyPagedList'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: ContentConstraints.pagePadding(
            MediaQuery.sizeOf(context).width,
          ),
          itemCount: state.items.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?header,
                  if (state.loading) const LinearProgressIndicator(),
                  if (state.failure != null)
                    VocabularyNotice(
                      message: context.l10n.vocabLoadError,
                      error: true,
                      onRetry: cubit.refresh,
                    ),
                ],
              );
            }
            if (index <= state.items.length) {
              return itemBuilder(context, state.items[index - 1]);
            }
            if (state.loadingMore) return const AppLoadingIndicator();
            if (state.moreFailure != null) {
              return VocabularyNotice(
                message: context.l10n.vocabLoadError,
                error: true,
                onRetry: cubit.loadMore,
              );
            }
            if (state.hasMore) {
              return TextButton.icon(
                onPressed: cubit.loadMore,
                icon: const Icon(Icons.expand_more),
                label: Text(context.l10n.vocabLoadMore),
              );
            }
            if (!state.loading &&
                state.failure == null &&
                state.items.isEmpty) {
              return VocabularyNotice(message: emptyMessage);
            }
            return const SizedBox(height: AppSpacing.space6);
          },
        ),
      ),
    ),
  );
}

final class VocabularySearchField extends StatelessWidget {
  const VocabularySearchField({
    required this.controller,
    required this.onChanged,
    required this.label,
    super.key,
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.space4),
    child: TextField(
      key: const Key('vocabSearch'),
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          tooltip: context.l10n.vocabClearSearch,
          onPressed: () {
            controller.clear();
            onChanged('');
          },
          icon: const Icon(Icons.close),
        ),
      ),
    ),
  );
}
