import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';

/// Speaking owns contextual recovery without changing global banner policy.
final class SpeakingBannerController {
  static SpeakingBannerController? _active;
  ScaffoldMessengerState? _messenger;
  Timer? _timer;
  String? _issue, _message;
  int _generation = 0;

  void show(
    BuildContext context, {
    required String issue,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
    ScaffoldMessengerState? messenger,
  }) {
    if (identical(_active, this) && _issue == issue && _message == message) {
      return;
    }
    messenger ??= ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    _active?.dismiss();
    AppNotification.dismissCurrent();
    _active = this;
    _messenger = messenger;
    _issue = issue;
    _message = message;
    final generation = ++_generation;
    final colors = Theme.of(context).colorScheme;
    messenger.clearMaterialBanners();
    messenger.showMaterialBanner(
      MaterialBanner(
        key: const Key('speakingErrorBanner'),
        padding: const EdgeInsets.all(AppSpacing.space3),
        backgroundColor: colors.surfaceContainerLow,
        leading: Icon(Icons.error_outline_rounded, color: colors.error),
        content: _BannerMessage(
          onDispose: () {
            if (_generation != generation) return;
            _timer?.cancel();
            if (identical(_active, this)) _active = null;
          },
          child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
        ),
        actions: [
          if (onAction != null && actionLabel != null)
            TextButton(
              key: const Key('speakingErrorAction'),
              onPressed: () {
                dismiss();
                if (context.mounted) onAction();
              },
              child: Text(actionLabel),
            ),
          IconButton(
            key: const Key('speakingErrorDismiss'),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: dismiss,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
    if (onAction == null) {
      _timer = Timer(const Duration(milliseconds: 4500), dismiss);
    }
  }

  void dismiss() {
    _timer?.cancel();
    _timer = null;
    if (identical(_active, this)) {
      _active = null;
      final messenger = _messenger;
      void remove() {
        if (_active == null && messenger?.mounted == true) {
          messenger!.removeCurrentMaterialBanner();
        }
      }

      if (SchedulerBinding.instance.schedulerPhase ==
          SchedulerPhase.persistentCallbacks) {
        WidgetsBinding.instance.addPostFrameCallback((_) => remove());
      } else {
        remove();
      }
    }
    _messenger = null;
    _issue = null;
    _message = null;
  }
}

final class _BannerMessage extends StatefulWidget {
  const _BannerMessage({required this.child, required this.onDispose});
  final Widget child;
  final VoidCallback onDispose;
  @override
  State<_BannerMessage> createState() => _BannerMessageState();
}

final class _BannerMessageState extends State<_BannerMessage> {
  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

final class SpeakingErrorFeedback extends StatefulWidget {
  const SpeakingErrorFeedback({
    required this.message,
    this.errorIdentity,
    this.onRetry,
    this.child = const SizedBox.shrink(),
    super.key,
  });
  final String? message;
  final Object? errorIdentity;
  final VoidCallback? onRetry;
  final Widget child;
  @override
  State<SpeakingErrorFeedback> createState() => _SpeakingErrorFeedbackState();
}

final class _SpeakingErrorFeedbackState extends State<SpeakingErrorFeedback> {
  final _banner = SpeakingBannerController();
  bool _reported = false;
  int _generation = 0;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _schedule();
  }

  @override
  void didUpdateWidget(SpeakingErrorFeedback oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.message != widget.message ||
        oldWidget.errorIdentity != widget.errorIdentity) {
      _reported = false;
      _schedule();
    }
  }

  void _schedule() {
    final generation = ++_generation;
    final visible =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || generation != _generation) return;
      if (!visible || widget.message == null) {
        _banner.dismiss();
      } else if (!_reported) {
        _reported = true;
        _banner.show(
          context,
          issue: 'feedback',
          message: widget.message!,
          actionLabel: context.l10n.speakingRetry,
          onAction: widget.onRetry,
        );
      }
    });
  }

  @override
  void dispose() {
    ++_generation;
    WidgetsBinding.instance.addPostFrameCallback((_) => _banner.dismiss());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
