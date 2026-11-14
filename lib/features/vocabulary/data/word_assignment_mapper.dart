import '../domain/entities/vocabulary_models.dart';
import '../domain/entities/word_assignment.dart';
import 'word_round_mapper.dart';

abstract final class WordAssignmentMapper {
  static VocabPage<WordAssignment> assignments(Object? value) {
    final j = WordRoundMapper.object(value);
    final page = WordRoundMapper.integer(j['currentPage']);
    final pages = WordRoundMapper.integer(j['totalPages']);
    final total = WordRoundMapper.integer(j['totalElements']);
    WordRoundMapper.integer(j['pageSize'], min: 1);
    if ((pages == 0 && (total != 0 || page != 0)) ||
        (pages > 0 && page >= pages)) {
      throw const FormatException('Invalid assignment pagination');
    }
    return VocabPage(
      page: page,
      totalPages: pages,
      totalElements: total,
      items: List.unmodifiable(
        WordRoundMapper.list(j['content']).map((v) {
          final a = WordRoundMapper.object(v);
          final submitted = a['mySubmission'] == null
              ? null
              : WordRoundMapper.object(a['mySubmission']);
          final ext = a['extension'] is Map<String, dynamic>
              ? a['extension'] as Map<String, dynamic>
              : null;
          final effectiveDeadline = WordRoundMapper.date(
            a['effectiveDeadlineAt'],
          );
          final originalDeadline = WordRoundMapper.date(a['deadlineAt']);
          return WordAssignment(
            id: WordRoundMapper.integer(a['id'], min: 1),
            courseId: WordRoundMapper.integer(a['courseId'], min: 1),
            title: WordRoundMapper.text(a['title']),
            moduleType: WordRoundMapper.text(a['moduleType']),
            refId: a['refId'] == null
                ? null
                : WordRoundMapper.integer(a['refId'], min: 1),
            description: WordRoundMapper.optionalText(a['description']),
            courseName: WordRoundMapper.optionalText(a['courseName']),
            wordCount: a['wordCount'] == null
                ? null
                : WordRoundMapper.integer(a['wordCount']),
            deadlineAt: effectiveDeadline ?? originalDeadline,
            effectiveDeadlineAt: effectiveDeadline,
            createdAt: WordRoundMapper.date(a['createdAt']),
            submissionStatus: WordRoundMapper.optionalText(
              submitted?['status'],
            ),
            submissionLate:
                submitted?['late'] == true || submitted?['isLate'] == true,
            extensionStatus: WordRoundMapper.optionalText(ext?['status']),
            extensionRequestedDeadline: WordRoundMapper.date(
              ext?['requestedDeadline'],
            ),
            extensionReason: WordRoundMapper.optionalText(ext?['reason']),
          );
        }),
      ),
    );
  }

  static WordSubmission submission(Object? value, {bool detail = false}) {
    final j = WordRoundMapper.object(value);
    final s = detail ? WordRoundMapper.object(j['submission']) : j;
    final result = detail && j['result'] != null
        ? WordRoundMapper.object(j['result'])
        : null;
    final snapshot = result?['vocabularySnapshot'] == null
        ? null
        : WordRoundMapper.object(result!['vocabularySnapshot']);
    final status = WordRoundMapper.text(s['status']);
    if (!{'SUBMITTED', 'LATE', 'GRADED'}.contains(status)) {
      throw const FormatException('Unknown submission status');
    }
    return WordSubmission(
      id: WordRoundMapper.integer(s['id'], min: 1),
      assignmentId: WordRoundMapper.integer(s['assignmentId'], min: 1),
      status: status,
      late: s['late'] == true || s['isLate'] == true || status == 'LATE',
      teacherScore: status == 'GRADED' ? _score(s['score']) : null,
      teacherComment: status == 'GRADED'
          ? _optional(s['teacherCommentText'])
          : null,
      teacherAudioUrl: status == 'GRADED'
          ? _optional(s['teacherAudioCommentUrl'])
          : null,
      submittedAt: WordRoundMapper.date(s['submittedAt']),
      commentedAt: status == 'GRADED'
          ? WordRoundMapper.date(s['commentedAt'])
          : null,
      overallScore: WordRoundMapper.score(result?['overallScore']),
      averageScore: _score(snapshot?['averageScore']),
      wordCount: snapshot?['wordCount'] == null
          ? null
          : WordRoundMapper.integer(snapshot!['wordCount']),
      durationSeconds:
          (snapshot?['totalDurationSeconds'] ?? result?['durationSeconds']) ==
              null
          ? null
          : WordRoundMapper.integer(
              snapshot?['totalDurationSeconds'] ?? result?['durationSeconds'],
            ),
      words: snapshot == null
          ? null
          : WordRoundMapper.list(snapshot['words']).map((v) {
              final w = WordRoundMapper.object(v);
              return SubmittedWord(
                id: WordRoundMapper.integer(w['vocabularyId'], min: 1),
                roundId: WordRoundMapper.integer(w['roundId'], min: 1),
                word: WordRoundMapper.text(w['word']),
                score:
                    WordRoundMapper.score(w['score']) ??
                    (throw const FormatException('Missing score')),
                attempts: WordRoundMapper.integer(w['attempts'], min: 1),
                wrongGameTypes: WordRoundMapper.list(
                  w['wrongGameTypes'],
                ).map(WordRoundMapper.text).toList(),
                completedAt: WordRoundMapper.date(w['completedAt']),
              );
            }).toList(),
    );
  }

  static String? _optional(Object? v) =>
      v == null || v == '' ? null : WordRoundMapper.text(v);
  static double? _score(Object? v) {
    if (v == null) return null;
    if (v is! num || !v.isFinite || v < 0 || v > 100) {
      throw const FormatException('Invalid score');
    }
    return v.toDouble();
  }
}
