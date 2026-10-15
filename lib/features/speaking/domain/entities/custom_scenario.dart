import 'package:collection/collection.dart';
import 'speaking_feedback.dart';

final class ScenarioDraft {
  const ScenarioDraft({
    this.title = '',
    this.situation = '',
    this.aiRole = '',
    this.aiBehavior = '',
    this.goals = const [],
    this.cefrLevel,
    this.hints = const [],
  });
  final String title, situation, aiRole, aiBehavior;
  final List<String> goals, hints;
  final String? cefrLevel;
  static const levels = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
  Map<String, (int, int)> get invalidFields {
    final errors = <String, (int, int)>{};
    void length(String key, String value, int min, int max) {
      if (value.trim().length < min || value.trim().length > max) {
        errors[key] = (min, max);
      }
    }

    length('title', title, 3, 100);
    length('situation', situation, 10, 500);
    length('aiRole', aiRole, 2, 80);
    length('aiBehavior', aiBehavior, 0, 300);
    if (goals.isEmpty || goals.length > 3) errors['goals'] = (1, 3);
    for (var i = 0; i < goals.length; i++) {
      length('goals.$i', goals[i], 1, 150);
    }
    if (hints.length > 5) errors['hints'] = (0, 5);
    for (var i = 0; i < hints.length; i++) {
      length('hints.$i', hints[i], 1, 120);
    }
    if (cefrLevel != null && !levels.contains(cefrLevel)) {
      errors['cefrLevel'] = (0, 0);
    }
    return errors;
  }

  List<Object?> get props => [
    title,
    situation,
    aiRole,
    aiBehavior,
    goals,
    cefrLevel,
    hints,
  ];
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScenarioDraft &&
          const DeepCollectionEquality().equals(props, other.props);
  @override
  int get hashCode => const DeepCollectionEquality().hash(props);
}

final class CustomScenario {
  const CustomScenario({
    required this.id,
    required this.draft,
    this.createdAt,
    this.updatedAt,
  });
  final int id;
  final ScenarioDraft draft;
  final String? createdAt, updatedAt;
  SpeakingScenario get speakingScenario => SpeakingScenario(
    id: id,
    titleVi: draft.title,
    titleEn: draft.title,
    contextDescription: draft.situation,
    aiRoleName: draft.aiRole,
    goalDescription: draft.goals.join('\n'),
    cefrLevel: draft.cefrLevel,
    hintsAvailable: draft.hints.isNotEmpty,
  );
}

final class CustomScenarioPage {
  const CustomScenarioPage({
    required this.items,
    required this.currentPage,
    required this.pageSize,
    required this.totalPages,
    required this.totalElements,
  });
  final List<CustomScenario> items;
  final int currentPage, pageSize, totalPages, totalElements;
  bool get hasMore => currentPage + 1 < totalPages;
}

final class ScenarioSuggestion {
  const ScenarioSuggestion({
    required this.rejected,
    this.rejectReason,
    this.suggestion,
    this.changes = const [],
  });
  final bool rejected;
  final String? rejectReason;
  final ScenarioDraft? suggestion;
  final List<({String field, String note})> changes;
}

final class SpeakingAiUsage {
  const SpeakingAiUsage({
    required this.plan,
    required this.dailyLimit,
    required this.usedToday,
    required this.remainingToday,
    required this.customScenarioCount,
    required this.customScenarioLimit,
    required this.customSessionTurnLimit,
  });
  final String plan;
  final int? dailyLimit, remainingToday;
  final int usedToday,
      customScenarioCount,
      customScenarioLimit,
      customSessionTurnLimit;
  bool get canCreate => customScenarioCount < customScenarioLimit;
  bool get canSuggest => remainingToday == null || remainingToday! > 0;
}
