import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/app_filter_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_button_content.dart';

import '../domain/notification_item.dart';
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
  bool _unreadOnly = false;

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

  Future<void> _open(NotificationItem item) async {
    final accepted = await widget.cubit.markRead(item);
    if (!mounted || !accepted || !(ModalRoute.isCurrentOf(context) ?? false)) {
      return;
    }
    final location = notificationLocation(item.refUrl);
    if (location != null) await context.push<void>(location);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n, colors = Theme.of(context).colorScheme;
    return BlocConsumer<NotificationCubit, NotificationState>(
      bloc: widget.cubit,
      listenWhen: (previous, next) => next.errorVersion > previous.errorVersion,
      listener: (context, state) {
        if (ModalRoute.isCurrentOf(context) ?? true) {
          AppNotification.showError(message: l.notificationsLoadError);
        }
      },
      builder: (context, state) {
        final items = state.items
            .where((item) => !_unreadOnly || !item.read)
            .toList();
        final now = DateTime.now();
        return Scaffold(
          backgroundColor: colors.surface,
          appBar: nexLingoAppBar(context, title: Text(l.notificationsTitle)),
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
                  if (state.loaded &&
                      (state.items.isNotEmpty || _unreadOnly || state.hasMore))
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppFilterBar<bool>(
                              options: {
                                false: l.notificationsAll,
                                true: l.notificationsUnread,
                              },
                              selected: _unreadOnly,
                              optionKey: (value) => Key(
                                value
                                    ? 'notificationsFilterUnread'
                                    : 'notificationsFilterAll',
                              ),
                              onSelected: (value) =>
                                  setState(() => _unreadOnly = value),
                            ),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: TextButton(
                                key: const Key('notificationsReadAll'),
                                onPressed:
                                    state.mutating ||
                                        (state.unreadCount == 0 &&
                                            state.items.every(
                                              (item) => item.read,
                                            ))
                                    ? null
                                    : widget.cubit.markAllRead,
                                child: NexLingoButtonContent(
                                  loading: state.markingAll,
                                  loadingLabel: l.loadingLabel,
                                  color: colors.primary,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.done_all_rounded,
                                        size: 20,
                                      ),
                                      const SizedBox(width: AppSpacing.space2),
                                      Flexible(
                                        child: Text(l.notificationsReadAll),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (!state.loaded && state.loading)
                    const SliverToBoxAdapter(child: NotificationListSkeleton()),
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
                  if (state.loaded && items.isEmpty && !state.hasMore)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: NotificationEmptyState(unreadOnly: _unreadOnly),
                    ),
                  if (state.loaded && items.isEmpty && state.hasMore)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.space6),
                        child: Text(
                          l.notificationsNoLoadedMatches,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  SliverList.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final date = item.createdAt?.toLocal();
                      final previousDate = index == 0
                          ? null
                          : items[index - 1].createdAt?.toLocal();
                      final newDay =
                          index == 0 ||
                          !DateUtils.isSameDay(date, previousDate);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (newDay)
                            NotificationDayHeading(date: date, now: now),
                          NotificationItemTile(
                            item: item,
                            loading: state.readingId == item.id,
                            onTap: state.mutating ? null : () => _open(item),
                          ),
                        ],
                      );
                    },
                  ),
                  if (state.hasMore)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.space3),
                        child: Center(
                          child: TextButton(
                            key: const Key('notificationsLoadMore'),
                            onPressed:
                                state.loading ||
                                    state.loadingMore ||
                                    state.mutating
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
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
