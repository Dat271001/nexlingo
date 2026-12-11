import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme_extensions.dart';
import 'package:nexlingo/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_audio_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_list_cubit.dart';
import 'package:nexlingo/shared/notifications/app_error_feedback.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';
import 'package:nexlingo/shared/widgets/app_network_image.dart';
import 'package:nexlingo/shared/widgets/learning_artwork.dart';
import 'package:nexlingo/shared/widgets/nexlingo_notice.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

String vocabularyStatusLabel(BuildContext context, VocabularyStatus status) =>
    switch (status) {
      VocabularyStatus.newWord => context.l10n.vocabNew,
      VocabularyStatus.learning => context.l10n.vocabLearning,
      VocabularyStatus.reviewing => context.l10n.vocabReviewing,
      VocabularyStatus.mastered => context.l10n.vocabMastered,
      VocabularyStatus.proficient => context.l10n.vocabProficient,
      VocabularyStatus.unknown => context.l10n.vocabMastered,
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
  Widget build(BuildContext context) => error
      ? AppErrorFeedback(
          message: message,
          child: onRetry == null
              ? const SizedBox.shrink()
              : TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: Text(context.l10n.vocabRetry),
                ),
        )
      : Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
          child: NexLingoNotice(
            message: message,
            action: onRetry == null
                ? null
                : TextButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: Text(context.l10n.vocabRetry),
                  ),
          ),
        );
}

final class VocabularyImage extends StatelessWidget {
  const VocabularyImage({
    this.url,
    this.aspectRatio = 16 / 9,
    this.radius = AppRadius.small,
    this.placeholderColor,
    super.key,
  });
  final String? url;
  final double aspectRatio;
  final double radius;
  final Color? placeholderColor;
  @override
  Widget build(BuildContext context) {
    final fallback = placeholderColor == null
        ? null
        : ColoredBox(
            color: placeholderColor!,
            child: const Center(child: Icon(Icons.image_outlined)),
          );
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: AppNetworkImage(
        url: url,
        borderRadius: BorderRadius.circular(radius),
        placeholder: fallback,
        errorWidget: fallback,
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
    this.tonal = false,
    this.url,
    super.key,
  });
  final VocabularyAudioCubit audio;
  final String actionKey, label;
  final bool showLabel;
  final bool tonal;
  final String? url;
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<VocabularyAudioCubit, VocabularyAudioState>(
    bloc: audio,
    builder: (context, state) {
      final active = state.activeKey == actionKey;
      final loading = active && state.status == VocabularyAudioStatus.loading;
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
        style: tonal
            ? IconButton.styleFrom(
                minimumSize: const Size.square(48),
                backgroundColor: Color.alphaBlend(
                  Theme.of(context).colorScheme.primary.withValues(alpha: .08),
                  Theme.of(context).colorScheme.surface,
                ),
                foregroundColor: Theme.of(context).colorScheme.primary,
                disabledBackgroundColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerLow,
                shape: const CircleBorder(),
              )
            : null,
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
            ? AppErrorFeedback(message: context.l10n.vocabAudioError)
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AppRadius.large);
    final title = VocabularyWordTitle(word: word.word);
    final metadata = _WordMetadata(word: word);
    final sound = VocabularyAudioButton(
      audio: audio,
      actionKey: 'vocabAudio-${word.id}',
      label: context.l10n.vocabPlayWord(word.word),
      url: word.audioUsUrl ?? word.audioUkUrl,
      tonal: false,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space3),
      child: Material(
        color: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        child: InkWell(
          key: Key('vocabWord-${word.id}'),
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space3),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact =
                    constraints.maxWidth < 280 ||
                    MediaQuery.textScalerOf(context).scale(16) > 20.8;
                final image = ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: compact ? 56 : 76,
                    child: VocabularyImage(
                      url: word.imageUrl,
                      aspectRatio: 1,
                      radius: AppRadius.large,
                    ),
                  ),
                );
                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          image,
                          const SizedBox(width: AppSpacing.space3),
                          Expanded(child: title),
                          const SizedBox(width: AppSpacing.space2),
                          sound,
                        ],
                      ),
                      const SizedBox(height: AppSpacing.space2),
                      metadata,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    image,
                    const SizedBox(width: AppSpacing.space3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          title,
                          const SizedBox(height: AppSpacing.space1),
                          metadata,
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    sound,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

final class VocabularyWordTitle extends StatelessWidget {
  const VocabularyWordTitle({required this.word, super.key});
  final String word;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final style = DefaultTextStyle.of(context).style.merge(
        Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      );
      final painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textScaler: MediaQuery.textScalerOf(context),
        textDirection: Directionality.of(context),
      )..layout();
      final width = painter.minIntrinsicWidth;
      painter.dispose();
      final text = Text(word, style: style);
      if (width <= constraints.maxWidth) return text;
      // Preserve the spelling of an unbreakable word, as shared feature titles do.
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: SizedBox(width: width, child: text),
      );
    },
  );
}

