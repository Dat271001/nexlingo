import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/features/vocabulary/domain/repositories/minigame_repository.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/app_filter_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_button_content.dart';

import '../domain/notification_item.dart';
import 'notification_cubit.dart';
import 'notification_navigation.dart';
import 'notification_widgets.dart';

final class NotificationPage extends StatefulWidget {
  const NotificationPage({
    required this.cubit,
    this.assignmentRepository,
    super.key,
  });
  final NotificationCubit cubit;
  final MinigameRepository? assignmentRepository;
  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

final class _NotificationPageState extends State<NotificationPage> {
  bool _unreadOnly = false;
  bool _opening = false;
  int? _openingId;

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
    if (_opening ||
        !widget.cubit.state.items.contains(item) ||
        !(ModalRoute.isCurrentOf(context) ?? false)) {
      return;
    }
    unawaited(widget.cubit.markRead(item));
    final location = notificationLocation(item.refUrl, target: item.target);
    if (location == null) return;
    setState(() {
      _opening = true;
      _openingId = item.id;
    });
    try {
      await openNotificationLocation(
        GoRouter.of(context),
        location,
        assignmentRepository: widget.assignmentRepository,
        isCurrent: () => mounted && (ModalRoute.isCurrentOf(context) ?? false),
        onUnavailable: () => AppNotification.showError(
          message: context.l10n.notificationsOpenError,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _opening = false;
          _openingId = null;
        });
      }
    }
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
          appBar: nexLingoAppBar(
            context,
            title: Text(l.notificationsTitle),
            actions: [
              PopupMenuButton<String>(
                key: const Key('notificationsMenu'),
                tooltip: MaterialLocalizations.of(context).showMenuTooltip,
                position: PopupMenuPosition.under,
                color: colors.surface,
                surfaceTintColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: colors.outlineVariant),
                ),
                enabled: !state.mutating,
                icon: NexLingoButtonContent(
                  loading: state.markingAll,
                  loadingLabel: l.loadingLabel,
                  color:
                      Theme.of(context).appBarTheme.foregroundColor ??
                      colors.onPrimary,
                  child: const Icon(Icons.more_vert_rounded),
                ),
                onSelected: (_) => widget.cubit.markAllRead(),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    key: const Key('notificationsReadAll'),
                    value: 'readAll',
                    enabled:
                        !state.mutating &&
                        (state.unreadCount > 0 ||
                            state.items.any((item) => !item.read)),
                    child: Row(
                      children: [
                        Icon(
                          Icons.done_all_rounded,
                          color: colors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.space2),
                        Flexible(child: Text(l.notificationsReadAll)),
                      ],
                    ),
                  ),
                ],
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
                            loading: _openingId == item.id,
                            onTap: state.mutating || _opening
                                ? null
                                : () => _open(item),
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
