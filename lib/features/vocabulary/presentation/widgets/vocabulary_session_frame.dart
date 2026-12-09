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
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';

final class VocabularySessionFrame extends StatefulWidget {
  const VocabularySessionFrame({
    required this.title,
    required this.child,
    required this.active,
    required this.pending,
    required this.audio,
    this.fallbackRoute = AppRoutes.learning,
    this.onPause,
    this.onResume,
    this.onRefresh,
    this.useBackButton = false,
    this.centerContent = false,
    this.footer,
    this.overlay,
    this.header,
    this.scrollResetKey,
    super.key,
  });
  final String title;
  final String fallbackRoute;
  final Widget child;
  final Widget? footer, overlay, header;
  final Object? scrollResetKey;
  final bool active, pending;
  final bool useBackButton, centerContent;
  final VocabularyAudioCubit audio;
  final VoidCallback? onPause, onResume;
  final Future<void> Function()? onRefresh;
  @override
  State<VocabularySessionFrame> createState() => _VocabularySessionFrameState();
}

final class _VocabularySessionFrameState extends State<VocabularySessionFrame>
    with WidgetsBindingObserver {
  bool _leaving = false, _dialogOpen = false;

  void _syncActivity() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final active =
        !_dialogOpen &&
        !_leaving &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed) &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (active) {
      widget.onResume?.call();
    } else {
      widget.onPause?.call();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncActivity();
  }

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
    _syncActivity();
  }

  Future<void> _exit() async {
    if (_dialogOpen) return;
    if (widget.active) {
      _dialogOpen = true;
      widget.onPause?.call();
      unawaited(widget.audio.stop());
      final leave = await showNexLingoDialog(
        context: context,
        title: context.l10n.vocabExitTitle,
        message: widget.pending
            ? context.l10n.vocabPendingExitMessage
            : context.l10n.vocabExitMessage,
        primaryLabel: context.l10n.vocabLeave,
        secondaryLabel: context.l10n.vocabStay,
        primaryOutlined: true,
      );
      _dialogOpen = false;
      if (!mounted) return;
      if (leave != NexLingoDialogResult.primary) {
        _syncActivity();
        return;
      }
    }
    setState(() => _leaving = true);
    widget.onPause?.call();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(widget.fallbackRoute);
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
      child: Stack(
        fit: StackFit.expand,
        children: [
          Scaffold(
            bottomNavigationBar: widget.footer,
            appBar: nexLingoAppBar(
              context,
              automaticallyImplyLeading: false,
              leading: widget.useBackButton
                  ? BackButton(onPressed: _exit)
                  : IconButton(
                      tooltip: context.l10n.vocabClose,
                      onPressed: _exit,
                      icon: const Icon(Icons.close),
                    ),
              title: Text(widget.title),
            ),
            body: Stack(
              fit: StackFit.expand,
              children: [
                VocabularyBody(
                  child: Column(
                    children: [
                      ?widget.header,
                      Expanded(
                        child: NexLingoRefreshIndicator(
                          onRefresh: widget.onRefresh ?? () async {},
                          notificationPredicate: (notification) =>
                              widget.onRefresh != null &&
                              notification.depth == 0,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final padding = ContentConstraints.pagePadding(
                                MediaQuery.sizeOf(context).width,
                              );
                              return SingleChildScrollView(
                                key: ValueKey(widget.scrollResetKey),
                                physics: widget.onRefresh == null
                                    ? null
                                    : const AlwaysScrollableScrollPhysics(),
                                padding: padding,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight:
                                        widget.centerContent &&
                                            constraints.maxHeight >
                                                padding.vertical
                                        ? constraints.maxHeight -
                                              padding.vertical
                                        : 0,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: widget.centerContent
                                        ? MainAxisAlignment.center
                                        : MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      widget.child,
                                      if (!widget.centerContent)
                                        const SizedBox(
                                          height: AppSpacing.space4,
                                        ),
                                      VocabularyAudioFailure(
                                        audio: widget.audio,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (widget.overlay case final overlay?)
            Positioned.fill(child: overlay),
        ],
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
    this.backLabel,
    this.countLabel,
    this.againLabel,
    this.fallbackRoute = AppRoutes.learning,
    super.key,
  });
  final int count;
  final int? xp;
  final double? accuracy;
  final bool review;
  final String? backLabel;
  final String? countLabel, againLabel;
  final String fallbackRoute;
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
          review
              ? context.l10n.vocabReviewBatchComplete
              : context.l10n.vocabSessionComplete,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
      ),
      const SizedBox(height: AppSpacing.space4),
      Text(
        countLabel ??
            (accuracy == null
                ? context.l10n.vocabWordCount(count)
                : context.l10n.vocabAnswerCount(count)),
        textAlign: TextAlign.center,
      ),
      if (accuracy != null)
        Text(
          '${context.l10n.vocabAccuracy}: ${(accuracy! * 100).round()}%',
          textAlign: TextAlign.center,
        ),
      if (xp != null)
        Text(context.l10n.vocabEarnedXp(xp!), textAlign: TextAlign.center),
      const SizedBox(height: AppSpacing.space6),
      FilledButton.icon(
        key: const Key('vocabSessionAgain'),
        onPressed: onAgain,
        icon: const Icon(Icons.replay),
        label: Text(
          againLabel ??
              (review
                  ? context.l10n.vocabCheckMoreReviews
                  : context.l10n.vocabPlayAgain),
        ),
      ),
      TextButton(
        key: const Key('vocabSessionBack'),
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(fallbackRoute);
          }
        },
        child: Text(
          backLabel ?? MaterialLocalizations.of(context).backButtonTooltip,
        ),
      ),
    ],
  );
}
