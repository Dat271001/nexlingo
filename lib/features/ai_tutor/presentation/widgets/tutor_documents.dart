import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import '../../domain/tutor.dart';
import '../bloc/tutor_chat_cubit.dart';
import '../navigation/tutor_presentation.dart';

class TutorDocumentsSheet extends StatelessWidget {
  const TutorDocumentsSheet({required this.cubit, super.key});
  final TutorChatCubit cubit;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: FractionallySizedBox(
      heightFactor: .65,
      child: BlocBuilder<TutorChatCubit, TutorChatState>(
        bloc: cubit,
        buildWhen: (a, b) =>
            a.conversation != b.conversation || a.canSend != b.canSend,
        builder: (context, state) => ListView(
          padding: const EdgeInsets.all(AppSpacing.space4),
          children: [
            Text(
              context.l10n.tutorDocuments,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            for (final doc
                in state.conversation?.documents ?? <TutorDocument>[])
              TutorDocumentRow(
                doc: doc,
                enabled: state.canSend,
                onSummary: () {
                  Navigator.pop(context);
                  cubit.summary(doc);
                },
                onRefresh: () => cubit.refreshDocument(doc.id),
              ),
          ],
        ),
      ),
    ),
  );
}

class TutorDocumentRow extends StatelessWidget {
  const TutorDocumentRow({
    super.key,
    required this.doc,
    required this.enabled,
    required this.onSummary,
    required this.onRefresh,
  });
  final TutorDocument doc;
  final bool enabled;
  final VoidCallback onSummary, onRefresh;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(doc.title, style: Theme.of(context).textTheme.titleSmall),
        Text(
          [
            doc.fileType,
            tutorDocumentLabel(context, doc),
            if (doc.pageCount != null)
              '${context.l10n.tutorPage}: ${doc.pageCount}',
          ].whereType<String>().join(' · '),
        ),
        if (doc.truncated)
          Text(
            context.l10n.tutorTruncated,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        if (doc.expiresAt != null)
          Text(
            '${context.l10n.tutorExpires}: ${DateFormat.yMd(context.l10n.localeName).format(doc.expiresAt!)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        Wrap(
          spacing: AppSpacing.space2,
          children: [
            TextButton.icon(
              onPressed: enabled && doc.ready ? onSummary : null,
              icon: const Icon(Icons.summarize_outlined),
              label: Text(context.l10n.tutorSummary),
            ),
            IconButton(
              tooltip: context.l10n.tutorCheck,
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const Divider(),
      ],
    ),
  );
}
