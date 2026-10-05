import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/core/responsive/responsive_builder.dart';
import 'package:nexlingo/design_system/foundations/app_color_scheme.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_enums.dart';
import 'package:nexlingo/features/pronunciation/domain/entities/ipa_phoneme.dart';
import 'package:nexlingo/features/pronunciation/domain/repositories/pronunciation_learning_repository.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/ipa_library_cubit.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/ipa_phoneme_card.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

final class IpaLibraryScreen extends StatelessWidget {
  const IpaLibraryScreen({this.repository, super.key});

  final PronunciationLearningRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<IpaLibraryCubit>(
      create: (_) => IpaLibraryCubit(
        repository: repository ?? getIt<PronunciationLearningRepository>(),
      )..load(),
      child: const _IpaLibraryView(),
    );
  }
}

final class _IpaLibraryView extends StatelessWidget {
  const _IpaLibraryView();

  @override
  Widget build(BuildContext context) {
    final colors =
        Theme.of(context).extension<AppColorScheme>() ?? AppColorScheme.light();
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: nexLingoAppBar(context, title: Text(l10n.ipaLibraryTitle)),
      body: SafeArea(
        top: false,
        child: BlocBuilder<IpaLibraryCubit, IpaLibraryState>(
          builder: (context, state) => _IpaLibraryContent(state: state),
        ),
      ),
    );
  }
}

final class _IpaLibraryContent extends StatelessWidget {
  const _IpaLibraryContent({required this.state});

  final IpaLibraryState state;

  @override
  Widget build(BuildContext context) {
    final groups = _groupPhonemes(context, state.phonemes);

    return ResponsiveBuilder(
      builder: (context, info) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ContentConstraints.pageMaxWidth,
            ),
            child: Padding(
              padding: ContentConstraints.pagePadding(info.width),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns =
                      ((constraints.maxWidth + AppSpacing.space3) /
                              (info.textScaler.scale(128) + AppSpacing.space3))
                          .floor()
                          .clamp(1, 4)
                          .toInt();
                  final tileWidth =
                      (constraints.maxWidth -
                          AppSpacing.space3 * (columns - 1)) /
                      columns;
                  final tileHeight = IpaPhonemeCard.compactHeight(
                    context,
                    phonemes: state.phonemes,
                    width: tileWidth,
                  );
                  return CustomScrollView(
                    key: const Key('ipaLibraryScreen'),
                    slivers: <Widget>[
                      SliverToBoxAdapter(
                        child: _IpaLibraryFilters(state: state),
                      ),
                      const SliverToBoxAdapter(
                        child: SizedBox(height: AppSpacing.space4),
                      ),
                      if (state.status == IpaLibraryStatus.initial ||
                          state.status == IpaLibraryStatus.loading)
                        SliverToBoxAdapter(
                          child: NexLingoSkeleton(
                            key: const Key('ipaLibraryLoading'),
                            label: context.l10n.ipaLibraryTitle,
                          ),
                        )
                      else if (state.status == IpaLibraryStatus.failure)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: KeyedSubtree(
                            key: const Key('ipaLibraryFailure'),
                            child: AppErrorState(
                              title: context.l10n.ipaLibraryErrorTitle,
                              message:
                                  state.failure?.message ??
                                  context.l10n.errorUnexpected,
                              onRetry: context.read<IpaLibraryCubit>().retry,
                              retryLabel: context.l10n.tryAgain,
                              retryButtonKey: const Key(
                                'ipaLibraryRetryButton',
                              ),
                            ),
                          ),
                        )
                      else if (state.phonemes.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: KeyedSubtree(
                            key: const Key('ipaLibraryEmpty'),
                            child: AppEmptyState(
                              icon: Icons.library_books_outlined,
                              title: context.l10n.ipaLibraryEmptyTitle,
                              message: context.l10n.ipaLibraryEmptyMessage,
                            ),
                          ),
                        )
                      else
                        for (final group in groups) ...<Widget>[
                          SliverToBoxAdapter(
                            child: _IpaLibraryGroupHeader(group),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.only(
                              top: AppSpacing.space3,
                              bottom: AppSpacing.space5,
                            ),
                            sliver: SliverGrid(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    crossAxisSpacing: AppSpacing.space3,
                                    mainAxisSpacing: AppSpacing.space3,
                                    mainAxisExtent: tileHeight,
                                  ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) => _phonemeCard(
                                  context,
                                  group.phonemes[index],
                                ),
                                childCount: group.phonemes.length,
                              ),
                            ),
                          ),
                        ],
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

final class _IpaLibraryFilters extends StatelessWidget {
  const _IpaLibraryFilters({required this.state});

  final IpaLibraryState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<IpaLibraryCubit>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final filters = <({String keySuffix, String label, String? backendValue})>[
      (
        keySuffix: 'all',
        label: context.l10n.ipaLibraryFilterAll,
        backendValue: null,
      ),
      (
        keySuffix: 'vowelMono',
        label: context.l10n.ipaLibraryFilterVowelMono,
        backendValue: 'VOWEL_MONO',
      ),
      (
        keySuffix: 'vowelDiph',
        label: context.l10n.ipaLibraryFilterVowelDiph,
        backendValue: 'VOWEL_DIPH',
      ),
      (
        keySuffix: 'consonant',
        label: context.l10n.ipaLibraryFilterConsonant,
        backendValue: 'CONSONANT',
      ),
      (
        keySuffix: 'special',
        label: context.l10n.ipaLibraryFilterSpecial,
        backendValue: 'SPECIAL',
      ),
    ];

    return SingleChildScrollView(
      key: const PageStorageKey('ipaLibraryFilters'),
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: AppSpacing.space2,
        children: <Widget>[
          for (final filter in filters)
            ChoiceChip(
              key: Key('ipaLibraryFilter-${filter.keySuffix}'),
              label: Text(filter.label),
              selected: state.selectedType?.backendValue == filter.backendValue,
              showCheckmark: true,
              checkmarkColor: colors.primary,
              labelStyle: theme.textTheme.labelLarge?.copyWith(
                color: state.selectedType?.backendValue == filter.backendValue
                    ? colors.primary
                    : colors.onSurfaceVariant,
              ),
              onSelected: (_) {
                cubit.selectType(
                  filter.backendValue == null
                      ? null
                      : IpaPhonemeTypeValue.fromRaw(filter.backendValue),
                );
              },
            ),
          FilterChip(
            key: const Key('ipaLibraryFilter-commonErrors'),
            label: Text(context.l10n.ipaLibraryFilterCommonErrors),
            selected: state.commonErrorsOnly,
            showCheckmark: true,
            checkmarkColor: colors.primary,
            labelStyle: theme.textTheme.labelLarge?.copyWith(
              color: state.commonErrorsOnly
                  ? colors.primary
                  : colors.onSurfaceVariant,
            ),
            onSelected: (_) => cubit.toggleCommonErrorsOnly(),
          ),
        ],
      ),
    );
  }
}

