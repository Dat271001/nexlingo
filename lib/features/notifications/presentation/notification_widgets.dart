import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_button_content.dart';

import '../domain/notification_item.dart';
import 'notification_cubit.dart';

final class NotificationUnreadBadge extends StatelessWidget {
  const NotificationUnreadBadge({
    required this.count,
    required this.child,
    super.key,
  });
  final int count;
  final Widget child;
  @override
  Widget build(BuildContext context) => Badge(
    key: const Key('notificationUnreadBadge'),
    isLabelVisible: count > 0,
    label: Text(count > 99 ? '99+' : '$count'),
    child: child,
  );
}

final class NotificationBell extends StatelessWidget {
  const NotificationBell({required this.onPressed, super.key});
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotificationCubit?>();
    Widget button(int count) => IconButton.outlined(
      key: const Key('homeNotifications'),
      tooltip: context.l10n.notificationsTitle,
      onPressed: onPressed,
      icon: NotificationUnreadBadge(
        count: count,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
    if (cubit == null) return button(0);
    return BlocSelector<NotificationCubit, NotificationState, int>(
      bloc: cubit,
      selector: (state) => state.unreadCount,
      builder: (context, count) => button(count),
    );
  }
}

final class NotificationItemTile extends StatelessWidget {
  const NotificationItemTile({
    required this.item,
    required this.onTap,
    this.loading = false,
    super.key,
  });
  final NotificationItem item;
  final VoidCallback? onTap;
  final bool loading;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), colors = theme.colorScheme;
    final l = context.l10n;
    final created = item.createdAt;
    String time = '';
    if (created != null) {
      final age = DateTime.now().difference(created);
      time = age.inMinutes < 1
          ? l.notificationsJustNow
          : age.inHours < 1
          ? l.notificationsMinutesAgo(age.inMinutes)
          : age.inDays < 1
          ? l.notificationsHoursAgo(age.inHours)
          : DateFormat.yMMMd(l.localeName).format(created.toLocal());
    }
    final icon = switch (item.type?.toUpperCase()) {
      'REMINDER' => Icons.schedule_rounded,
      'ACHIEVEMENT' => Icons.emoji_events_outlined,
      _ => Icons.notifications_outlined,
    };
    return Semantics(
      label: item.read ? l.notificationsRead : l.notificationsUnread,
      child: Material(
        key: ValueKey('notification-${item.id}-${item.read}'),
        color: item.read
            ? colors.surface
            : colors.primaryContainer.withValues(alpha: .25),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.small),
          side: BorderSide(color: colors.outlineVariant),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.small),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NexLingoButtonContent(
                  loading: loading,
                  loadingLabel: l.loadingLabel,
                  color: colors.primary,
                  child: Icon(icon, color: colors.primary),
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: item.read
                              ? FontWeight.w500
                              : FontWeight.w700,
                        ),
                      ),
                      if (item.message.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          item.message,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                      if (time.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.space2),
                        Text(
                          time,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!item.read)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: AppSpacing.space2,
                      top: AppSpacing.space2,
                    ),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
