import 'dart:async';

import 'package:mocktail/mocktail.dart';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/speaking/data/dto/speaking_dtos.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_event.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_feedback.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_models.dart';
import 'package:nexlingo/features/speaking/domain/entities/speaking_report_summary.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_journal.dart';
import 'package:nexlingo/features/speaking/domain/repositories/speaking_repository.dart';

import 'speaking_fixtures.dart';

SpeakingTurn testTurn({
  int id = 10,
  int index = 1,
  String speaker = 'AI',
  String status = 'COMPLETED',
  String text = 'Hello',
  String? audio,
  String? errorCode,
  String? audioAnalysisStatus,
}) => SpeakingTurnDto.fromJson({
  ...speakingTurnJson(
    id: id,
    index: index,
    speaker: speaker,
    status: status,
    text: text,
    audio: audio ?? (status == 'COMPLETED' ? 'READY' : 'PENDING'),
  ),
  'errorCode': ?errorCode,
  'audioAnalysisStatus': ?audioAnalysisStatus,
}).toDomain();
SpeakingSession testSession(List<SpeakingTurn> turns) => SpeakingSession(
  id: 42,
  status: SpeakingSessionStatus.ongoing,
  scenarioId: 1,
  greetingTurnId: 10,
  turns: turns,
);

class SpeakingFakeRepository extends Fake implements SpeakingRepository {
  final historyRequests = <(int, int)>[];
  final historyPages = <int, Result<SpeakingReportPageResult>>{};
  Completer<Result<SpeakingReportPageResult>>? historyPending;
  @override
  Future<Result<SpeakingReportPageResult>> reports({
    int page = 0,
    int size = 20,
  }) async {
    historyRequests.add((page, size));
    return historyPending != null
        ? historyPending!.future
        : historyPages[page] ??
              Result.success(
                SpeakingReportPageResult(
                  items: const [],
                  page: page,
                  pageSize: size,
                  totalPages: 0,
                  totalElements: 0,
                ),
              );
  }

  final streams = <StreamController<Result<SpeakingEvent>>>[];
  Completer<void>? streamCancellation;
  final starts = <(int, String)>[];
  final uploads = <(int, String, String)>[];
  final texts = <(int, String, String)>[];
  final hintRequests = <(int, String)>[];
  final sessionRetries = <int>[];
  final ends = <int>[];
  final reportIds = <int>[];
  final recoverKeys = <String>[];
  int activeCalls = 0;
  List<SpeakingSession> activeCandidates = [];
  Result<List<SpeakingSession>>? activeResult;
  Completer<Result<List<SpeakingSession>>>? activePending;
  Completer<Result<List<String>>>? hintsPending;
  Result<List<String>> hintsResult = const Result.success(['A room, please.']);
  Result<SpeakingSession>? endResult;
  final processingRetries = <(int, int)>[];
  final order = <String>[];
  final prepared = <int>[];
  final released = <String>[];
  SpeakingSession snapshot = testSession([testTurn()]);
  Completer<Result<SpeakingSession>>? startPending;
  Completer<Result<SpeakingInputAccepted>>? uploadPending;
  Completer<Result<void>>? retryPending;
  Result<void> retryResult = const Result.success(null);
  Completer<Result<SpeakingSession>>? reportPending;
  Result<SpeakingSession>? reportResult;
  final reportResults = <int, Result<SpeakingSession>>{};
  Completer<Result<SpeakingSession>>? endPending;
  Result<SpeakingInputAccepted>? uploadResult;
  Result<SpeakingSession>? recoverResult;
  int nextInput = 102;
  @override
  Future<Result<SpeakingScenarioPage>> scenarios({int page = 0}) async =>
      const Result.success(
        SpeakingScenarioPage(
          items: [
            SpeakingScenario(
              id: 1,
              titleEn: 'Hotel check-in',
              titleVi: 'Nhan phong khach san',
              contextDescription: 'You are checking into a hotel.',
              goalDescription: 'Ask for a room for two nights.',
            ),
          ],
          page: 0,
          totalPages: 1,
        ),
      );
  @override
  Future<Result<List<SpeakingSession>>> active() async {
    activeCalls++;
    if (activePending != null) return activePending!.future;
    return activeResult ?? Result.success(activeCandidates);
  }

  @override
  Future<Result<SpeakingInputAccepted>> submitText(
    int id,
    String key,
    String text,
  ) async {
    texts.add((id, key, text));
    order.add('text');
    return uploadPending == null
        ? uploadResult ??
              Result.success(
                SpeakingInputAccepted(
                  turnId: nextInput,
                  status: SpeakingTurnStatus.pending,
                  transcript: text,
                ),
              )
        : await uploadPending!.future;
  }

