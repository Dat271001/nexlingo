import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/widgets/nexlingo_button_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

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
    Widget button(int count) => IconButton(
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
    final created = item.createdAt?.toLocal();
    final time = created == null
        ? null
        : DateFormat.Hm(l.localeName).format(created);
    final icon = switch (item.type?.toUpperCase()) {
      'REMINDER' => Icons.event_available_outlined,
      'ACHIEVEMENT' => Icons.emoji_events_outlined,
      _ => Icons.notifications_outlined,
    };
    return Semantics(
      label: item.read ? l.notificationsRead : l.notificationsUnread,
      child: Material(
        key: ValueKey('notification-${item.id}-${item.read}'),
        color: item.read
            ? colors.surface
            : Color.alphaBlend(
                colors.primary.withValues(alpha: .055),
                colors.surface,
              ),
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space4,
              vertical: AppSpacing.space4,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: colors.outlineVariant.withValues(alpha: .45),
                ),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 17),
                  child: SizedBox.square(
                    dimension: 6,
                    child: item.read
                        ? null
                        : DecoratedBox(
                            key: ValueKey('notificationUnreadDot-${item.id}'),
                            decoration: BoxDecoration(
                              color: colors.error,
                              shape: BoxShape.circle,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: AppSpacing.space2),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.primary.withValues(alpha: .12),
                    ),
                  ),
                  child: Center(
                    child: NexLingoButtonContent(
                      loading: loading,
                      loadingLabel: l.loadingLabel,
                      color: colors.primary,
                      child: Icon(icon, color: colors.primary, size: 22),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final title = Text(
                            item.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: item.read
                                  ? FontWeight.w600
                                  : FontWeight.w700,
                            ),
                          );
                          if (time == null) return title;
                          final stamp = Text(
                            time,
                            key: ValueKey('notificationTime-${item.id}'),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          );
                          if (constraints.maxWidth < 240 ||
                              MediaQuery.textScalerOf(context).scale(14) > 18) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                title,
                                const SizedBox(height: 4),
                                stamp,
                              ],
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: title),
                              const SizedBox(width: AppSpacing.space2),
                              stamp,
                            ],
                          );
                        },
                      ),
                      if (item.message.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.space2),
                        Text(
                          item.message,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ],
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

final class NotificationDayHeading extends StatelessWidget {
  const NotificationDayHeading({
    required this.date,
    required this.now,
    super.key,
  });
  final DateTime? date;
  final DateTime now;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n, theme = Theme.of(context);
    final today = DateUtils.dateOnly(now.toLocal());
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final label = date == null
        ? l.notificationsEarlier
        : DateUtils.isSameDay(date, today)
        ? l.homeToday
        : DateUtils.isSameDay(date, yesterday)
        ? l.notificationsYesterday
        : DateFormat.yMMMd(l.localeName).format(date!);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Row(
        children: [
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.space3),
          const Expanded(child: Divider(height: 1)),
        ],
      ),
    );
  }
}

final class NotificationEmptyState extends StatelessWidget {
  const NotificationEmptyState({required this.unreadOnly, super.key});
  final bool unreadOnly;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n,
        theme = Theme.of(context),
        colors = theme.colorScheme;
    return Align(
      alignment: const Alignment(0, -.12),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            key: const Key('notificationsEmptyState'),
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: .08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_paused_outlined,
                    size: 52,
                    color: colors.primary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space6),
              Text(
                unreadOnly ? l.notificationsUnreadEmpty : l.notificationsEmpty,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.space2),
              Text(
                unreadOnly
                    ? l.notificationsUnreadEmptyBody
                    : l.notificationsEmptyBody,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class NotificationListSkeleton extends StatelessWidget {
  const NotificationListSkeleton({super.key});
  @override
  Widget build(BuildContext context) => NexLingoSkeleton(
    child: Column(
      children: [
        for (var i = 0; i < 5; i++)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.space4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipOval(child: SkeletonBox(width: 40, height: 40)),
                SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonLine(fraction: .65),
                      SizedBox(height: AppSpacing.space3),
                      SkeletonLine(),
                      SizedBox(height: AppSpacing.space2),
                      SkeletonLine(fraction: .8),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
