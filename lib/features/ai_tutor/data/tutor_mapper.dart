import '../domain/tutor.dart';

abstract final class TutorMapper {
  static int count(Object? value) => value is int && value >= 0
      ? value
      : throw const FormatException('Invalid tutor count');
  static TutorConfig config(Object? value) {
    final j = object(value), a = object(j['attachment']);
    if (j['enabled'] is! bool || !j.containsKey('dailyLimit')) {
      throw const FormatException('Invalid tutor configuration');
    }
    return TutorConfig(
      enabled: j['enabled'] as bool,
      maxMessageChars: id(j['maxMessageChars']),
      dailyLimit: j['dailyLimit'] == null ? null : count(j['dailyLimit']),
      attachment: TutorAttachmentPolicy(
        fileTypes: List.unmodifiable(list(a['fileTypes']).cast<String>()),
        maxBytes: count(a['maxBytes']),
        maxPerConversation: count(a['maxPerConversation']),
        retentionDays: count(a['retentionDays']),
      ),
    );
  }

  static TutorUsage? usage(Object? value) {
    final j = object(value);
    final feature = list(j['features'] ?? const [])
        .whereType<Map<String, dynamic>>()
        .where((f) => f['feature'] == 'TUTOR_DAILY')
        .firstOrNull;
    if (feature == null) return null;
    if (!feature.containsKey('limit')) {
      throw const FormatException('Missing tutor allowance');
    }
    return TutorUsage(
      limit: feature['limit'] == null ? null : count(feature['limit']),
      used: count(feature['used']),
      remaining: feature['remaining'] == null
          ? null
          : count(feature['remaining']),
      resetAt: date(feature['resetAt'] ?? j['resetAt']),
    );
  }

  static TutorLocationUnit unit(Object? value) => switch (value) {
    'PAGE' => TutorLocationUnit.page,
    'SLIDE' => TutorLocationUnit.slide,
    'SHEET' => TutorLocationUnit.sheet,
    'SECTION' => TutorLocationUnit.section,
    _ => TutorLocationUnit.unknown,
  };
  static TutorQuestionContext? questionContext(Object? value) {
    if (value is! Map || value['type'] != 'EXERCISE_RESULT') return null;
    final attempt = optionalId(value['attemptId']),
        item = optionalId(value['itemId']);
    return attempt == null || item == null
        ? null
        : TutorQuestionContext(attemptId: attempt, itemId: item);
  }

  static Map<String, dynamic> object(Object? value) =>
      value is Map<String, dynamic>
      ? value
      : throw const FormatException('Invalid tutor object');
  static int id(Object? value) =>
      optionalId(value) ??
      (throw const FormatException('Invalid tutor identity'));
  static int? optionalId(Object? value) =>
      value is int && value > 0 ? value : null;
  static String? text(Object? value) => value is String ? value : null;
  static DateTime? date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
  static List<dynamic> list(Object? value) =>
      value is List ? value : throw const FormatException('Invalid tutor list');
  static TutorMessageStatus status(Object? value) => switch (value) {
    'STREAMING' => TutorMessageStatus.streaming,
    'COMPLETED' => TutorMessageStatus.completed,
    'CANCELLED' => TutorMessageStatus.cancelled,
    'FAILED' => TutorMessageStatus.failed,
    _ => TutorMessageStatus.unknown,
  };
  static TutorDocumentStatus documentStatus(Object? value) => switch (value) {
    'PENDING' => TutorDocumentStatus.pending,
    'PROCESSING' => TutorDocumentStatus.processing,
    'READY' => TutorDocumentStatus.ready,
    'NO_TEXT' => TutorDocumentStatus.noText,
    'FAILED' => TutorDocumentStatus.failed,
    _ => TutorDocumentStatus.unknown,
  };
  static TutorDocument document(Object? value) {
    final j = object(value);
    return TutorDocument(
      id: id(j['id']),
      title: text(j['title']) ?? '',
      status: documentStatus(j['status']),
      kind: text(j['kind']),
      fileType: text(j['fileType']),
      materialId: optionalId(j['materialId']),
      courseId: optionalId(j['courseId']),
      conversationId: optionalId(j['conversationId']),
      pageCount: optionalId(j['pageCount']),
      truncated: j['truncated'] == true,
      hasSummary: j['hasSummary'] == true,
      expiresAt: date(j['expiresAt']),
    );
  }

  static TutorConversation conversation(Object? value) {
    final j = object(value);
    return TutorConversation(
      id: id(j['id']),
      title: text(j['title']),
      document: j['document'] == null ? null : document(j['document']),
      attachments: list(j['attachments'] ?? []).map(document).toList(),
      createdAt: date(j['createdAt']),
      updatedAt: date(j['updatedAt']),
      documentRemoved: j['documentRemoved'] == true,
    );
  }

