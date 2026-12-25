import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nexlingo/core/config/platform_features.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/premium/domain/billing_models.dart';
import 'package:nexlingo/features/premium/domain/billing_repository.dart';
import '../domain/chat.dart';

final class ChatThread {
  const ChatThread({this.conversation, this.contact});
  final ChatConversation? conversation;
  final ChatContact? contact;
  int? get counterpartId =>
      conversation?.counterpartId ?? contact?.counterpartId;
  String get key => conversation?.isGroup == true
      ? 'group-${conversation!.id}'
      : 'teacher-$counterpartId';
  String get name => conversation?.counterpartName ?? contact!.fullName;
  String? get avatar => conversation?.counterpartAvatar ?? contact?.avatarUrl;
}

final class ChatInboxState {
  const ChatInboxState({
    this.conversations = const [],
    this.contacts = const [],
    this.unread = 0,
    this.loading = false,
    this.loadingMore = false,
    this.loadingContacts = false,
    this.loaded = false,
    this.contactsLoaded = false,
    this.hasMore = false,
    this.page = -1,
    this.failure,
    this.contactsFailure,
  });
  final List<ChatConversation> conversations;
  final List<ChatContact> contacts;
  final int unread, page;
  final bool loading,
      loadingMore,
      loadingContacts,
      loaded,
      contactsLoaded,
      hasMore;
  final AppFailure? failure, contactsFailure;
  List<ChatThread> get threads {
    final contactsById = {
      for (final contact in contacts) contact.counterpartId: contact,
    };
    final seen = <int>{};
    return [
      for (final conversation in conversations)
        if (conversation.isGroup || seen.add(conversation.counterpartId!))
          ChatThread(
            conversation: conversation,
            contact: contactsById[conversation.counterpartId],
          ),
      for (final contact in contacts)
        if (seen.add(contact.counterpartId)) ChatThread(contact: contact),
    ];
  }

  ChatInboxState copy({
    List<ChatConversation>? conversations,
    List<ChatContact>? contacts,
    int? unread,
    bool? loading,
    bool? loadingMore,
    bool? loadingContacts,
    bool? loaded,
    bool? contactsLoaded,
    bool? hasMore,
    int? page,
    AppFailure? failure,
    AppFailure? contactsFailure,
    bool clearContactsFailure = false,
  }) => ChatInboxState(
    conversations: conversations ?? this.conversations,
    contacts: contacts ?? this.contacts,
    unread: unread ?? this.unread,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    loadingContacts: loadingContacts ?? this.loadingContacts,
    loaded: loaded ?? this.loaded,
    contactsLoaded: contactsLoaded ?? this.contactsLoaded,
    hasMore: hasMore ?? this.hasMore,
    page: page ?? this.page,
    failure: failure,
    contactsFailure: clearContactsFailure
        ? contactsFailure
        : contactsFailure ?? this.contactsFailure,
  );
}

final class ChatInboxCubit extends Cubit<ChatInboxState> {
  ChatInboxCubit(this.repository, this.realtime, {this.billing})
    : super(const ChatInboxState()) {
    _subscription = realtime.events.listen(_event);
  }
  final ChatRepository repository;
  final ChatRealtime realtime;
  final BillingRepository? billing;
  late final StreamSubscription<ChatEvent> _subscription;
  String? account;
  bool canCreateGroup = false;
  int _generation = 0;
  int _listRevision = 0;
  final _clearing = <int>{};
  bool _counting = false, _countAgain = false, _refreshAgain = false;
  Timer? _refreshTimer;
  Future<void>? _load;
  Future<Result<bool>>? _access;
  final _connectionOwners = <Object>{};
  Timer? _connectionRelease;

  void Function() retainConnection() {
    final owner = Object();
    if (isClosed) return () {};
    _connectionRelease?.cancel();
    _connectionOwners.add(owner);
    realtime.setEnabled(true);
    return () {
      if (!_connectionOwners.remove(owner) || isClosed) return;
      if (_connectionOwners.isEmpty) {
        _connectionRelease = Timer(const Duration(milliseconds: 150), () {
          if (!isClosed && _connectionOwners.isEmpty) {
            realtime.setEnabled(false);
          }
        });
      }
    };
  }

