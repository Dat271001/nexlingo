import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/app/di/injection.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_detail_bloc.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_detail_event.dart';
import 'package:nexlingo/features/pronunciation/presentation/bloc/pronunciation_detail_state.dart';
import 'package:nexlingo/features/pronunciation/presentation/widgets/attempt_detail_card.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/app_error_state.dart';
import 'package:nexlingo/shared/widgets/app_loading_indicator.dart';

final class PronunciationAttemptDetailScreen extends StatelessWidget {
  const PronunciationAttemptDetailScreen({
    required this.attemptId,
    super.key,
  });

  final String attemptId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PronunciationDetailBloc>(
      create: (_) => getIt<PronunciationDetailBloc>()
        ..add(PronunciationDetailRequested(attemptId)),
      child: _PronunciationAttemptDetailView(attemptId: attemptId),
    );
  }
}

final class _PronunciationAttemptDetailView extends StatelessWidget {
  const _PronunciationAttemptDetailView({required this.attemptId});

  final String attemptId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.attemptDetail)),
      body: BlocBuilder<PronunciationDetailBloc, PronunciationDetailState>(
        builder: (context, state) {
          final l10n = context.l10n;
          return switch (state) {
            PronunciationDetailInitial() ||
            PronunciationDetailLoading() =>
              AppLoadingIndicator(label: l10n.attemptDetail),
            PronunciationDetailNotFound() => AppEmptyState(
                icon: Icons.search_off_outlined,
                title: l10n.attemptDetail,
                message: l10n.attemptNotFound,
              ),
            PronunciationDetailFailure(:final failure) => AppErrorState(
                title: l10n.errorUnexpected,
                message: failure.message,
                retryLabel: l10n.tryAgain,
                onRetry: () => context
                    .read<PronunciationDetailBloc>()
                    .add(PronunciationDetailRequested(attemptId)),
              ),
            PronunciationDetailLoaded(:final detail) => Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: <Widget>[AttemptDetailCard(detail: detail)],
                  ),
                ),
              ),
          };
        },
      ),
    );
  }
}