  static TutorConversationPage page(Object? value) {
    final j = object(value), page = j['currentPage'], pages = j['totalPages'];
    if (page is! int ||
        pages is! int ||
        page < 0 ||
        pages < 0 ||
        (pages == 0 ? page != 0 : page >= pages)) {
      throw const FormatException('Invalid tutor pagination');
    }
    return TutorConversationPage(
      List.unmodifiable(list(j['content']).map(conversation)),
      page,
      pages,
    );
  }

  static List<TutorCitation> citations(Object? value) {
    if (value is! List) return const [];
    final result = <TutorCitation>[];
    final seen = <int>{};
    for (final item in value) {
      if (item is! Map) continue;
      final n = optionalId(item['n']), sourceId = optionalId(item['sourceId']);
      final type = text(item['sourceType']), title = text(item['title']);
      if (n == null ||
          sourceId == null ||
          type == null ||
          title == null ||
          !seen.add(n)) {
        continue;
      }
      result.add(
        TutorCitation(
          number: n,
          sourceId: sourceId,
          sourceType: type,
          title: title,
          courseId: optionalId(item['courseId']),
          page: optionalId(item['page']),
          unit: unit(item['unit']),
        ),
      );
    }
    return List.unmodifiable(result);
  }

  static List<TutorAction> actions(Object? value) {
    if (value is! List) return const [];
    return List.unmodifiable(
      value.whereType<Map<Object?, Object?>>().map((item) {
        final identity = optionalId(item['id']),
            type = text(item['type']),
            label = text(item['label']);
        if (identity == null || type == null || label == null) return null;
        return TutorAction(
          type: type,
          id: identity,
          label: label,
          courseId: optionalId(item['courseId']),
          page: optionalId(item['page']),
          unit: unit(item['unit']),
        );
      }).whereType<TutorAction>(),
    );
  }

  static TutorMessage message(Object? value) {
    final j = object(value);
    return TutorMessage(
      id: id(j['id']),
      conversationId: id(j['conversationId']),
      role: switch (j['role']) {
        'USER' => TutorRole.user,
        'ASSISTANT' => TutorRole.assistant,
        _ => TutorRole.unknown,
      },
      status: status(j['status']),
      content: text(j['content']) ?? '',
      mode: switch (j['mode']) {
        'ASK' => TutorMessageMode.ask,
        'SUMMARY' => TutorMessageMode.summary,
        _ => TutorMessageMode.unknown,
      },
      documentId: optionalId(j['documentId']),
      createdAt: date(j['createdAt']),
      citations: citations(j['citations']),
      actions: actions(j['actions']),
      context: questionContext(j['context']),
    );
  }

  static TutorSendReceipt receipt(Object? value) {
    final j = object(value);
    final user = id(j['userMessageId']),
        assistant = id(j['assistantMessageId']);
    if (user == assistant) throw const FormatException('Invalid message pair');
    return TutorSendReceipt(user, assistant, status(j['status']));
  }

  static Map<String, dynamic> request(TutorSendRequest value) => {
    'clientMessageId': value.clientMessageId,
    'mode': value.mode == TutorMessageMode.summary ? 'SUMMARY' : 'ASK',
    if (value.content != null) 'content': value.content,
    if (value.documentId != null) 'documentId': value.documentId,
    if (value.context case final c?)
      'context': {
        'type': 'EXERCISE_RESULT',
        'attemptId': c.attemptId,
        'itemId': c.itemId,
      },
  };
  static TutorEvent? event(String type, Object? value) {
    try {
      final j = object(value);
      final conversationId = optionalId(j['conversationId']);
      if (j['conversationId'] != null && conversationId == null) return null;
      if (type == 'tutor.document') {
        return TutorDocumentChanged(
          id(j['documentId']),
          conversationId: conversationId,
        );
      }
      final messageId = id(j['messageId']);
      return switch (type) {
        'tutor.delta' when j['text'] is String => TutorDelta(
          messageId,
          id(j['seq']),
          j['text'] as String,
          conversationId: conversationId,
        ),
        'tutor.citations' => TutorCitations(
          messageId,
          citations(j['items']),
          conversationId: conversationId,
        ),
        'tutor.actions' => TutorActions(
          messageId,
          actions(j['items']),
          conversationId: conversationId,
        ),
        'tutor.done' => TutorDone(
          messageId,
          status(j['status']),
          text(j['content']),
          conversationId: conversationId,
          citations: j.containsKey('citations')
              ? citations(j['citations'])
              : null,
          actions: j.containsKey('actions') ? actions(j['actions']) : null,
        ),
        'tutor.error' => TutorError.scoped(
          messageId,
          j['code'] is int ? j['code'] as int : 9504,
          text(j['content']),
          conversationId: conversationId,
        ),
        _ => null,
      };
    } on FormatException {
      return null;
    }
  }
}
