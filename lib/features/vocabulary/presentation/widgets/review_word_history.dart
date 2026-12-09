import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

import '../../domain/entities/review_session.dart';
import '../../domain/repositories/review_repository.dart';
import 'review_exercise_view.dart';
import 'vocabulary_widgets.dart';

final class ReviewWordHistoryView extends StatefulWidget {
  const ReviewWordHistoryView({
    required this.repository,
    required this.wordId,
    super.key,
  });
  final ReviewRepository repository;
  final int wordId;
  @override
  State<ReviewWordHistoryView> createState() => _ReviewWordHistoryViewState();
}

final class _ReviewWordHistoryViewState extends State<ReviewWordHistoryView> {
  Future<Result<ReviewWordHistory>>? _request;
  void _load() {
    final request = widget.repository.history(widget.wordId);
    setState(() {
      _request = request;
    });
  }

  @override
  Widget build(BuildContext context) => ExpansionTile(
    key: const Key('review-word-history'),
    tilePadding: EdgeInsets.zero,
    title: Text(context.l10n.reviewV2History),
    leading: const Icon(Icons.history),
    onExpansionChanged: (open) {
      if (open && _request == null) _load();
    },
    children: [
      if (_request != null)
        FutureBuilder<Result<ReviewWordHistory>>(
          future: _request,
          builder: (context, snapshot) {
            final l = context.l10n;
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(AppSpacing.space4),
                child: LinearProgressIndicator(),
              );
            }
            final data = snapshot.data?.dataOrNull;
            if (data == null) {
              return VocabularyNotice(
                message: l.reviewV2Error,
                error: true,
                onRetry: _load,
              );
            }
            final format = DateFormat.yMd(
              Localizations.localeOf(context).toLanguageTag(),
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSpacing.space4,
                  runSpacing: AppSpacing.space2,
                  children: [
                    Text(
                      vocabularyStatusLabel(context, data.status),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    if (data.recallPct != null)
                      Text(l.reviewV2Recall(data.recallPct!.round())),
                  ],
                ),
                if (data.nextReviewAt != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.space3,
                    ),
                    child: Text(
                      l.reviewV2NextReview(format.format(data.nextReviewAt!)),
                    ),
                  ),
                if (data.answers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Text(l.reviewV2HistoryEmpty),
                  ),
                if (data.answers.isNotEmpty)
                  SizedBox(
                    height: 280,
                    child: ListView.builder(
                      itemCount: data.answers.length,
                      itemBuilder: (context, index) {
                        final a = data.answers[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            a.correct
                                ? Icons.check_circle_outline
                                : Icons.replay,
                          ),
                          title: Text(reviewInstruction(context, a.type)),
                          subtitle: Text(
                            [
                              a.correct
                                  ? l.reviewV2Correct
                                  : l.reviewV2Forgotten,
                              if (a.hinted) l.reviewV2Hinted,
                              if (a.answeredAt != null)
                                format.format(a.answeredAt!),
                            ].join(' · '),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
    ],
  );
}