  void bind(String? accountId, {String? role}) {
    canCreateGroup =
        accountId != null && (role == 'TEACHER' || role == 'ADMIN');
    if (accountId == account || isClosed) return;
    _generation++;
    _connectionRelease?.cancel();
    _connectionOwners.clear();
    realtime.setEnabled(false);
    account = accountId;
    _clearing.clear();
    _load = null;
    _access = null;
    _counting = false;
    _refreshAgain = false;
    _countAgain = false;
    _refreshTimer?.cancel();
    repository.clearSession();
    emit(const ChatInboxState());
    realtime.bind(accountId);
    if (accountId != null && PlatformFeatures.userMessaging) {
      unawaited(refreshUnread());
    }
  }

  bool _current(int generation) =>
      !isClosed && account != null && generation == _generation;

  Future<Result<bool>> canOpenInbox() async {
    final generation = _generation;
    final entry = canCreateGroup
        ? const Result<bool>.success(true)
        : await canEnter();
    if (!_current(generation) || entry.dataOrNull != false) return entry;
    // Former subscribers can still read their own history.
    return repository.canAccess();
  }

  Future<Result<bool>> canEnter() {
    if (account == null || isClosed) {
      return Future.value(
        const Result.failure(
          AppFailure(
            code: AppErrorCode.sessionExpired,
            message: 'Chat session ended',
          ),
        ),
      );
    }
    final generation = _generation;
    return _access ??= _checkAccess(generation).whenComplete(() {
      if (_current(generation)) _access = null;
    });
  }

