import '../../domain/entities/custom_scenario.dart';
import 'speaking_dtos.dart';

int _number(Map<String, dynamic> json, String key) {
  final value = const SpeakingInteger().fromJson(json[key] as Object);
  if (value < 0) throw const FormatException('Negative count.');
  return value;
}

List<String> _strings(Object? value) => value == null
    ? const []
    : List<String>.unmodifiable((value as List).cast<String>());

ScenarioDraft scenarioDraftFromJson(Map<String, dynamic> json) => ScenarioDraft(
  title: json['title'] as String,
  situation: json['situation'] as String,
  aiRole: json['aiRole'] as String,
  aiBehavior: json['aiBehavior'] as String? ?? '',
  goals: _strings(json['goals']),
  hints: _strings(json['hints']),
  cefrLevel: json['cefrLevel'] as String?,
);

Map<String, dynamic> scenarioDraftToJson(ScenarioDraft draft) => {
  'title': draft.title.trim(),
  'situation': draft.situation.trim(),
  'aiRole': draft.aiRole.trim(),
  'aiBehavior': draft.aiBehavior.trim(),
  'goals': draft.goals.map((s) => s.trim()).toList(),
  'cefrLevel': draft.cefrLevel,
  'hints': draft.hints.map((s) => s.trim()).toList(),
};

CustomScenario customScenarioFromJson(Map<String, dynamic> json) =>
    CustomScenario(
      id: speakingId(_number(json, 'id')),
      draft: scenarioDraftFromJson(json),
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );

CustomScenarioPage customScenarioPageFromJson(Map<String, dynamic> json) =>
    CustomScenarioPage(
      items: List.unmodifiable(
        (json['content'] as List).map(
          (item) => customScenarioFromJson(speakingObject(item)),
        ),
      ),
      currentPage: _number(json, 'currentPage'),
      pageSize: _number(json, 'pageSize'),
      totalPages: _number(json, 'totalPages'),
      totalElements: _number(json, 'totalElements'),
    );

ScenarioSuggestion scenarioSuggestionFromJson(Map<String, dynamic> json) {
  final rejected = json['rejected'] as bool;
  final draft = json['suggestion'] == null
      ? null
      : scenarioDraftFromJson(speakingObject(json['suggestion']));
  if (!rejected && (draft == null || draft.invalidFields.isNotEmpty)) {
    throw const FormatException('Invalid AI suggestion.');
  }
  return ScenarioSuggestion(
    rejected: rejected,
    rejectReason: json['rejectReason'] as String?,
    suggestion: rejected ? null : draft,
    changes: List.unmodifiable(
      ((json['changes'] as List?) ?? []).map((item) {
        final change = speakingObject(item);
        return (
          field: change['field'] as String,
          note: change['note'] as String,
        );
      }),
    ),
  );
}

SpeakingAiUsage speakingAiUsageFromJson(Map<String, dynamic> json) {
  if (!json.containsKey('remainingToday') || !json.containsKey('dailyLimit')) {
    throw const FormatException('Missing usage allowance.');
  }
  return SpeakingAiUsage(
    plan: json['plan'] as String,
    dailyLimit: json['dailyLimit'] == null ? null : _number(json, 'dailyLimit'),
    usedToday: _number(json, 'usedToday'),
    remainingToday: json['remainingToday'] == null
        ? null
        : _number(json, 'remainingToday'),
    customScenarioCount: _number(json, 'customScenarioCount'),
    customScenarioLimit: _number(json, 'customScenarioLimit'),
    customSessionTurnLimit: _number(json, 'customSessionTurnLimit'),
  );
}
