import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nexlingo/core/logging/app_logger.dart';
import 'package:nexlingo/core/logging/crash_reporting.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/design_system/theme/app_theme.dart';

final class StartupConfigurationFailure implements Exception {
  const StartupConfigurationFailure();
}

/// Independent of DI, storage, localization preferences and the app router.
final class StartupApp extends StatefulWidget {
  const StartupApp({required this.initialize, this.crashReporting, super.key});
  final Future<Widget> Function() initialize;
  final CrashReporting? crashReporting;

  @override
  State<StartupApp> createState() => _StartupAppState();
}

final class _StartupAppState extends State<StartupApp> {
  Widget? _app;
  bool _busy = false;
  bool _invalidConfiguration = false;
  bool _holdingFirstFrame = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.deferFirstFrame();
    _holdingFirstFrame = true;
    unawaited(_start());
  }

  void _releaseFirstFrame() {
    if (!_holdingFirstFrame) return;
    _holdingFirstFrame = false;
    WidgetsBinding.instance.allowFirstFrame();
  }

  @override
  void dispose() {
    _releaseFirstFrame();
    super.dispose();
  }

  Future<void> _start() async {
    if (_busy || _app != null || _invalidConfiguration) return;
    setState(() => _busy = true);
    try {
      final app = await widget.initialize();
      if (mounted) setState(() => _app = app);
    } catch (error, stack) {
      const ConsoleAppLogger().error('Application startup failed.');
      (widget.crashReporting ?? CrashReporting.instance).record(
        error,
        stack,
        origin: CrashOrigin.startup,
      );
      if (mounted) {
        setState(() {
          _invalidConfiguration = error is StartupConfigurationFailure;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
      _releaseFirstFrame();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_app case final app?) return app;
    if (_holdingFirstFrame) return const SizedBox.shrink();
    return MaterialApp(
      title: 'Nexlingo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.space6),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          size: 48,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(height: AppSpacing.space6),
                        Text(
                          _invalidConfiguration
                              ? 'Cần cập nhật ứng dụng'
                              : 'Chưa thể mở Nexlingo',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.space3),
                        Text(
                          _invalidConfiguration
                              ? 'Bản ứng dụng này chưa được cấu hình đầy đủ. Vui lòng cập nhật bản mới hoặc liên hệ hỗ trợ.'
                              : 'Ứng dụng chưa khởi động được. Bạn hãy thử lại sau một chút nhé.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (!_invalidConfiguration) ...[
                          const SizedBox(height: AppSpacing.space6),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              textStyle: theme.textTheme.labelLarge,
                            ),
                            onPressed: _busy ? null : _start,
                            icon: _busy
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.refresh_rounded),
                            label: Text(_busy ? 'Đang thử lại' : 'Thử lại'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
