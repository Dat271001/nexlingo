import 'package:flutter/material.dart';
import 'package:nexlingo/design_system/foundations/app_metrics.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';

final class AuthBackground extends StatelessWidget {
  const AuthBackground({
    required this.headerTitle,
    required this.headerSubtitle,
    required this.headerIcon,
    required this.child,
    super.key,
  });

  final String headerTitle, headerSubtitle;
  final IconData headerIcon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(AppSpacing.space5),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppMetrics.modalWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.space4),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Icon(headerIcon, color: theme.colorScheme.primary),
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    Text(headerTitle, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: AppSpacing.space2),
                    Text(headerSubtitle, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: AppSpacing.space6),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