final class _WordMetadata extends StatelessWidget {
  const _WordMetadata({required this.word});
  final VocabularyWord word;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = word.progress?.status;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (word.ipaTranscription != null)
          Text(word.ipaTranscription!, style: theme.textTheme.bodyMedium),
        VocabularyWordTypes(partsOfSpeech: word.partsOfSpeech),
        if (word.definitionVi != null)
          Text(word.definitionVi!, style: theme.textTheme.bodyMedium),
        if (word.cefrLevel != null || status != null) ...[
          const SizedBox(height: AppSpacing.space2),
          Wrap(
            spacing: AppSpacing.space2,
            runSpacing: AppSpacing.space1,
            children: [
              if (word.cefrLevel != null)
                _WordBadge(
                  label: word.cefrLevel!,
                  color: theme.colorScheme.primary,
                ),
              if (status != null)
                VocabularyStatusBadge(
                  key: Key('vocabStatus-${word.id}'),
                  status: status,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

final class VocabularyStatusBadge extends StatelessWidget {
  const VocabularyStatusBadge({required this.status, super.key});
  final VocabularyStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (status) {
      VocabularyStatus.learning => context.appColors.warning,
      VocabularyStatus.reviewing ||
      VocabularyStatus.proficient ||
      VocabularyStatus.unknown ||
      VocabularyStatus.mastered => theme.colorScheme.secondary,
      _ => theme.colorScheme.onSurfaceVariant,
    };
    return _WordBadge(
      label: vocabularyStatusLabel(context, status),
      color: color,
      background: status == VocabularyStatus.learning
          ? context.appColors.warningSurface
          : null,
      icon: switch (status) {
        VocabularyStatus.learning => Icons.menu_book_outlined,
        VocabularyStatus.reviewing => Icons.bar_chart_rounded,
        VocabularyStatus.mastered => Icons.check_circle_outline_rounded,
        VocabularyStatus.proficient => Icons.verified_outlined,
        VocabularyStatus.newWord => Icons.fiber_new_outlined,
        VocabularyStatus.unknown => Icons.check_circle_outline_rounded,
      },
    );
  }
}

final class _WordBadge extends StatelessWidget {
  const _WordBadge({
    required this.label,
    required this.color,
    this.background,
    this.icon,
  });
  final String label;
  final Color color;
  final Color? background;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color:
          background ??
          Color.alphaBlend(
            color.withValues(alpha: .09),
            Theme.of(context).colorScheme.surface,
          ),
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space2,
        vertical: AppSpacing.space1,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            ExcludeSemantics(child: Icon(icon, size: 16, color: color)),
            const SizedBox(width: AppSpacing.space1),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: color),
            ),
          ),
        ],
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
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('vocabTopic-${topic.id}'),
        borderRadius: BorderRadius.circular(AppRadius.small),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1.8,
              child: AppNetworkImage(
                url: topic.iconUrl,
                errorWidget: ColoredBox(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  child: const Center(
                    child: LearningArt(LearningArtwork.flashcards, size: 112),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          vi ? topic.nameVi : topic.nameEn,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space1),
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
          ],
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
      builder: (context, state) => NexLingoRefreshIndicator(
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
                  if (state.loading && state.items.isEmpty)
                    const NexLingoSkeleton()
                  else if (state.loading)
                    const LinearProgressIndicator(),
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

/// Localized in backend order, with the primary type first.
final class VocabularyWordTypes extends StatelessWidget {
  const VocabularyWordTypes({
    required this.partsOfSpeech,
    this.textAlign,
    super.key,
  });
  final List<String> partsOfSpeech;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final labels = partsOfSpeech
        .map(context.l10n.vocabPartOfSpeech)
        .where((label) => label.isNotEmpty)
        .toList();
    if (labels.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Text(
      labels.join(' · '),
      textAlign: textAlign,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
