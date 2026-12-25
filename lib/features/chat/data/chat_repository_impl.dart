import 'dart:async';

import 'package:dio/dio.dart';
import 'package:file_selector/file_selector.dart';
import 'package:mime/mime.dart';
import 'package:nexlingo/core/auth/token_manager.dart';
import 'package:nexlingo/core/error/app_error_code.dart';
import 'package:nexlingo/core/error/app_failure.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/core/network/request_options_extension.dart';
import 'package:nexlingo/features/profile/data/profile_avatar_picker.dart';
import 'package:uuid/uuid.dart';

import '../domain/chat.dart';
import 'chat_mapper.dart';

final class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._dio, this._tokens, {ProfileAvatarPicker? picker})
    : _picker = picker ?? ProfileAvatarPicker();
  final Dio _dio;
  final TokenManager _tokens;
  final ProfileAvatarPicker _picker;
  final _requests = <CancelToken>{};
  final _opening = <int, Future<Result<ChatConversation>>>{};
  Future<Result<List<ChatContact>>>? _contactsWork;
  List<ChatContact>? _contacts;
  DateTime? _contactsAt;
  int _generation = 0, _contactsRevision = -1;
  @override
  int get revision => _tokens.sessionRevision;
  @override
  ChatRepository createScope() =>
      ChatRepositoryImpl(_dio, _tokens, picker: _picker);
  @override
  void clearSession() {
    _generation++;
    for (final request in _requests.toList()) {
      request.cancel();
    }
    _requests.clear();
    _opening.clear();
    _contactsWork = null;
    _contacts = null;
    _contactsAt = null;
  }

  static const _expired = AppFailure(
    code: AppErrorCode.sessionExpired,
    message: 'Chat session ended',
  );
  static AppFailure issue(int code) => AppFailure(
    code: AppErrorCode.validation,
    message: 'Chat request rejected',
    cause: ChatIssue(code),
  );

  Future<Result<T>> _call<T>(
    String method,
    String path,
    T Function(Object?) map, {
    Object? data,
    Map<String, dynamic>? query,
    void Function(int, int)? progress,
    ChatUpload? operation,
  }) async {
    final rev = revision, generation = _generation, cancel = CancelToken();
    _requests.add(cancel);
    operation?.onCancel = () => cancel.cancel();
    if (operation?.cancelled == true) cancel.cancel();
    try {
      final response = await _dio.request<Map<String, dynamic>>(
        path,
        data: data,
        queryParameters: query,
        cancelToken: cancel,
        options: Options(
          method: method,
          extra: {
            'privatePayload': true,
            if (method == 'POST' && data is! FormData)
              RequestExtraKeys.allowTokenRefreshRetry: true,
          },
          headers: method == 'POST' && data is! FormData
              ? {
                  'idempotency-key':
                      data is Map && data['clientMessageId'] is String
                      ? data['clientMessageId']
                      : const Uuid().v4(),
                }
              : null,
        ),
        onSendProgress: progress,
      );
      if (rev != revision || generation != _generation) {
        return const Result.failure(_expired);
      }
      final body = response.data;
      if (body?['success'] != true) {
        return Result.failure(
          issue(body?['code'] is int ? body!['code'] as int : 0),
        );
      }
      return Result.success(map(body?['data']));
    } on DioException catch (error) {
      if (rev != revision || generation != _generation || cancel.isCancelled) {
        return const Result.failure(_expired);
      }
      final body = error.response?.data;
      final code = body is Map ? body['code'] : null;
      if (code is int && code >= 9451 && code <= 9466) {
        return Result.failure(issue(code));
      }
      final timeout = {
        DioExceptionType.connectionTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.sendTimeout,
      }.contains(error.type);
      // Do not forward private request/response objects to logs or crash reports.
      return Result.failure(
        AppFailure(
          code: timeout
              ? AppErrorCode.timeout
              : error.type == DioExceptionType.connectionError
              ? AppErrorCode.networkUnavailable
              : error.response?.statusCode == 401
              ? AppErrorCode.unauthorized
              : AppErrorCode.server,
          message: 'Chat transport unavailable',
        ),
      );
    } on Object {
      return const Result.failure(
        AppFailure(
          code: AppErrorCode.parsing,
          message: 'Invalid chat response',
        ),
      );
    } finally {
      _requests.remove(cancel);
      operation?.onCancel = null;
    }
  }

  @override
  Future<Result<List<ChatContact>>> contacts({bool refresh = false}) {
    final generation = _generation;
    if (!refresh &&
        _contacts != null &&
        _contactsRevision == revision &&
        DateTime.now().difference(_contactsAt!) < const Duration(minutes: 2)) {
      return Future.value(Result.success(_contacts!));
    }
    return _contactsWork ??=
        _call(
              'GET',
              '/api/v1/chat/contacts',
              (v) => List<ChatContact>.unmodifiable(
                ChatMapper.list(v).map(ChatMapper.contact),
              ),
            )
            .then((result) {
              if (result.isSuccess && generation == _generation) {
                _contacts = result.dataOrNull;
                _contactsAt = DateTime.now();
                _contactsRevision = revision;
              }
              return result;
            })
            .whenComplete(() {
              if (generation == _generation) _contactsWork = null;
            });
  }

  @override
  Future<Result<bool>> canAccess() => _call(
    'GET',
    '/api/v1/chat/access',
    (value) => ChatMapper.object(value)['canAccess'] as bool,
  );

  List<ChatMessage> _messages(int id, Object? value) {
    final messages = ChatMapper.list(value).map(ChatMapper.message).toList();
    if (messages.any((m) => m.conversationId != id)) {
      throw const FormatException('Conversation mismatch');
    }
    return messages;
  }

  @override
  Future<Result<List<ChatMessage>>> search(int id, String query) => _call(
    'GET',
    '/api/v1/chat/conversations/$id/messages/search',
    (value) => _messages(id, value),
    query: {'q': query.trim()},
  );

  @override
  Future<Result<List<ChatMessage>>> around(int id, int messageId) => _call(
    'GET',
    '/api/v1/chat/conversations/$id/messages/around',
    (value) {
      final messages = _messages(id, ChatMapper.object(value)['messages']);
      if (!messages.any((m) => m.id == messageId)) {
        throw const FormatException('Missing message');
      }
      return messages;
    },
    query: {'messageId': messageId},
  );

  Future<Result<ChatConversation>> _group(
    String method,
    String path,
    Map<String, Object?> data, {
    int? id,
  }) => _call(method, '/api/v1/chat/groups$path', (value) {
    final group = ChatMapper.conversation(value);
    if (!group.isGroup || (id != null && group.id != id)) {
      throw const FormatException('Invalid chat group');
    }
    return group;
  }, data: data);

  @override
  Future<Result<ChatConversation>> createGroup(
    String name,
    List<int> members,
  ) => _group('POST', '', {'name': name.trim(), 'memberIds': members});

  @override
  Future<Result<ChatConversation>> renameGroup(int id, String name) =>
      _group('PATCH', '/$id', {'name': name.trim()}, id: id);

  @override
  Future<Result<ChatConversation>> groupAvatar(int id, String? url) =>
      _group('PATCH', '/$id/avatar', {'avatarUrl': url}, id: id);

  @override
  Future<Result<ChatConversation>> addMembers(int id, List<int> members) =>
      _group('POST', '/$id/members', {'memberIds': members}, id: id);

  @override
  Future<Result<void>> removeMember(int id, int userId) =>
      _call<void>('DELETE', '/api/v1/chat/groups/$id/members/$userId', (_) {});

  @override
  Future<Result<ChatPage>> conversations({int page = 0}) => _call(
    'GET',
    '/api/v1/chat/conversations',
    ChatMapper.page,
    query: {'page': page, 'size': 20},
  );
  @override
  Future<Result<ChatConversation>> conversation(int id) =>
      // A cleared conversation remains accessible to members but is absent from the inbox.
      _call('GET', '/api/v1/chat/conversations/$id', (v) {
        final conversation = ChatMapper.conversation(v);
        if (conversation.id != id) {
          throw const FormatException('Conversation mismatch');
        }
        return conversation;
      });

  @override
  Future<Result<ChatConversation>> open(ChatContact contact) {
    final generation = _generation;
    return _opening[contact.counterpartId] ??=
        (contact.conversationId != null
                ? conversation(contact.conversationId!)
                : !contact.canChat
                ? Future.value(
                    Result<ChatConversation>.failure(
                      issue(
                        contact.cannotChatReason == 'PLAN_REQUIRED'
                            ? 9451
                            : 9452,
                      ),
                    ),
                  )
                : _call<ChatConversation>(
                    'POST',
                    '/api/v1/chat/conversations',
                    (v) {
                      final conversation = ChatMapper.conversation(v);
                      if (conversation.counterpartId != contact.counterpartId) {
                        throw const FormatException('Counterpart mismatch');
                      }
                      return conversation;
                    },
                    data: {'counterpartId': contact.counterpartId},
                  ))
            .whenComplete(() {
              if (generation == _generation) {
                _opening.remove(contact.counterpartId);
              }
            });
  }

  @override
  Future<Result<List<ChatMessage>>> messages(
    int id, {
    int? before,
    int? after,
  }) => _call(
    'GET',
    '/api/v1/chat/conversations/$id/messages',
    (v) {
      final messages = _messages(id, v);
      messages.sort((a, b) => a.id!.compareTo(b.id!));
      return List.unmodifiable(messages);
    },
    query: {'size': 30, 'before': ?before, 'after': ?after},
  );
  @override
  Future<Result<ChatMessage>> send(
    int id, {
    required String clientMessageId,
    String? content,
    String? attachmentUrl,
    ChatAttachment? attachment,
    int? replyToId,
  }) {
    attachmentUrl = attachment?.url ?? attachmentUrl;
    if (!validChatContent(content, hasImage: attachmentUrl != null)) {
      return Future.value(Result.failure(issue(9454)));
    }
    return _call(
      'POST',
      '/api/v1/chat/conversations/$id/messages',
      (v) {
        final message = ChatMapper.message(v);
        if (message.conversationId != id ||
            message.clientMessageId != clientMessageId) {
          throw const FormatException('Message mismatch');
        }
        return message;
      },
      data: {
        'clientMessageId': clientMessageId,
        'content': content,
        'attachmentUrl': attachmentUrl,
        if (attachment != null) ...{
          'attachmentType': attachment.type,
          'attachmentName': attachment.name,
          'attachmentSize': attachment.size,
        },
        'replyToId': ?replyToId,
      },
    );
  }

  @override
  Future<Result<void>> clearConversation(int id) =>
      _call<void>('DELETE', '/api/v1/chat/conversations/$id', (_) {});

  @override
  Future<Result<ChatMessage>> editMessage(int messageId, String content) {
    final text = content.trim();
    if (!validChatEdit(text)) {
      return Future.value(Result.failure(issue(9454)));
    }
    return _changeMessage(messageId, 'PATCH', data: {'content': text});
  }

  @override
  Future<Result<ChatMessage>> recallMessage(int messageId) =>
      _changeMessage(messageId, 'DELETE');

  Future<Result<ChatMessage>> _changeMessage(
    int messageId,
    String method, {
    Map<String, String>? data,
  }) => _call(method, '/api/v1/chat/messages/$messageId', (v) {
    final message = ChatMapper.message(v);
    if (message.id != messageId || message.deleted != (method == 'DELETE')) {
      throw const FormatException('Message update mismatch');
    }
    return message;
  }, data: data);

  @override
  Future<Result<void>> read(int id, int lastReadMessageId) => _call(
    'POST',
    '/api/v1/chat/conversations/$id/read',
    (_) {},
    data: {'lastReadMessageId': lastReadMessageId},
  );
  @override
  Future<Result<int>> unread() => _call(
    'GET',
    '/api/v1/chat/unread-count',
    (v) => ChatMapper.integer(ChatMapper.object(v)['unreadCount']),
  );
  @override
  Future<Result<RealtimeTicket>> ticket() =>
      _call('POST', '/api/v1/realtime/ticket', ChatMapper.ticket);
  @override
  Future<Result<ChatImage?>> chooseImage() async {
    final generation = _generation, rev = revision;
    final result = await _picker.choose();
    if (generation != _generation || rev != revision) {
      return const Result.failure(_expired);
    }
    if (result.isFailure) return Result.failure(result.failureOrNull!);
    final photo = result.dataOrNull;
    return Result.success(
      photo == null ? null : ChatImage(photo.bytes, photo.mimeType),
    );
  }

  @override
  Future<Result<ChatImage?>> chooseFile() async {
    final generation = _generation, rev = revision;
    const allowed = XTypeGroup(
      label: 'Chat',
      extensions: [
        'jpg',
        'jpeg',
        'png',
        'gif',
        'webp',
        'bmp',
        'mp3',
        'mp4',
        'pdf',
        'doc',
        'docx',
        'xls',
        'xlsx',
        'ppt',
        'pptx',
      ],
      mimeTypes: [
        'image/*',
        'audio/mpeg',
        'video/mp4',
        'application/pdf',
        'application/msword',
        'application/vnd.ms-excel',
        'application/vnd.ms-powerpoint',
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        'application/vnd.openxmlformats-officedocument.presentationml.presentation',
      ],
    );
    try {
      final file = await openFile(acceptedTypeGroups: [allowed]);
      if (file == null) return const Result.success(null);
      final name = file.name;
      if (!allowed.extensions!.contains(name.split('.').last.toLowerCase()) ||
          await file.length() > ChatImage.maxBytes) {
        return Result.failure(issue(9458));
      }
      final bytes = await file.readAsBytes();
      if (generation != _generation || rev != revision) {
        return const Result.failure(_expired);
      }
      if (bytes.isEmpty || bytes.length > ChatImage.maxBytes) {
        return Result.failure(issue(9458));
      }
      return Result.success(
        ChatImage(
          bytes,
          lookupMimeType(name) ?? 'application/octet-stream',
          name: name,
        ),
      );
    } on Exception {
      return Result.failure(issue(9458));
    }
  }

  @override
  Future<Result<ChatAttachment>> upload(
    ChatImage image, {
    required void Function(double) onProgress,
    ChatUpload? operation,
  }) {
    if (image.bytes.isEmpty ||
        image.bytes.length > ChatImage.maxBytes ||
        (!image.isImage && image.name == null)) {
      return Future.value(Result.failure(issue(9454)));
    }
    return _call(
      'POST',
      '/api/v1/chat/upload',
      (v) {
        final url = ChatMapper.text(ChatMapper.object(v)['url']);
        final uri = url == null ? null : Uri.tryParse(url);
        if (uri == null ||
            uri.scheme != 'https' ||
            uri.host.isEmpty ||
            uri.userInfo.isNotEmpty) {
          throw const FormatException('Invalid attachment URL');
        }
        final file = ChatMapper.object(v);
        final type = ChatMapper.text(file['type']);
        if (!const {'IMAGE', 'FILE', 'AUDIO', 'VIDEO'}.contains(type)) {
          throw const FormatException('Invalid chat attachment');
        }
        return ChatAttachment(
          url!,
          ChatMapper.text(file['name']) ?? image.name ?? 'image',
          type!,
          ChatMapper.integer(file['size'], min: 1),
        );
      },
      data: FormData.fromMap({
        'file': MultipartFile.fromBytes(
          image.bytes,
          filename:
              image.name ?? 'chat-image.${image.mimeType.split('/').last}',
          contentType: DioMediaType.parse(image.mimeType),
        ),
      }),
      operation: operation,
      progress: (sent, total) {
        if (total > 0 && operation?.cancelled != true) {
          onProgress((sent / total).clamp(0, 1));
        }
      },
    );
  }
}
