import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/core/responsive/content_constraints.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/presentation/bloc/vocabulary_audio_cubit.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_route_scope.dart';
import 'package:nexlingo/features/vocabulary/presentation/widgets/vocabulary_widgets.dart';

final class VocabularySessionFrame extends StatefulWidget {
  const VocabularySessionFrame({
    required this.title,
    required this.child,
    required this.active,
    required this.pending,
    required this.audio,
    this.onPause,
    this.onResume,
    super.key,
  });
  final String title;
  final Widget child;
  final bool active, pending;
  final VocabularyAudioCubit audio;
  final VoidCallback? onPause, onResume;
  @override
  State<VocabularySessionFrame> createState() => _VocabularySessionFrameState();
}

final class _VocabularySessionFrameState extends State<VocabularySessionFrame>
    with WidgetsBindingObserver {
  bool _leaving = false, _dialogOpen = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_dialogOpen) {
      widget.onResume?.call();
    } else {
      widget.onPause?.call();
    }
  }

  Future<void> _exit() async {
    if (_dialogOpen) return;
    if (widget.active) {
      _dialogOpen = true;
      widget.onPause?.call();
      unawaited(widget.audio.stop());
      final leave = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.vocabExitTitle),
          content: Text(
            widget.pending
                ? context.l10n.vocabPendingExitMessage
                : context.l10n.vocabExitMessage,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.vocabStay),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.vocabLeave),
            ),
          ],
        ),
      );
      _dialogOpen = false;
      if (!mounted) return;
      if (leave != true) {
        widget.onResume?.call();
        return;
      }
    }
    setState(() => _leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.learning);
      }
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _leaving || !widget.active,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) unawaited(_exit());
    },
    child: VocabularyRouteScope(
      audio: widget.audio,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            tooltip: context.l10n.vocabClose,
            onPressed: _exit,
            icon: const Icon(Icons.close),
          ),
          title: Text(widget.title),
        ),
        body: VocabularyBody(
          child: SingleChildScrollView(
            padding: ContentConstraints.pagePadding(
              MediaQuery.sizeOf(context).width,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                widget.child,
                const SizedBox(height: AppSpacing.space4),
                VocabularyAudioFailure(audio: widget.audio),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

final class VocabularySessionResult extends StatelessWidget {
  const VocabularySessionResult({
    required this.count,
    required this.onAgain,
    this.xp,
    this.accuracy,
    this.review = false,
    super.key,
  });
  final int count;
  final int? xp;
  final double? accuracy;
  final bool review;
  final VoidCallback onAgain;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Icon(Icons.task_alt, size: AppSpacing.space12),
      const SizedBox(height: AppSpacing.space5),
      Semantics(
        header: true,
        child: Text(
          context.l10n.vocabSessionComplete,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
      ),
      const SizedBox(height: AppSpacing.space4),
      Text(
        accuracy == null
            ? context.l10n.vocabWordCount(count)
            : context.l10n.vocabAnswerCount(count),
        textAlign: TextAlign.center,
      ),
      if (accuracy != null)
        Text(
          '${context.l10n.vocabAccuracy}: ${(accuracy! * 100).round()}%',
          textAlign: TextAlign.center,
        ),
      if (xp != null)
        Text(context.l10n.vocabEarnedXp(xp!), textAlign: TextAlign.center),
      if (review)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.space4),
          child: Text(
            context.l10n.vocabReviewBatchComplete,
            textAlign: TextAlign.center,
          ),
        ),
      const SizedBox(height: AppSpacing.space6),
      FilledButton.icon(
        key: const Key('vocabSessionAgain'),
        onPressed: onAgain,
        icon: const Icon(Icons.replay),
        label: Text(
          review
              ? context.l10n.vocabCheckMoreReviews
              : context.l10n.vocabPlayAgain,
        ),
      ),
      TextButton(
        onPressed: () => context.go(AppRoutes.learning),
        child: Text(context.l10n.vocabBackToVocabulary),
      ),
    ],
  );
}
