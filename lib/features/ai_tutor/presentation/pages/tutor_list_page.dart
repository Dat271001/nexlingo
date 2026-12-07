import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/design_system/foundations/app_spacing.dart';
import 'package:nexlingo/shared/notifications/app_notification.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../../domain/tutor.dart';
import '../bloc/tutor_list_cubit.dart';
import '../navigation/tutor_presentation.dart';
import '../widgets/tutor_appearance.dart';
import '../widgets/tutor_states.dart';

class TutorListPage extends StatefulWidget {
  const TutorListPage({
    required this.repository,
    required this.realtime,
    this.embedded = false,
    this.selectedId,
    this.onSelect,
    this.onNew,
    this.onClose,
    this.onDeleted,
    this.controller,
    super.key,
  });
  final TutorRepository repository;
  final TutorRealtime realtime;
  final bool embedded;
  final int? selectedId;
  final ValueChanged<int>? onSelect, onDeleted;
  final VoidCallback? onNew, onClose;
  final TutorListCubit? controller;
  @override
  State<TutorListPage> createState() => _TutorListPageState();
}

class _TutorListPageState extends State<TutorListPage> {
  int? _actionId;
  late final cubit =
      widget.controller ??
      (TutorListCubit(widget.repository, widget.realtime)..load());
  Future<void> _open(String path) async {
    await context.push<void>(path);
    if (mounted) await cubit.load();
  }

  Future<void> _delete(TutorConversation c) async {
    final l = context.l10n;
    final confirmed = await showNexLingoDialog(
      context: context,
      title: l.tutorDelete,
      message: l.tutorDeleteBody,
      primaryLabel: l.tutorDelete,
      secondaryLabel: l.tutorCancel,
      icon: Icons.delete_outline_rounded,
      destructive: true,
    );
    if (confirmed == NexLingoDialogResult.primary && mounted) {
      await cubit.delete(c.id);
      if (mounted && !cubit.state.items.any((item) => item.id == c.id)) {
        widget.onDeleted?.call(c.id);
      }
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<TutorListCubit, TutorListState>(
    bloc: cubit,
    listenWhen: (a, b) => a.notice != b.notice,
    listener: (context, state) {
      if (state.failure != null) {
        AppNotification.showError(message: tutorError(context, state.failure));
      }
    },
    builder: (context, state) {
      final l = context.l10n, theme = Theme.of(context);
      return Scaffold(
        backgroundColor: theme.colorScheme.tutorPaper,
        appBar: widget.embedded
            ? null
            : tutorAppBar(
                context,
                title: Text(l.tutorTitle),
                actions: [
                  IconButton(
                    tooltip: l.tutorNew,
                    onPressed: state.unavailable
                        ? null
                        : () => _open(TutorLocations.create()),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
        body: TutorWidth(
          child: Column(
            children: [
              if (widget.embedded)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space2,
                    vertical: AppSpacing.space2,
                  ),
                  child: Row(
                    children: [
                      if (widget.onClose != null)
                        IconButton(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).closeButtonTooltip,
                          onPressed: widget.onClose,
                          icon: const Icon(Icons.close, size: 20),
                        ),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            l.tutorHistory,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l.tutorNew,
                        onPressed: state.unavailable ? null : widget.onNew,
                        icon: Icon(
                          Icons.add_rounded,
                          color: theme.colorScheme.tutorAccent,
                        ),
                      ),
                    ],
                  ),
                ),
              if (widget.embedded) const Divider(height: 1),
              Expanded(
                child: NexLingoRefreshIndicator(
                  onRefresh: cubit.load,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(AppSpacing.space3),
                    itemCount: state.items.length + 1,
                    itemBuilder: (context, index) {
                      if (index == state.items.length) {
                        if (state.loading && state.items.isEmpty) {
                          return const NexLingoSkeleton();
                        }
                        if (state.unavailable ||
                            (state.items.isEmpty && state.failure != null)) {
                          return TutorNotice(
                            state.unavailable
                                ? l.tutorError9512
                                : l.tutorErrorGeneric,
                            action: cubit.load,
                            label: l.tutorRetry,
                          );
                        }
                        if (state.items.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.space10,
                              horizontal: AppSpacing.space4,
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.forum_outlined,
                                  size: 28,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(height: AppSpacing.space3),
                                Text(
                                  l.tutorEmptyHistory,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          );
                        }
                        if (state.hasMore || state.failure != null) {
                          return TextButton.icon(
                            onPressed: state.loading
                                ? null
                                : () => cubit.load(more: state.failure == null),
                            icon: const Icon(Icons.expand_more),
                            label: Text(
                              state.failure == null
                                  ? l.tutorLoadMore
                                  : l.tutorRetry,
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      }
                      final c = state.items[index];
                      final date = (c.updatedAt ?? c.createdAt)?.toLocal();
                      final previous = index == 0
                          ? null
                          : state.items[index - 1];
                      final previousDate =
                          (previous?.updatedAt ?? previous?.createdAt)
                              ?.toLocal();
                      final selected = widget.selectedId == c.id;
                      final showActions = _actionId == c.id;
                      return Column(
                        key: ValueKey(c.id),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (date != null &&
                              !DateUtils.isSameDay(previousDate, date))
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.space3,
                                AppSpacing.space4,
                                AppSpacing.space3,
                                AppSpacing.space1,
                              ),
                              child: Semantics(
                                header: true,
                                child: Text(
                                  DateFormat.yMMMd(l.localeName).format(date),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ListTile(
                            selected: showActions,
                            selectedTileColor:
                                theme.colorScheme.surfaceContainerHighest,
                            selectedColor: theme.colorScheme.tutorAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppRadius.medium,
                              ),
                            ),
                            contentPadding: const EdgeInsetsDirectional.only(
                              start: AppSpacing.space3,
                            ),
                            title: Text(
                              c.title?.trim().isNotEmpty == true
                                  ? c.title!
                                  : l.tutorUntitled,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: selected ? FontWeight.w600 : null,
                              ),
                            ),
                            trailing: showActions
                                ? PopupMenuButton<bool>(
                                    position: PopupMenuPosition.under,
                                    color: theme.colorScheme.tutorPaper,
                                    surfaceTintColor: Colors.transparent,
                                    elevation: 3,
                                    menuPadding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.medium,
                                      ),
                                      side: BorderSide(
                                        color: theme.colorScheme.tutorEdge,
                                      ),
                                    ),
                                    icon: Icon(
                                      Icons.more_horiz_rounded,
                                      size: 20,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    onSelected: (_) => _delete(c),
                                    itemBuilder: (_) => [
                                      PopupMenuItem(
                                        value: true,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.delete_outline_rounded,
                                              size: 16,
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.space2,
                                            ),
                                            Flexible(
                                              child: Text(
                                                l.tutorDelete,
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: theme
                                                          .colorScheme
                                                          .onSurface,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  )
                                : const SizedBox(
                                    width: kMinInteractiveDimension,
                                  ),
                            onTap: () {
                              if (widget.onSelect != null) {
                                widget.onSelect!(c.id);
                              } else {
                                _open(TutorLocations.conversation(c.id));
                              }
                            },
                            onLongPress: () => setState(() => _actionId = c.id),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
