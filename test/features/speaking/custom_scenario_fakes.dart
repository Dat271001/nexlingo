import 'dart:async';
import 'package:nexlingo/core/error/result.dart';
import 'package:nexlingo/features/speaking/domain/entities/custom_scenario.dart';
import 'package:nexlingo/features/speaking/domain/repositories/custom_scenario_repository.dart';

const scenarioDraft = ScenarioDraft(
  title: 'Restaurant dinner',
  situation: 'Ordering dinner in a restaurant.',
  aiRole: 'A patient waiter',
  goals: ['Order dinner'],
  cefrLevel: 'A2',
  hints: ['Could I have pasta?'],
);
const customScenario = CustomScenario(id: 131, draft: scenarioDraft);
const scenarioUsage = SpeakingAiUsage(
  plan: 'BASIC',
  dailyLimit: 5,
  usedToday: 2,
  remainingToday: 3,
  customScenarioCount: 1,
  customScenarioLimit: 3,
  customSessionTurnLimit: 10,
);

class CustomScenarioFakeRepository implements CustomScenarioRepository {
  final pages = <int, Result<CustomScenarioPage>>{};
  final requests = <int>[];
  final detailRequests = <int>[];
  final saves = <(int?, ScenarioDraft)>[];
  final suggestions = <(String, ScenarioDraft)>[];
  final deletions = <int>[];
  Completer<Result<CustomScenario>>? savePending;
  Completer<Result<ScenarioSuggestion>>? suggestPending;
  Result<ScenarioSuggestion> suggestionResult = const Result.success(
    ScenarioSuggestion(rejected: false, suggestion: scenarioDraft),
  );
  Result<CustomScenario> detailResult = const Result.success(customScenario);
  Result<CustomScenario>? saveResult;
  Result<void> deleteResult = const Result.success(null);
  Result<SpeakingAiUsage> usageResult = const Result.success(scenarioUsage);
  int usageReads = 0, cancellations = 0;
  @override
  CustomScenarioRepository scoped() => this;
  @override
  void cancel() {
    cancellations++;
  }

  @override
  Future<Result<CustomScenarioPage>> list({int page = 0}) async {
    requests.add(page);
    return pages[page] ??
        Result.success(
          CustomScenarioPage(
            items: const [customScenario],
            currentPage: page,
            pageSize: 20,
            totalPages: 1,
            totalElements: 1,
          ),
        );
  }

  @override
  Future<Result<CustomScenario>> detail(int id) async {
    detailRequests.add(id);
    return detailResult;
  }

  @override
  Future<Result<CustomScenario>> save(ScenarioDraft draft, {int? id}) async {
    saves.add((id, draft));
    return savePending?.future ??
        saveResult ??
        Result.success(CustomScenario(id: id ?? 131, draft: draft));
  }

  @override
  Future<Result<void>> delete(int id) async {
    deletions.add(id);
    return deleteResult;
  }

  @override
  Future<Result<ScenarioSuggestion>> suggest(
    String description,
    ScenarioDraft draft,
  ) async {
    suggestions.add((description, draft));
    return suggestPending?.future ?? suggestionResult;
  }

  @override
  Future<Result<SpeakingAiUsage>> usage() async {
    usageReads++;
    return usageResult;
  }
}
