import 'package:flutter/material.dart';

final class IpaBookmarkButton extends StatelessWidget {
  const IpaBookmarkButton({
    required this.isBookmarked,
    required this.isPending,
    required this.onPressed,
    required this.addLabel,
    required this.removeLabel,
    super.key,
  });

  final bool? isBookmarked;
  final bool isPending;
  final VoidCallback? onPressed;
  final String addLabel;
  final String removeLabel;

  @override
  Widget build(BuildContext context) {
    final label = isBookmarked == true ? removeLabel : addLabel;
    final enabled = !isPending && isBookmarked != null && onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: IconButton(
        tooltip: label,
        onPressed: enabled ? onPressed : null,
        icon: isPending
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                isBookmarked == true
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
              ),
      ),
    );
  }
}
