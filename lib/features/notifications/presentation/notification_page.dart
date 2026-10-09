import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/app_empty_state.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_button_content.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';

import 'notification_cubit.dart';
import 'notification_navigation.dart';
import 'notification_widgets.dart';

final class NotificationPage extends StatefulWidget {
  const NotificationPage({required this.cubit, super.key});
  final NotificationCubit cubit;
  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

final class _NotificationPageState extends State<NotificationPage> {
  @override
  void initState() {
    super.initState();
    unawaited(widget.cubit.refresh());
    unawaited(widget.cubit.refreshCount());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.cubit.inboxVisible = ModalRoute.isCurrentOf(context) ?? true;
  }

  @override
  void dispose() {
    widget.cubit.inboxVisible = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, colors = Theme.of(context).colorScheme;
    final compactAction =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(14) > 20;
    return BlocConsumer<NotificationCubit, NotificationState>(
      bloc: widget.cubit,
      listenWhen: (previous, next) => next.errorVersion > previous.errorVersion,
      listener: (context, state) {
        if (ModalRoute.isCurrentOf(context) ?? true) {
          AppNotification.showError(message: l.notificationsLoadError);
        }
      },
      builder: (context, state) => Scaffold(
        appBar: nexLingoAppBar(
          context,
          title: Text(l.notificationsTitle),
          actions: [
            TextButton(
              key: const Key('notificationsReadAll'),
              onPressed:
                  state.mutating ||
                      (state.unreadCount == 0 &&
                          state.items.every((item) => item.read))
                  ? null
                  : widget.cubit.markAllRead,
              style: TextButton.styleFrom(
                foregroundColor: colors.onPrimary,
                disabledForegroundColor: colors.onPrimary.withValues(alpha: .5),
              ),
              child: Tooltip(
                message: l.notificationsReadAll,
                child: NexLingoButtonContent(
                  loading: state.markingAll,
                  loadingLabel: l.loadingLabel,
                  color: colors.onPrimary,
                  child: compactAction
                      ? const Icon(Icons.done_all_rounded)
                      : Text(l.notificationsReadAll),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () async {
              await widget.cubit.refresh();
              await widget.cubit.refreshCount();
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (!state.loaded && state.loading)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.space4),
                      child: NexLingoSkeleton(rows: 5),
                    ),
                  ),
                if (!state.loaded && !state.loading && state.errorVersion > 0)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: TextButton.icon(
                        onPressed: widget.cubit.refresh,
                        icon: const Icon(Icons.refresh),
                        label: Text(l.onboardingRetry),
                      ),
                    ),
                  ),
                if (state.loaded && state.items.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppEmptyState(
                      title: l.notificationsEmpty,
                      icon: Icons.notifications_none_rounded,
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  sliver: SliverList.separated(
                    itemCount: state.items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.space3),
                    itemBuilder: (context, index) {
                      final item = state.items[index];
                      return NotificationItemTile(
                        item: item,
                        loading: state.readingId == item.id,
                        onTap: state.mutating
                            ? null
                            : () async {
                                final accepted = await widget.cubit.markRead(
                                  item,
                                );
                                if (!context.mounted ||
                                    !accepted ||
                                    !(ModalRoute.isCurrentOf(context) ??
                                        false)) {
                                  return;
                                }
                                final location = notificationLocation(
                                  item.refUrl,
                                );
                                if (location != null) {
                                  await context.push<void>(location);
                                }
                              },
                      );
                    },
                  ),
                ),
                if (state.hasMore)
                  SliverToBoxAdapter(
                    child: Center(
                      child: TextButton(
                        key: const Key('notificationsLoadMore'),
                        onPressed:
                            state.loading || state.loadingMore || state.mutating
                            ? null
                            : widget.cubit.loadMore,
                        child: NexLingoButtonContent(
                          loading: state.loadingMore,
                          loadingLabel: l.loadingLabel,
                          color: colors.primary,
                          child: Text(l.notificationsLoadMore),
                        ),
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
