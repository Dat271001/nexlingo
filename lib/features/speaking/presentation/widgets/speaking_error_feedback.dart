import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/notifications/app_notification_data.dart';
import '../../domain/entities/speaking_models.dart';

bool speakingFailureCanRetry(AppFailure? failure) {
  if (failure?.code == AppErrorCode.unauthorized) return false;
  return switch (failure?.cause) {
    SpeakingError(httpStatus: 401) ||
    SpeakingError(code: 6001 || 8116 || 8119) => false,
    _ => true,
  };
}

bool isSpeakingQuotaFailure(AppFailure? failure) => switch (failure?.cause) {
  SpeakingError(code: 6001) => true,
  _ => false,
};

String speakingFailureMessage(BuildContext context, AppFailure? failure) {
  final cause = failure?.cause;
  if (failure?.code == AppErrorCode.unauthorized ||
      (cause is SpeakingError && cause.httpStatus == 401)) {
    return context.l10n.sessionExpired;
  }
  // Preserve documented backend meaning before generic HTTP classification.
  if (cause is SpeakingError) {
    final message = switch (cause.code) {
      5010 || 5012 => context.l10n.speakingFormat,
      5011 || 4009 => context.l10n.speakingSize,
      8104 => context.l10n.speakingConflict,
      8101 => context.l10n.scenarioMissing,
      8103 => context.l10n.todayPlanUnavailable,
      8106 => context.l10n.speakingAudioPending,
      8107 || 8108 => context.l10n.speakingAudioUnavailable,
      8116 => context.l10n.speakingTurnLimit,
      8119 => context.l10n.speakingRetryExhausted,
      6001 => context.l10n.speakingQuota,
      _ => switch (cause.symbolicCode) {
        'SPEAKING_MIC_PERMISSION' => context.l10n.speakingPermission,
        'SPEAKING_AUDIO_NO_SPEECH' => context.l10n.speakingSilence,
        'AUDIO_EMPTY_OR_CORRUPT' ||
        'UNSUPPORTED_AUDIO_FORMAT' => context.l10n.speakingFormat,
        _ => null,
      },
    };
    if (message != null) return message;
  }
  return switch (failure?.code) {
    AppErrorCode.networkUnavailable =>
      context.l10n.speakingConnectionInterrupted,
    AppErrorCode.timeout => context.l10n.speakingResponseDelayed,
    _ => context.l10n.speakingError,
  };
}

/// Tracks ownership only; all rendering and dismissal timing belong to the app.
final class SpeakingBannerController {
  AppNotificationData? _notification;
  String? _issue, _message;

  void show({required String issue, required String message}) {
    if (_issue == issue && _message == message) {
      return;
    }
    _issue = issue;
    _message = message;
    AppNotification.showError(message: message);
    _notification = AppNotification.listenable.value;
  }

  void dismiss() {
    final notification = _notification;
    void remove() {
      if (notification != null &&
          identical(AppNotification.listenable.value, notification)) {
        AppNotification.dismissCurrent();
      }
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => remove());
    } else {
      remove();
    }
    _notification = null;
    _issue = null;
    _message = null;
  }
}

final class SpeakingErrorFeedback extends StatefulWidget {
  const SpeakingErrorFeedback({
    required this.message,
    this.errorIdentity,
    this.child = const SizedBox.shrink(),
    super.key,
  });
  final String? message;
  final Object? errorIdentity;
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
        _banner.show(issue: 'feedback', message: widget.message!);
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