final class _IpaLibraryGroupHeader extends StatelessWidget {
  const _IpaLibraryGroupHeader(this.group);

  final _IpaPhonemeGroup group;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColorScheme>() ?? AppColorScheme.light();

    return Text(
      group.label,
      key: Key('ipaLibraryGroup-${group.keySuffix}'),
      style: theme.textTheme.titleMedium?.copyWith(
        color: colors.title,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

final class _IpaPhonemeGroup {
  const _IpaPhonemeGroup({
    required this.keySuffix,
    required this.label,
    required this.phonemes,
  });

  final String keySuffix;
  final String label;
  final List<IpaPhoneme> phonemes;
}

List<_IpaPhonemeGroup> _groupPhonemes(
  BuildContext context,
  List<IpaPhoneme> phonemes,
) {
  final knownGroups = <String, List<IpaPhoneme>>{
    'VOWEL_MONO': <IpaPhoneme>[],
    'VOWEL_DIPH': <IpaPhoneme>[],
    'CONSONANT': <IpaPhoneme>[],
    'SPECIAL': <IpaPhoneme>[],
  };
  final otherGroup = <IpaPhoneme>[];

  for (final phoneme in phonemes) {
    final backendValue = phoneme.type.backendValue;
    final group = knownGroups[backendValue];
    if (group == null) {
      otherGroup.add(phoneme);
    } else {
      group.add(phoneme);
    }
  }

  final groups = <_IpaPhonemeGroup>[];
  for (final entry in knownGroups.entries) {
    if (entry.value.isEmpty) {
      continue;
    }
    groups.add(
      _IpaPhonemeGroup(
        keySuffix: entry.key,
        label: _labelForKnownType(context, entry.key),
        phonemes: entry.value,
      ),
    );
  }
  if (otherGroup.isNotEmpty) {
    groups.add(
      _IpaPhonemeGroup(
        keySuffix: 'other',
        label: context.l10n.ipaLibraryTypeOther,
        phonemes: otherGroup,
      ),
    );
  }
  return groups;
}

String _labelForKnownType(BuildContext context, String backendValue) {
  return switch (backendValue) {
    'VOWEL_MONO' => context.l10n.ipaLibraryFilterVowelMono,
    'VOWEL_DIPH' => context.l10n.ipaLibraryFilterVowelDiph,
    'CONSONANT' => context.l10n.ipaLibraryFilterConsonant,
    'SPECIAL' => context.l10n.ipaLibraryFilterSpecial,
    _ => context.l10n.ipaLibraryTypeOther,
  };
}

Widget _phonemeCard(BuildContext context, IpaPhoneme phoneme) => IpaPhonemeCard(
  key: Key('ipaPhonemeCard-${phoneme.id}'),
  phoneme: phoneme,
  compact: true,
  onTap: () => context.push(AppRoutes.pronunciationIpaDetail(phoneme.id)),
);
