import 'package:nexlingo/core/error/result.dart';
import '../entities/custom_scenario.dart';

abstract interface class CustomScenarioRepository {
  CustomScenarioRepository scoped();
  void cancel();
  Future<Result<CustomScenarioPage>> list({int page = 0});
  Future<Result<CustomScenario>> detail(int id);
  Future<Result<CustomScenario>> save(ScenarioDraft draft, {int? id});
  Future<Result<void>> delete(int id);
  Future<Result<ScenarioSuggestion>> suggest(
    String description,
    ScenarioDraft draft,
  );
  Future<Result<SpeakingAiUsage>> usage();
}
