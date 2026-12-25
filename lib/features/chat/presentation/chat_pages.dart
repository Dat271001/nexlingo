import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/localization/localization_extension.dart';
import 'package:nexlingo/design_system/foundations/app_motion.dart';
import 'package:nexlingo/design_system/foundations/app_radius.dart';
import 'package:nexlingo/shared/notifications/notifications.dart';
import 'package:nexlingo/shared/widgets/nexlingo_app_bar.dart';
import 'package:nexlingo/shared/widgets/nexlingo_dialog.dart';
import 'package:nexlingo/shared/widgets/nexlingo_refresh_indicator.dart';
import 'package:nexlingo/shared/widgets/nexlingo_skeleton.dart';
import '../domain/chat.dart';
import 'chat_detail_cubit.dart';
import 'chat_group.dart';
import 'chat_inbox_cubit.dart';
import 'chat_message_actions.dart';
import 'chat_search.dart';
import 'chat_widgets.dart';

const chatListPath = '/messages';
String chatDetailPath(int id) => '$chatListPath/$id';
String chatContactPath(int id) => '$chatListPath/teacher/$id';
String chatCourseTeacherPath(int id) => '$chatListPath/course/$id/teacher';

// In-memory only. A restored URL without this handoff uses the normal gate.
final class CheckedChatEntry {
  const CheckedChatEntry._(this.account, this.teacher);
  final String account;
  final ChatCourseTeacherEntry? teacher;
}

