import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../domain/chat.dart';
import 'chat_detail_cubit.dart';
import 'chat_inbox_cubit.dart';
import 'chat_widgets.dart';

const chatListPath = '/messages';
String chatDetailPath(int id) => '$chatListPath/$id';

class ChatInboxButton extends StatefulWidget {
  const ChatInboxButton({this.showLabel = false, super.key});
  final bool showLabel;
  @override
  State<ChatInboxButton> createState() => _ChatInboxButtonState();
}

class _ChatInboxButtonState extends State<ChatInboxButton> {
  bool busy = false;
  Future<void> _open() async {
    if (busy) return;
    setState(() => busy = true);
    final inbox = context.read<ChatInboxCubit>(),
        account = context.read<ChatInboxCubit>().account;
    try {
      final result = await inbox.canEnter();
      if (!mounted ||
          account != inbox.account ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      if (result.isFailure) {
        if (result.failureOrNull?.cause case ChatIssue(code: 9451)) {
          await context.push('/premium');
        } else {
          AppNotification.showError(
            message: chatError(context, result.failureOrNull!),
          );
        }
        return;
      }
      await context.push(result.dataOrNull! ? chatListPath : '/premium');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocSelector<ChatInboxCubit, ChatInboxState, int>(
        selector: (state) => state.unread,
        builder: (context, unread) {
          final icon = busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Badge(
                  isLabelVisible: unread > 0,
                  label: Text(unread > 99 ? '99+' : '$unread'),
                  child: const Icon(Icons.chat_bubble_outline_rounded),
                );
          return widget.showLabel
              ? TextButton.icon(
                  key: const Key('openChatInbox'),
                  onPressed: busy ? null : _open,
                  icon: icon,
                  label: Text(context.l10n.chatTitle),
                )
              : IconButton(
                  key: const Key('openChatInbox'),
                  tooltip: context.l10n.chatTitle,
                  onPressed: busy ? null : _open,
                  icon: icon,
                );
        },
      );
}

class ChatConversationsPage extends StatefulWidget {
  const ChatConversationsPage({super.key});
  @override
  State<ChatConversationsPage> createState() => _ChatConversationsPageState();
}

class _ChatConversationsPageState extends State<ChatConversationsPage> {
  int? opening;
  bool upgrading = false;
  @override
  void initState() {
    super.initState();
    final inbox = context.read<ChatInboxCubit>();
    if (!inbox.state.loaded) unawaited(inbox.load());
    unawaited(inbox.loadContacts());
  }

  Future<void> _refresh() async {
    final inbox = context.read<ChatInboxCubit>();
    await Future.wait([inbox.load(), inbox.loadContacts(refresh: true)]);
  }

  Future<void> _upgrade() async {
    if (upgrading || !mounted) return;
    upgrading = true;
    final inbox = context.read<ChatInboxCubit>(),
        account = context.read<ChatInboxCubit>().account;
    try {
      await context.push('/premium');
      if (mounted && account == inbox.account) await _refresh();
    } finally {
      upgrading = false;
    }
  }

  Future<void> _open(ChatThread thread) async {
    if (opening != null || upgrading) return;
    setState(() => opening = thread.counterpartId);
    final inbox = context.read<ChatInboxCubit>(),
        account = context.read<ChatInboxCubit>().account;
    try {
      final result = await inbox.openThread(thread);
      if (!mounted ||
          account != inbox.account ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      if (result.isFailure) {
        if (result.failureOrNull?.cause case ChatIssue(code: 9451)) {
          await _upgrade();
        } else {
          AppNotification.showError(
            message: chatError(context, result.failureOrNull!),
          );
        }
        return;
      }
      await context.push(
        chatDetailPath(result.dataOrNull!.id),
        extra: account == null
            ? null
            : ChatConversationEntry(account, result.dataOrNull!),
      );
      if (mounted && account == inbox.account) await _refresh();
    } finally {
      if (mounted) setState(() => opening = null);
    }
  }

  void _failure(ChatInboxState state) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final failure = state.failure ?? state.contactsFailure;
    if (failure == null) return;
    if (failure.cause case ChatIssue(code: 9451)) {
      unawaited(_upgrade());
    } else {
      AppNotification.showError(message: chatError(context, failure));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: nexLingoAppBar(context, title: Text(context.l10n.chatTitle)),
    body: BlocConsumer<ChatInboxCubit, ChatInboxState>(
      listenWhen: (a, b) =>
          a.failure != b.failure || a.contactsFailure != b.contactsFailure,
      listener: (_, state) => _failure(state),
      builder: (context, state) {
        final threads = state.loading && !state.loaded
            ? <ChatThread>[]
            : state.threads;
        return RefreshIndicator(
          onRefresh: _refresh,
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.metrics.extentAfter < 240 &&
                  state.hasMore &&
                  !state.loading) {
                unawaited(context.read<ChatInboxCubit>().load(more: true));
              }
              return false;
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: threads.isEmpty
                  ? 1
                  : threads.length + (state.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (threads.isEmpty) {
                  return state.loading || state.loadingContacts
                      ? const NexLingoSkeleton(rows: 5)
                      : Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              const SizedBox(height: 40),
                              const Icon(Icons.forum_outlined, size: 40),
                              const SizedBox(height: 16),
                              Text(
                                context.l10n.chatEmpty,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                context.l10n.chatNoContacts,
                                textAlign: TextAlign.center,
                              ),
                              if (state.failure != null ||
                                  state.contactsFailure != null)
                                TextButton.icon(
                                  onPressed: _refresh,
                                  icon: const Icon(Icons.refresh),
                                  label: Text(context.l10n.vocabRetry),
                                ),
                            ],
                          ),
                        );
                }
                if (index == threads.length) {
                  return Center(
                    child: TextButton(
                      onPressed: state.loading
                          ? null
                          : () =>
                                context.read<ChatInboxCubit>().load(more: true),
                      child: state.loading
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(context.l10n.chatLoadMore),
                    ),
                  );
                }
                final thread = threads[index];
                return _ChatThreadRow(
                  key: ValueKey('teacher-${thread.counterpartId}'),
                  thread: thread,
                  busy: opening == thread.counterpartId,
                  onTap: opening != null || upgrading
                      ? null
                      : () => _open(thread),
                );
              },
            ),
          ),
        );
      },
    ),
  );
}