  Future<Result<bool>> _checkAccess(int generation) async {
    if (billing != null) {
      final result = await billing!.currentPlan();
      if (!_current(generation)) {
        return const Result.failure(
          AppFailure(
            code: AppErrorCode.sessionExpired,
            message: 'Chat session ended',
          ),
        );
      }
      return result.fold(
        onSuccess: (plan) => Result.success(plan == BillingPlan.proMax),
        onFailure: Result.failure,
      );
    }
    // Legacy hosts without billing still rely on the backend chat gate.
    final result = await repository.contacts(refresh: true);
    if (!_current(generation)) {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.sessionExpired,
          message: 'Chat session ended',
        ),
      );
    }
    if (result.failureOrNull?.cause case ChatIssue(code: 9451)) {
      return const Result.success(false);
    }
    return result.fold(
      onSuccess: (contacts) => Result.success(
        !contacts.any((c) => c.cannotChatReason == 'PLAN_REQUIRED'),
      ),
      onFailure: Result.failure,
    );
  }

  Future<Result<ChatContact>> courseTeacher(
    int? teacherId, {
    bool accessChecked = false,
  }) async {
    final generation = _generation;
    final access = accessChecked
        ? const Result<bool>.success(true)
        : await canEnter();
    if (!_current(generation)) {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.sessionExpired,
          message: 'Chat session ended',
        ),
      );
    }
    if (access.isFailure) return Result.failure(access.failureOrNull!);
    if (access.dataOrNull != true) {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Chat plan required',
          cause: ChatIssue(9451),
        ),
      );
    }
    if (teacherId == null || teacherId <= 0) {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Course teacher unavailable',
        ),
      );
    }
    final result = await repository.contacts(refresh: true);
    if (!_current(generation)) {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.sessionExpired,
          message: 'Chat session ended',
        ),
      );
    }
    if (result.isFailure) return Result.failure(result.failureOrNull!);
    for (final contact in result.dataOrNull!) {
      if (contact.counterpartId == teacherId) return Result.success(contact);
    }
    return const Result.failure(
      AppFailure(
        code: AppErrorCode.validation,
        message: 'Course teacher unavailable',
      ),
    );
  }

  Future<Result<ChatConversation>> openThread(ChatThread thread) async {
    final generation = _generation;
    if (!_current(generation)) {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.sessionExpired,
          message: 'Chat session ended',
        ),
      );
    }
    if (thread.conversation case final conversation?) {
      return Result.success(conversation);
    }
    final contact = thread.contact!;
    if (contact.cannotChatReason == 'PLAN_REQUIRED') {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Chat plan required',
          cause: ChatIssue(9451),
        ),
      );
    }
    if (!contact.canChat && contact.conversationId == null) {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.validation,
          message: 'Chat not allowed',
          cause: ChatIssue(9452),
        ),
      );
    }
    final result = await repository.open(contact);
    if (!_current(generation)) {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.sessionExpired,
          message: 'Chat session ended',
        ),
      );
    }
    if (result.isSuccess &&
        result.dataOrNull!.counterpartId != thread.counterpartId) {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.parsing,
          message: 'Invalid teacher conversation',
        ),
      );
    }
    return result;
  }

  Future<bool> clearConversation(int id) async {
    final generation = _generation;
    if (!_current(generation) ||
        !state.conversations.any((c) => c.id == id) ||
        !_clearing.add(id)) {
      return false;
    }
    try {
      final result = await repository.clearConversation(id);
      if (!_current(generation) || result.isFailure) return false;
      _listRevision++;
      final removed = state.conversations.where((c) => c.id == id).firstOrNull;
      emit(
        state.copy(
          conversations: List.unmodifiable(
            state.conversations.where((c) => c.id != id),
          ),
          unread: (state.unread - (removed?.unreadCount ?? 0)).clamp(
            0,
            state.unread,
          ),
        ),
      );
      changed();
      return true;
    } finally {
      if (_current(generation)) _clearing.remove(id);
    }
  }

  Future<void> load({bool more = false}) {
    if (_load != null) {
      if (!more) _refreshAgain = true;
      return _load!;
    }
    if (account == null || (more && !state.hasMore)) return Future.value();
    final generation = _generation;
    final work = _loadPage(more, generation);
    _load = work.whenComplete(() {
      if (!_current(generation)) return;
      _load = null;
      if (_refreshAgain) {
        _refreshAgain = false;
        unawaited(load());
      }
    });
    return _load!;
  }

  Future<void> _loadPage(bool more, int generation) async {
    final revision = _listRevision;
    final lastLoadedPage = more
        ? state.page + 1
        : state.page < 0
        ? 0
        : state.page;
    var next = more ? state.page + 1 : 0;
    final items = more ? [...state.conversations] : <ChatConversation>[];
    emit(state.copy(loading: true, loadingMore: more));
    ChatPage page;
    while (true) {
      final result = await repository.conversations(page: next);
      if (!_current(generation)) return;
      // A page started before DELETE may still include the cleared preview.
      if (revision != _listRevision) {
        emit(state.copy(loading: false, loadingMore: false));
        return;
      }
      if (result.isFailure) {
        emit(
          state.copy(
            loading: false,
            loadingMore: false,
            failure: result.failureOrNull,
          ),
        );
        return;
      }
      page = result.dataOrNull!;
      items.addAll(page.items);
      if (!page.hasMore || next >= lastLoadedPage || page.page != next) break;
      next++;
    }
    final seen = <int>{};
    emit(
      state.copy(
        conversations: List.unmodifiable(items.where((c) => seen.add(c.id))),
        loading: false,
        loadingMore: false,
        loaded: true,
        page: page.page,
        hasMore: page.hasMore,
      ),
    );
  }

  Future<void> loadContacts({bool refresh = false}) async {
    if (account == null ||
        state.loadingContacts ||
        (!refresh && state.contactsLoaded)) {
      return;
    }
    final generation = _generation;
    emit(state.copy(loadingContacts: true, clearContactsFailure: true));
    final result = await repository.contacts(refresh: refresh);
    if (_current(generation)) {
      emit(
        state.copy(
          loadingContacts: false,
          contactsLoaded: result.isSuccess || state.contactsLoaded,
          contacts: result.dataOrNull,
          contactsFailure: result.failureOrNull,
          clearContactsFailure: true,
        ),
      );
    }
  }

  Future<void> refreshUnread() async {
    if (account == null || isClosed) return;
    if (_counting) {
      _countAgain = true;
      return;
    }
    final generation = _generation;
    _counting = true;
    final result = await repository.unread();
    if (!_current(generation)) return;
    _counting = false;
    if (result.isSuccess && result.dataOrNull != state.unread) {
      emit(state.copy(unread: result.dataOrNull, failure: state.failure));
    }
    if (_countAgain) {
      _countAgain = false;
      unawaited(refreshUnread());
    }
  }

  void changed() {
    // Tutor shares the authenticated socket even when peer chat is disabled.
    if (!PlatformFeatures.userMessaging) return;
    _refreshTimer?.cancel();
    _refreshTimer = Timer(const Duration(milliseconds: 180), () {
      if (account == null || isClosed) return;
      unawaited(refreshUnread());
      if (state.loaded || state.loading || state.failure != null) {
        unawaited(load());
      }
    });
  }

  void _event(ChatEvent event) {
    if (event is ChatReadEvent && event.userId.toString() != account) return;
    if (event is ChatMessageEvent ||
        event is ChatReadEvent ||
        event is ChatRefreshEvent ||
        event is ChatConnectionEvent && event.connected) {
      changed();
    }
  }

  @override
  Future<void> close() async {
    _generation++;
    _connectionRelease?.cancel();
    realtime.setEnabled(false);
    _refreshTimer?.cancel();
    await _subscription.cancel();
    await super.close();
  }
}