mixin _CourseChatNavigation<T extends StatefulWidget> on State<T> {
  bool _opening = false;

  Future<void> openChat({ChatCourseTeacherEntry? teacher}) async {
    final inbox = context.read<ChatInboxCubit>();
    final account = inbox.account;
    if (_opening || account == null) return;
    _opening = true;
    try {
      final access = teacher == null
          ? await inbox.canOpenInbox()
          : await inbox.canEnter();
      if (!mounted ||
          account != inbox.account ||
          inbox.isClosed ||
          ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      final denied = switch (access.failureOrNull?.cause) {
        ChatIssue(code: 9451) => true,
        _ => false,
      };
      if (access.dataOrNull == false || denied) {
        await context.push('/premium');
      } else if (access.isFailure) {
        AppNotification.showError(
          message: chatError(context, access.failureOrNull!),
        );
      } else {
        await context.push(
          teacher == null
              ? chatListPath
              : chatCourseTeacherPath(teacher.courseId),
          extra: CheckedChatEntry._(account, teacher),
        );
        if (mounted && account == inbox.account) {
          unawaited(inbox.refreshUnread());
        }
      }
    } finally {
      _opening = false;
    }
  }
}

class ChatCourseTeacherButton extends StatefulWidget {
  const ChatCourseTeacherButton({
    required this.courseId,
    this.teacherId,
    this.teacherName,
    super.key,
  });
  final int courseId;
  final int? teacherId;
  final String? teacherName;

  @override
  State<ChatCourseTeacherButton> createState() =>
      _ChatCourseTeacherButtonState();
}

class _ChatCourseTeacherButtonState extends State<ChatCourseTeacherButton>
    with _CourseChatNavigation<ChatCourseTeacherButton> {
  void _open() {
    final account = context.read<ChatInboxCubit>().account;
    if (account != null) {
      unawaited(
        openChat(
          teacher: ChatCourseTeacherEntry(
            account,
            courseId: widget.courseId,
            teacherId: widget.teacherId,
            teacherName: widget.teacherName,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => IconButton.filled(
    key: const Key('openCourseTeacherChat'),
    tooltip: context.l10n.chatMessageTeacher,
    onPressed: _open,
    style: IconButton.styleFrom(
      fixedSize: const Size.square(48),
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
      backgroundColor: Theme.of(context).colorScheme.primary,
      elevation: 1,
      shadowColor: Theme.of(context).colorScheme.primary.withValues(alpha: .18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.large),
        side: BorderSide(
          color: Theme.of(context).colorScheme.surface,
          width: 2,
        ),
      ),
    ),
    icon: const Icon(Icons.sms_rounded, size: 24),
  );
}

class ChatInboxButton extends StatefulWidget {
  const ChatInboxButton({
    this.showLabel = false,
    this.floating = false,
    super.key,
  });
  final bool showLabel, floating;
  @override
  State<ChatInboxButton> createState() => _ChatInboxButtonState();
}

class _ChatInboxButtonState extends State<ChatInboxButton>
    with _CourseChatNavigation<ChatInboxButton> {
  @override
  Widget build(BuildContext context) =>
      BlocSelector<ChatInboxCubit, ChatInboxState, int>(
        selector: (state) => state.unread,
        builder: (context, unread) {
          final colors = Theme.of(context).colorScheme;
          final icon = Badge(
            isLabelVisible: unread > 0,
            label: Text(unread > 99 ? '99+' : '$unread'),
            child: Icon(
              widget.floating
                  ? Icons.sms_rounded
                  : Icons.chat_bubble_outline_rounded,
              size: widget.floating ? 28 : null,
            ),
          );
          if (widget.floating) {
            return IconButton.filled(
              key: const Key('openChatInbox'),
              tooltip: context.l10n.chatTitle,
              style: IconButton.styleFrom(
                fixedSize: const Size.square(56),
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                elevation: 3,
                shadowColor: colors.primary.withValues(alpha: .30),
                shape: CircleBorder(
                  side: BorderSide(color: colors.surface, width: 2),
                ),
              ),
              onPressed: openChat,
              icon: icon,
            );
          }
          return widget.showLabel
              ? TextButton.icon(
                  key: const Key('openChatInbox'),
                  onPressed: openChat,
                  icon: icon,
                  label: Text(context.l10n.chatTitle),
                )
              : IconButton(
                  key: const Key('openChatInbox'),
                  tooltip: context.l10n.chatTitle,
                  onPressed: openChat,
                  icon: icon,
                );
        },
      );
}

class ChatConversationsPage extends StatefulWidget {
  const ChatConversationsPage({this.entry, super.key});
  final CheckedChatEntry? entry;
  @override
  State<ChatConversationsPage> createState() => _ChatConversationsPageState();
}

class _ChatConversationsPageState extends State<ChatConversationsPage> {
  bool opening = false;
  bool upgrading = false;
  bool checkingAccess = true;
  bool accessFailed = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_enter());
    });
  }

  Future<void> _enter() async {
    final inbox = context.read<ChatInboxCubit>(),
        account = context.read<ChatInboxCubit>().account;
    setState(() {
      checkingAccess = true;
      accessFailed = false;
    });
    final result =
        (widget.entry != null && widget.entry!.account == account) ||
            inbox.state.conversations.isNotEmpty
        ? const Result<bool>.success(true)
        : await inbox.canOpenInbox();
    if (!mounted ||
        account != inbox.account ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final issue = result.failureOrNull?.cause;
    if (result.dataOrNull == false ||
        (issue is ChatIssue && issue.code == 9451)) {
      context.pushReplacement('/premium');
      return;
    }
    setState(() {
      checkingAccess = false;
      accessFailed = result.isFailure;
    });
    if (result.isFailure) {
      AppNotification.showError(
        message: chatError(context, result.failureOrNull!),
      );
      return;
    }
    if (!inbox.state.loading) unawaited(inbox.load());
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

  void _open(ChatThread thread) {
    if (opening || upgrading || ModalRoute.isCurrentOf(context) != true) return;
    final inbox = context.read<ChatInboxCubit>();
    final account = inbox.account;
    if (account == null) return;
    // Contact resolution may replace the route. Guard only the push frame.
    opening = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => opening = false);
    final conversation = thread.conversation;
    final id = conversation?.id ?? thread.contact?.conversationId;
    if (id != null) {
      unawaited(
        context
            .push<void>(
              chatDetailPath(id),
              extra: conversation == null
                  ? null
                  : ChatConversationEntry(account, conversation),
            )
            .then((_) {
              if (mounted && inbox.account == account && !inbox.state.loading) {
                inbox.changed();
              }
            }),
      );
    } else {
      final contact = thread.contact!;
      unawaited(
        context.push<void>(
          chatContactPath(contact.counterpartId),
          extra: ChatContactEntry(account, contact),
        ),
      );
    }
  }

  Future<void> _clearConversation(ChatConversation conversation) async {
    if (opening || upgrading) return;
    final inbox = context.read<ChatInboxCubit>();
    final account = inbox.account;
    if (account == null) return;
    final l = context.l10n;
    var failed = false;
    await showNexLingoDialog(
      context: context,
      icon: Icons.delete_outline,
      title: l.chatClearConversation,
      message: l.chatClearPrompt(conversation.counterpartName),
      primaryKey: const Key('chatClearConfirm'),
      primaryLabel: l.chatClearConversation,
      secondaryKey: const Key('chatClearCancel'),
      secondaryLabel: l.profileCancel,
      destructive: true,
      onPrimary: () async {
        if (!mounted || account != inbox.account) return true;
        failed = !await inbox.clearConversation(conversation.id);
        return true;
      },
    );
    if (mounted && failed && account == inbox.account) {
      AppNotification.showError(message: l.chatClearFailed);
    }
  }

  void _failure(ChatInboxState state) {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final failure = state.failure ?? state.contactsFailure;
    if (failure == null) return;
    if (failure.cause case ChatIssue(code: 9451)) {
      // New-contact eligibility must not hide authorized conversation history.
      if (state.failure == null && state.conversations.isNotEmpty) return;
      unawaited(_upgrade());
    } else {
      AppNotification.showError(message: chatError(context, failure));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: nexLingoAppBar(
      context,
      title: Text(context.l10n.chatTitle),
      actions: [
        if (!checkingAccess &&
            !accessFailed &&
            context.read<ChatInboxCubit>().canCreateGroup)
          IconButton(
            tooltip: context.l10n.chatCreateGroup,
            icon: const Icon(Icons.group_add_outlined),
            onPressed: () async {
              final inbox = context.read<ChatInboxCubit>();
              final account = inbox.account;
              final group = await editChatGroup(
                context,
                inbox.repository,
                contacts: inbox.state.contacts,
              );
              if (!mounted || account != inbox.account || group == null) return;
              inbox.changed();
              _open(ChatThread(conversation: group));
            },
          ),
      ],
    ),
    body: BlocConsumer<ChatInboxCubit, ChatInboxState>(
      buildWhen: (a, b) =>
          a.conversations != b.conversations ||
          a.contacts != b.contacts ||
          a.loading != b.loading ||
          a.loadingContacts != b.loadingContacts ||
          a.failure != b.failure ||
          a.contactsFailure != b.contactsFailure,
      listenWhen: (a, b) =>
          a.failure != b.failure || a.contactsFailure != b.contactsFailure,
      listener: (_, state) => _failure(state),
      builder: (context, state) {
        if (checkingAccess) return const NexLingoSkeleton(rows: 5);
        if (accessFailed) {
          return Center(
            child: TextButton.icon(
              onPressed: _enter,
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.vocabRetry),
            ),
          );
        }
        final threads = state.loading && !state.loaded
            ? <ChatThread>[]
            : state.threads;
        final indices = {
          for (var i = 0; i < threads.length; i++) ValueKey(threads[i].key): i,
        };
        return NexLingoRefreshIndicator(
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
              key: const PageStorageKey('chatInboxList'),
              findChildIndexCallback: (key) => indices[key],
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
                      child: state.loadingMore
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
                  key: ValueKey(thread.key),
                  thread: thread,
                  onTap: () => _open(thread),
                  onLongPress: thread.conversation == null
                      ? null
                      : () => _clearConversation(thread.conversation!),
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
    this.onTap,
    this.onLongPress,
    super.key,
  });
  final ChatThread thread;
  final VoidCallback? onTap, onLongPress;
  @override
  Widget build(BuildContext context) {
    final c = thread.conversation, theme = Theme.of(context);
    final unread = c?.unreadCount ?? 0;
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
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
                        if (c?.isGroup == true) ...[
                          Icon(
                            Icons.groups_outlined,
                            size: 19,
                            color: theme.colorScheme.primary,
                            semanticLabel: context.l10n.chatGroup,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            thread.name.isEmpty
                                ? context.l10n.chatGroup
                                : thread.name,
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
                        if (unread > 0) ...[
                          const SizedBox(width: 10),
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

class ChatContactPage extends StatefulWidget {
  const ChatContactPage({required ChatContactEntry this.entry, super.key})
    : courseTeacherEntry = null,
      checked = null;
  const ChatContactPage.courseTeacher({
    required ChatCourseTeacherEntry entry,
    this.checked,
    super.key,
  }) : courseTeacherEntry = entry,
       entry = null;
  final ChatContactEntry? entry;
  final ChatCourseTeacherEntry? courseTeacherEntry;
  final CheckedChatEntry? checked;

  @override
  State<ChatContactPage> createState() => _ChatContactPageState();
}

class _ChatContactPageState extends State<ChatContactPage> {
  bool loading = true;
  String? error;
  ChatConversation? _conversation;
  final _pendingText = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_open());
    });
  }

  Future<void> _open() async {
    final inbox = context.read<ChatInboxCubit>();
    final entry = widget.entry;
    final teacherEntry = widget.courseTeacherEntry;
    final account = entry?.accountId ?? teacherEntry!.accountId;
    bool current() =>
        mounted &&
        account == inbox.account &&
        ModalRoute.of(context)?.isCurrent == true;
    if (!mounted || !current()) return;
    setState(() {
      loading = true;
      error = null;
    });
    Result<ChatConversation> result;
    if (teacherEntry != null) {
      final contact = await inbox.courseTeacher(
        teacherEntry.teacherId,
        accessChecked:
            widget.checked?.account == inbox.account &&
            widget.checked?.teacher == teacherEntry,
      );
      if (!mounted || !current()) return;
      result = contact.isFailure
          ? Result.failure(contact.failureOrNull!)
          : await inbox.openThread(ChatThread(contact: contact.dataOrNull!));
    } else {
      result = await inbox.openThread(ChatThread(contact: entry!.contact));
    }
    if (!mounted || !current()) return;
    final conversation = result.dataOrNull;
    if (conversation != null) {
      if (teacherEntry != null) {
        setState(() {
          _conversation = conversation;
          loading = false;
        });
      } else {
        inbox.changed();
        context.pushReplacement(
          chatDetailPath(conversation.id),
          extra: ChatConversationEntry(account, conversation),
        );
      }
    } else if (result.failureOrNull?.cause case ChatIssue(code: 9451)) {
      context.pushReplacement('/premium');
    } else {
      setState(() {
        loading = false;
        error = chatError(context, result.failureOrNull!);
      });
    }
  }

  @override
  void dispose() {
    _pendingText.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ChatInboxCubit, ChatInboxState>(
        builder: (context, _) {
          final account =
              widget.entry?.accountId ?? widget.courseTeacherEntry!.accountId;
          final inbox = context.read<ChatInboxCubit>();
          final current = account == inbox.account;
          final courseEntry = widget.courseTeacherEntry;
          final conversation = _conversation;
          if (current && conversation != null) {
            return ChatDetailPage(
              key: ValueKey((account, conversation.id)),
              repository: inbox.repository,
              realtime: inbox.realtime,
              conversationId: conversation.id,
              userId: int.parse(account),
              initialConversation: conversation,
              onChanged: inbox.changed,
            );
          }
          final body = loading
              ? const NexLingoSkeleton(rows: 4)
              : AppErrorFeedback(
                  message: error,
                  errorIdentity: error,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: TextButton.icon(
                        onPressed: _open,
                        icon: const Icon(Icons.refresh),
                        label: Text(context.l10n.vocabRetry),
                      ),
                    ),
                  ),
                );
          return Scaffold(
            backgroundColor: courseEntry == null
                ? null
                : Theme.of(context).colorScheme.surfaceContainerLow,
            appBar: courseEntry != null
                ? chatConversationAppBar(
                    context,
                    name: current ? courseEntry.teacherName : null,
                  )
                : nexLingoAppBar(
                    context,
                    title: Text(
                      current
                          ? widget.entry!.contact.fullName
                          : context.l10n.chatTitle,
                    ),
                  ),
            body: !current
                ? const SizedBox.shrink()
                : courseEntry == null
                ? body
                : SafeArea(
                    top: false,
                    child: Column(
                      children: [
                        Expanded(child: body),
                        ChatComposer(controller: _pendingText, enabled: false),
                      ],
                    ),
                  ),
          );
        },
      );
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
  ChatMessage? reply;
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
    if (reply != null) {
      reply = state.messages
          .where((m) => m.id == reply!.id && m.actionable)
          .firstOrNull;
    }
    if (state.conversation == null && !state.loading) {
      reply = null;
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
    final file = await showChatAttachmentPicker(context);
    if (!mounted) return;
    if (file == null || cubit.state.conversation?.canSend != true) {
      setState(() => choosing = false);
      return;
    }
    final result = file
        ? await cubit.repository.chooseFile()
        : await cubit.repository.chooseImage();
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
    if (text.text.trim().isEmpty && image == null) return;
    if (cubit.send(text.text, image: image, replyTo: reply)) {
      reply = null;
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
      final latestOwnIndex = state.messages.lastIndexWhere(
        (message) => message.mine && !message.isSystem,
      );
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
        appBar: chatConversationAppBar(
          context,
          name: c?.counterpartName,
          avatar: c?.counterpartAvatar,
          actions: [
            if (c != null)
              IconButton(
                tooltip: l.chatSearch,
                icon: const Icon(Icons.search),
                onPressed: () => showChatSearch(context, cubit),
              ),
            if (c != null && c.isGroup)
              IconButton(
                tooltip: l.chatMembers,
                icon: const Icon(Icons.group_outlined),
                onPressed: () async {
                  final left = await showChatGroup(context, cubit);
                  if (!left ||
                      !context.mounted ||
                      ModalRoute.isCurrentOf(context) != true) {
                    return;
                  }
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(chatListPath);
                  }
                },
              ),
          ],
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
                                  showStatus:
                                      m.mine &&
                                      index ==
                                          state.messages.length -
                                              1 -
                                              latestOwnIndex,
                                  senderName:
                                      !m.mine && m.senderId == c.counterpartId
                                      ? c.counterpartName
                                      : null,
                                  senderAvatar:
                                      !m.mine && m.senderId == c.counterpartId
                                      ? c.counterpartAvatar
                                      : null,
                                  message: m,
                                  onLongPress: () => showChatMessageActions(
                                    context,
                                    cubit,
                                    m,
                                    onReply: (message) {
                                      if (mounted) {
                                        setState(() => reply = message);
                                      }
                                    },
                                  ),
                                  onReplyTap: m.replyTo == null
                                      ? null
                                      : () => showChatSearch(
                                          context,
                                          cubit,
                                          target: m.replyTo!.id,
                                        ),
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
                            AppMotion.scrollTo(context, scroll, 0);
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
              if (reply != null && canCompose)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.reply),
                  title: Text(
                    reply!.senderName ?? l.chatReply,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    reply!.content ?? reply!.attachmentName ?? l.chatImage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    tooltip: l.profileCancel,
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => reply = null),
                  ),
                ),
              if (image != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      if (!image!.isImage)
                        Expanded(
                          child: Text(
                            image!.name!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        )
                      else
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
                        tooltip: l.chatRemoveAttachment,
                        onPressed: () => setState(() => image = null),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
              ChatComposer(
                controller: text,
                enabled: canCompose,
                hasAttachment: image != null,
                onAttach: canCompose && !choosing ? _pick : null,
                onSend: _send,
              ),
            ],
          ),
        ),
      );
    },
  );
}