class _ChatThreadRow extends StatelessWidget {
  const _ChatThreadRow({
    required this.thread,
    required this.busy,
    this.onTap,
    super.key,
  });
  final ChatThread thread;
  final bool busy;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final c = thread.conversation, theme = Theme.of(context);
    final unread = c?.unreadCount ?? 0;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChatAvatar(name: thread.name, url: thread.avatar, size: 50),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: theme.colorScheme.outlineVariant.withValues(
                        alpha: .45,
                      ),
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            thread.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: unread > 0
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                        if (c?.lastMessageAt != null) ...[
                          const SizedBox(width: 8),
                          Text(
                            DateFormat(
                              'dd/MM',
                            ).format(c!.lastMessageAt!.toLocal()),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            c?.lastMessageContent ??
                                context.l10n.chatNoMessages,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: unread > 0
                                  ? theme.colorScheme.onSurface
                                  : theme.colorScheme.onSurfaceVariant,
                              fontWeight: unread > 0
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                        if (busy || unread > 0) ...[
                          const SizedBox(width: 10),
                          if (busy)
                            const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            Badge(label: Text(unread > 99 ? '99+' : '$unread')),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatDetailPage extends StatefulWidget {
  const ChatDetailPage({
    required this.repository,
    required this.realtime,
    required this.conversationId,
    required this.userId,
    required this.onChanged,
    this.initialConversation,
    super.key,
  });
  final ChatRepository repository;
  final ChatRealtime realtime;
  final int conversationId, userId;
  final VoidCallback onChanged;
  final ChatConversation? initialConversation;
  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage>
    with WidgetsBindingObserver {
  late final ChatDetailCubit cubit;
  final text = TextEditingController(), scroll = ScrollController();
  final viewport = GlobalKey();
  final incomingKeys = <int, GlobalKey>{};
  ChatImage? image;
  bool choosing = false, foreground = true;
  bool _upgrading = false;
  int unseen = 0;
  bool _readScheduled = false;
  bool get nearBottom => !scroll.hasClients || scroll.offset < 80;
  @override
  void initState() {
    super.initState();
    cubit = ChatDetailCubit(
      widget.repository,
      widget.realtime,
      widget.conversationId,
      widget.userId,
      onChanged: widget.onChanged,
      initialConversation: widget.initialConversation,
    )..load();
    WidgetsBinding.instance.addObserver(this);
    scroll.addListener(_scrolled);
  }

  void _scrolled() {
    if (nearBottom && unseen != 0) setState(() => unseen = 0);
    if (scroll.hasClients &&
        scroll.position.extentAfter < 200 &&
        cubit.state.failure == null) {
      unawaited(cubit.older());
    }
    _scheduleRead();
  }

  void _scheduleRead() {
    if (_readScheduled || !mounted) return;
    _readScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _readScheduled = false;
      _readVisible();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scheduleRead();
  }

  void _readVisible() {
    if (!mounted || !foreground || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final box = viewport.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final area = box.localToGlobal(Offset.zero) & box.size;
    incomingKeys.removeWhere((_, key) => key.currentContext == null);
    var highest = 0;
    for (final entry in incomingKeys.entries) {
      final child = entry.value.currentContext?.findRenderObject();
      if (child is! RenderBox || !child.hasSize || !child.attached) continue;
      final rect = child.localToGlobal(Offset.zero) & child.size;
      if (rect.overlaps(area) &&
          rect.intersect(area).height >= 24 &&
          entry.key > highest) {
        highest = entry.key;
      }
    }
    if (highest > 0) cubit.viewed(highest);
  }

  void _changed(ChatDetailState state) {
    if (state.conversation == null && !state.loading) {
      image = null;
      text.clear();
      incomingKeys.clear();
    }
    final bottom = nearBottom;
    final offset = scroll.hasClients ? scroll.offset : 0.0;
    final extent = scroll.hasClients ? scroll.position.maxScrollExtent : 0.0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      if (state.change == ChatChange.send ||
          state.change == ChatChange.initial ||
          state.change == ChatChange.newer && bottom) {
        scroll.jumpTo(0);
        if (unseen != 0) setState(() => unseen = 0);
      } else if (state.change == ChatChange.newer && !bottom) {
        final delta = scroll.position.maxScrollExtent - extent;
        scroll.jumpTo(
          (offset + delta).clamp(0, scroll.position.maxScrollExtent),
        );
        setState(() => unseen++);
      }
      _scheduleRead();
    });
    if (state.failure?.cause case ChatIssue(code: 9451)) {
      if (!_upgrading && ModalRoute.of(context)?.isCurrent == true) {
        _upgrading = true;
        unawaited(
          context.push('/premium').whenComplete(() {
            _upgrading = false;
          }),
        );
      }
    } else if (state.failure != null) {
      AppNotification.showError(message: chatError(context, state.failure!));
    }
  }

  Future<void> _pick() async {
    if (choosing || cubit.state.conversation?.canSend != true) return;
    setState(() => choosing = true);
    final result = await cubit.repository.chooseImage();
    if (!mounted) return;
    setState(() {
      choosing = false;
      if (result.isSuccess) image = result.dataOrNull ?? image;
    });
    if (result.isFailure) {
      AppNotification.showError(
        message: chatError(context, result.failureOrNull!),
      );
    }
  }

  void _send() {
    if (cubit.send(text.text, image: image)) {
      text.clear();
      setState(() => image = null);
    } else {
      AppNotification.showError(message: context.l10n.chatInvalid);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    foreground = state == AppLifecycleState.resumed;
    if (foreground) {
      unawaited(cubit.refresh());
      WidgetsBinding.instance.addPostFrameCallback((_) => _readVisible());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    scroll.dispose();
    text.dispose();
    unawaited(cubit.close());
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<ChatDetailCubit, ChatDetailState>(
    bloc: cubit,
    listenWhen: (a, b) =>
        a.changeId != b.changeId ||
        a.failure != b.failure ||
        a.conversation != null && b.conversation == null,
    listener: (_, state) => _changed(state),
    builder: (context, state) {
      final l = context.l10n, c = state.conversation;
      final canCompose = c?.canSend == true && !state.loading;
      return Scaffold(
        appBar: nexLingoAppBar(
          context,
          centerTitle: false,
          toolbarHeight: MediaQuery.textScalerOf(context).scale(27) + 24 < 56
              ? 56
              : MediaQuery.textScalerOf(context).scale(27) + 24,
          title: Row(
            children: [
              if (c != null) ...[
                ChatAvatar(
                  name: c.counterpartName,
                  url: c.counterpartAvatar,
                  size: 32,
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c?.counterpartName ?? l.chatTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      l.chatSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    SizedBox.expand(
                      key: viewport,
                      child: c == null
                          ? (state.loading
                                ? const NexLingoSkeleton(rows: 4)
                                : Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(l.chatUnavailable),
                                        TextButton.icon(
                                          onPressed: cubit.load,
                                          icon: const Icon(Icons.refresh),
                                          label: Text(l.vocabRetry),
                                        ),
                                      ],
                                    ),
                                  ))
                          : state.loading && state.messages.isEmpty
                          ? const NexLingoSkeleton(rows: 4)
                          : state.messages.isEmpty
                          ? Center(
                              child: state.failure == null
                                  ? Text(l.chatNoMessages)
                                  : TextButton.icon(
                                      onPressed: cubit.load,
                                      icon: const Icon(Icons.refresh),
                                      label: Text(l.vocabRetry),
                                    ),
                            )
                          : ListView.builder(
                              key: const Key('chatMessageList'),
                              controller: scroll,
                              reverse: true,
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                              itemCount:
                                  state.messages.length +
                                  (state.hasOlder ? 1 : 0),
                              findChildIndexCallback: (key) {
                                final i = state.messages.indexWhere(
                                  (m) => ValueKey(m.key) == key,
                                );
                                return i < 0
                                    ? null
                                    : state.messages.length - 1 - i;
                              },
                              itemBuilder: (context, index) {
                                if (index == state.messages.length) {
                                  return Center(
                                    child: TextButton(
                                      onPressed: state.loadingOlder
                                          ? null
                                          : cubit.older,
                                      child: Text(l.chatLoadEarlier),
                                    ),
                                  );
                                }
                                final m =
                                    state.messages[state.messages.length -
                                        1 -
                                        index];
                                final older = index + 1 < state.messages.length
                                    ? state.messages[state.messages.length -
                                          2 -
                                          index]
                                    : null;
                                final day = m.createdAt == null
                                    ? null
                                    : DateUtils.dateOnly(
                                        m.createdAt!.toLocal(),
                                      );
                                final oldDay = older?.createdAt == null
                                    ? null
                                    : DateUtils.dateOnly(
                                        older!.createdAt!.toLocal(),
                                      );
                                final bubble = ChatMessageBubble(
                                  message: m,
                                  read:
                                      m.mine &&
                                      m.id != null &&
                                      m.id! <= state.counterpartReadId,
                                  onRetry: () =>
                                      cubit.retry(m.clientMessageId!),
                                  onCancelUpload: () =>
                                      cubit.cancelUpload(m.clientMessageId!),
                                );
                                return Column(
                                  key: ValueKey(m.key),
                                  children: [
                                    if (day != null && day != oldDay)
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14,
                                        ),
                                        child: Text(
                                          DateFormat.yMMMd(
                                            Localizations.localeOf(
                                              context,
                                            ).toLanguageTag(),
                                          ).format(day),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.labelSmall,
                                        ),
                                      ),
                                    if (!m.mine && m.id != null)
                                      SizedBox(
                                        key: incomingKeys.putIfAbsent(
                                          m.id!,
                                          GlobalKey.new,
                                        ),
                                        child: bubble,
                                      )
                                    else
                                      bubble,
                                  ],
                                );
                              },
                            ),
                    ),
                    if (unseen > 0)
                      Positioned(
                        bottom: 8,
                        right: 16,
                        child: FilledButton.tonalIcon(
                          onPressed: () {
                            scroll.animateTo(
                              0,
                              duration: const Duration(milliseconds: 180),
                              curve: Curves.easeOut,
                            );
                          },
                          icon: const Icon(Icons.arrow_downward, size: 16),
                          label: Text(l.chatNewMessages),
                        ),
                      ),
                  ],
                ),
              ),
              if (c != null && !c.canSend)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    l.chatReadOnly,
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ),
              if (state.failure?.cause case ChatIssue(code: 9451))
                TextButton(
                  onPressed: () => context.push('/premium'),
                  child: Text(l.billingBuy),
                ),
              if (image != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          image!.bytes,
                          width: 68,
                          height: 68,
                          fit: BoxFit.cover,
                          cacheWidth: 136,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.broken_image_outlined),
                        ),
                      ),
                      IconButton(
                        tooltip: l.chatRemoveImage,
                        onPressed: () => setState(() => image = null),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    IconButton(
                      tooltip: l.chatAttach,
                      onPressed: canCompose && !choosing ? _pick : null,
                      icon: const Icon(Icons.attach_file_rounded),
                    ),
                    Expanded(
                      child: TextField(
                        key: const Key('chatComposer'),
                        controller: text,
                        enabled: canCompose,
                        minLines: 1,
                        maxLines: 5,
                        maxLength: 2000,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.newline,
                        decoration: InputDecoration(
                          hintText: l.chatComposer,
                          counterText: '',
                          isDense: true,
                          constraints: const BoxConstraints(minHeight: 48),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          filled: true,
                          fillColor: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerLow,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppRadius.x2Large,
                            ),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppRadius.x2Large,
                            ),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppRadius.x2Large,
                            ),
                            borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AppRadius.x2Large,
                            ),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    ValueListenableBuilder(
                      valueListenable: text,
                      builder: (_, value, _) => IconButton(
                        key: const Key('chatSend'),
                        tooltip: l.chatSend,
                        onPressed:
                            canCompose &&
                                validChatContent(
                                  value.text,
                                  hasImage: image != null,
                                )
                            ? _send
                            : null,
                        color: Theme.of(context).colorScheme.primary,
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
