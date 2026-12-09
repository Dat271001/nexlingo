import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/app/router/app_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'tutor_appearance.dart';

class TutorToolbar extends StatelessWidget implements PreferredSizeWidget {
  const TutorToolbar({this.onHistory, super.key});
  final VoidCallback? onHistory;
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return tutorAppBar(
      context,
      leading: BackButton(onPressed: () => context.go(AppRoutes.home)),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            size: 18,
            color: Theme.of(context).colorScheme.tutorAccent,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              l.tutorTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: l.tutorHistory,
          onPressed: onHistory,
          icon: const Icon(Icons.history_rounded),
        ),
      ],
    );
  }
}