  @override
  Future<Result<List<String>>> hints(int id, String key) {
    hintRequests.add((id, key));
    return hintsPending?.future ?? Future.value(hintsResult);
  }

  @override
  Future<Result<void>> retrySession(int id) async {
    sessionRetries.add(id);
    return retryPending == null ? retryResult : await retryPending!.future;
  }

  @override
  Future<Result<SpeakingSession>> end(int id) async {
    ends.add(id);
    final result = endPending == null
        ? endResult ??
              Result.success(
                snapshot.replace(status: SpeakingSessionStatus.evaluating),
              )
        : await endPending!.future;
    if (result.isSuccess &&
        result.dataOrNull!.status != SpeakingSessionStatus.ongoing) {
      activeCandidates = activeCandidates.where((s) => s.id != id).toList();
    }
    return result;
  }

  @override
  Future<Result<SpeakingSession>> start(int id, String key) async {
    starts.add((id, key));
    order.add('start');
    final result = startPending == null
        ? Result.success(testSession([]).replace(scenarioId: id))
        : await startPending!.future;
    if (result.isSuccess) {
      activeCandidates = [result.dataOrNull!, ...activeCandidates];
    }
    return result;
  }

  @override
  Future<Result<SpeakingSession>> report(int id) async {
    reportIds.add(id);
    order.add('report');
    return reportPending == null
        ? reportResults[id] ?? reportResult ?? Result.success(snapshot)
        : await reportPending!.future;
  }

  @override
  Future<Result<void>> retryTurn(int sessionId, int turnId) {
    processingRetries.add((sessionId, turnId));
    order.add('retryTurn');
    return retryPending?.future ?? Future.value(retryResult);
  }

  @override
  Future<Result<SpeakingSession>> recover(String key) async {
    recoverKeys.add(key);
    order.add('recover');
    return recoverResult ?? Result.success(snapshot);
  }

  @override
  Future<Result<SpeakingInputAccepted>> upload(
    int id,
    String key,
    String path,
  ) {
    uploads.add((id, key, path));
    order.add('upload');
    return uploadPending?.future ??
        Future.value(
          uploadResult ??
              Result.success(
                SpeakingInputAccepted(
                  turnId: nextInput,
                  status: SpeakingTurnStatus.pending,
                  transcript: '',
                ),
              ),
        );
  }

  @override
  Stream<Result<SpeakingEvent>> watch(int id) {
    order.add('watch');
    final controller = StreamController<Result<SpeakingEvent>>(
      sync: true,
      onCancel: () => streamCancellation?.future,
    );
    streams.add(controller);
    return controller.stream;
  }

  void send(SpeakingEvent event) => streams.last.add(Result.success(event));
  @override
  Future<Result<SpeakingMedia>> prepareAudio(int sessionId, int turnId) async {
    prepared.add(turnId);
    return Result.success(SpeakingMedia('response-$turnId.mp3'));
  }

  @override
  Future<void> releaseAudio(SpeakingMedia media) async {
    released.add(media.path);
  }

  Future<void> dispose() async {
    for (final c in streams) {
      await c.close();
    }
  }
}

class SpeakingFakeJournal extends Fake implements SpeakingJournal {
  List<SpeakingReportReference> reports = [];
  @override
  Future<Result<List<SpeakingReportReference>>> readReports() async =>
      Result.success(reports);
  @override
  Future<Result<void>> writeReports(
    List<SpeakingReportReference> values,
  ) async {
    reports = List.of(values);
    return const Result.success(null);
  }

  SpeakingJournalEntry? entry;
  Result<void>? writeResult;
  final writes = <SpeakingJournalEntry>[];
  final released = <String>[];
  final claims = <String>{};
  Completer<Result<String>>? retainedPending;
  final textPayloads = <String, String>{};
  @override
  Future<Result<String>> retainText(String text, String key) async {
    textPayloads['retained-$key.txt'] = text;
    return Result.success('retained-$key.txt');
  }

  @override
  Future<Result<String>> readText(String path) async =>
      Result.success(textPayloads[path]!);
  @override
  Future<Result<SpeakingJournalEntry?>> read() async => Result.success(entry);
  @override
  Future<Result<void>> write(SpeakingJournalEntry value) async {
    if (writeResult?.isFailure == true) return writeResult!;
    entry = value;
    writes.add(value);
    return const Result.success(null);
  }

  @override
  Future<Result<String>> retainRecording(
    String originalPath,
    String key,
  ) async => retainedPending == null
      ? Result.success('retained-$key.wav')
      : await retainedPending!.future;
  @override
  Future<void> releaseRecording(String path) async {
    released.add(path);
  }

  @override
  Future<Result<bool>> claimAutoplay(int s, int t) async =>
      Result.success(claims.add('$s:$t'));
  @override
  Future<Result<void>> clear() async {
    entry = null;
    return const Result.success(null);
  }
}
