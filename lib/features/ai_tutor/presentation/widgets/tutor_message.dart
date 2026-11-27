import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../domain/tutor.dart';
import '../navigation/tutor_presentation.dart';
import 'tutor_appearance.dart';
import 'tutor_markdown_style.dart';
import 'tutor_waiting_indicator.dart';

class TutorMessageView extends StatefulWidget {
  const TutorMessageView({required this.message, this.onRetry, super.key});
  final TutorMessage message;
  final VoidCallback? onRetry;
  @override
  State<TutorMessageView> createState() => TutorMessageViewState();
}

class TutorMessageViewState extends State<TutorMessageView> {
  Widget? _markdown;
  late String _visible;
  bool _animate = false;
  Timer? _tick;

  void _syncText() {
    _tick?.cancel();
    final message = widget.message, text = message.content;
    // Only animate fresh append-only deltas, never replay a restored answer.
    if (!_animate ||
        message.status != TutorMessageStatus.streaming ||
        message.role != TutorRole.assistant ||
        !text.startsWith(_visible) ||
        text.length > 4096) {
      _visible = text;
      return;
    }
    final suffix = text.substring(_visible.length).characters;
    final step = math.max(16, (suffix.length / 3).ceil());
    final chunks = suffix.iterator;
    void advance() {
      final part = StringBuffer();
      for (var i = 0; i < step && chunks.moveNext(); i++) {
        part.write(chunks.current);
      }
      _visible += part.toString();
      _markdown = null;
      if (_visible.length < text.length) {
        _tick = Timer(
          const Duration(milliseconds: 32),
          () => setState(advance),
        );
      }
    }

    advance();
  }

  @override
  void initState() {
    super.initState();
    _visible = widget.message.content;
  }

  @override
  void didUpdateWidget(covariant TutorMessageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message.content != widget.message.content ||
        oldWidget.message.status != widget.message.status) {
      _syncText();
      _markdown = null;
    }
    if (!identical(oldWidget.message.citations, widget.message.citations)) {
      _markdown = null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animate =
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled;
    if (!_animate) {
      _tick?.cancel();
      _visible = widget.message.content;
    }
    _markdown = null;
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.message, l = context.l10n, theme = Theme.of(context);
    final mine = m.role == TutorRole.user;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: TutorMessageFrame(
        mine: mine,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (mine)
              Text(
                m.content.isEmpty && m.mode == TutorMessageMode.summary
                    ? l.tutorSummary
                    : m.content,
              )
            else if (m.content.isNotEmpty)
              _markdown ??= MarkdownBody(
                data: _visible,
                styleSheet: tutorMarkdownStyle(theme),
                selectable: true,
                inlineSyntaxes: [
                  _CitationSyntax(m.citations.map((c) => c.number).toSet()),
                ],
                imageBuilder: (_, _, _) => const SizedBox.shrink(),
                onTapLink: (_, href, _) async {
                  final uri = Uri.tryParse(href ?? '');
                  if (uri?.scheme == 'tutor-citation') {
                    final n = int.tryParse(uri!.path),
                        c = m.citations
                            .where((c) => c.number == int.tryParse(uri.path))
                            .firstOrNull;
                    if (n != null && c != null) {
                      await openTutorSource(
                        context,
                        type: c.sourceType,
                        id: c.sourceId,
                        title: c.title,
                        courseId: c.courseId,
                        page: c.page,
                        unit: c.unit,
                        citation: true,
                      );
                    }
                  } else if (uri != null &&
                      uri.scheme == 'https' &&
                      uri.host.isNotEmpty &&
                      uri.userInfo.isEmpty) {
                    try {
                      final opened = await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                      if (!opened && context.mounted) {
                        AppNotification.showError(
                          message: l.tutorSourceUnavailable,
                        );
                      }
                    } on Object {
                      if (context.mounted) {
                        AppNotification.showError(
                          message: l.tutorSourceUnavailable,
                        );
                      }
                    }
                  }
                },
              ),
            if (m.citations.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space2),
              Text(l.tutorSources, style: theme.textTheme.labelMedium),
              for (final c in m.citations)
                TextButton(
                  onPressed: () => openTutorSource(
                    context,
                    type: c.sourceType,
                    id: c.sourceId,
                    title: c.title,
                    courseId: c.courseId,
                    page: c.page,
                    unit: c.unit,
                    citation: true,
                  ),
                  child: Text(
                    '[${c.number}] ${c.title}${c.page == null ? '' : ' - ${tutorLocationLabel(context, c.unit, c.page!)}'}',
                  ),
                ),
            ],
            for (final a in m.actions)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.space2),
                child: OutlinedButton.icon(
                  onPressed: () => openTutorSource(
                    context,
                    type: a.type,
                    id: a.id,
                    title: a.label,
                    courseId: a.courseId,
                    page: a.page,
                    unit: a.unit,
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(a.label),
                ),
              ),
            if (!mine)
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.space2,
                children: [
                  if (m.status == TutorMessageStatus.streaming)
                    TutorWaitingIndicator(label: l.tutorWriting),
                  if (m.status == TutorMessageStatus.cancelled)
                    Text(l.tutorCancelled, style: theme.textTheme.labelSmall),
                  if (m.status == TutorMessageStatus.unknown)
                    Text(l.tutorUnknown, style: theme.textTheme.labelSmall),
                  if (m.status == TutorMessageStatus.failed)
                    TextButton.icon(
                      onPressed: widget.onRetry,
                      icon: const Icon(Icons.refresh),
                      label: Text(l.tutorRetry),
                    ),
                  if (m.status == TutorMessageStatus.completed &&
                      m.content.trim().isNotEmpty)
                    IconButton(
                      tooltip: l.tutorCopy,
                      color: theme.colorScheme.primary,
                      onPressed: () =>
                          Clipboard.setData(ClipboardData(text: m.content)),
                      icon: const Icon(Icons.copy_outlined, size: 18),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _CitationSyntax extends md.InlineSyntax {
  _CitationSyntax(this.numbers) : super(r'\[(\d+)\](?!\()');
  final Set<int> numbers;
  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final n = int.tryParse(match[1]!);
    if (!numbers.contains(n)) return false;
    parser.addNode(
      md.Element.text('a', match[0]!)..attributes['href'] = 'tutor-citation:$n',
    );
    return true;
  }
}

class TutorMessageFrame extends StatelessWidget {
  const TutorMessageFrame({super.key, required this.mine, required this.child});
  final bool mine;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    margin: EdgeInsets.only(
      bottom: AppSpacing.space4,
      left: mine ? AppSpacing.space6 : 0,
      right: mine ? 0 : AppSpacing.space2,
    ),
    padding: mine
        ? const EdgeInsets.all(AppSpacing.space3)
        : const EdgeInsets.symmetric(vertical: AppSpacing.space2),
    decoration: mine
        ? BoxDecoration(
            color: Theme.of(context).colorScheme.tutorBubble,
            borderRadius: BorderRadius.circular(AppRadius.large),
          )
        : null,
    child: mine
        ? DefaultTextStyle.merge(
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.tutorBubbleInk,
              height: 1.45,
            ),
            child: child,
          )
        : child,
  );
}
