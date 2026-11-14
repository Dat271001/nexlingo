import 'package:nexlingo/l10n/generated/app_localizations.dart';

final _legacyStagePrefix = RegExp(
  r'^(?:Tuần|Chặng|Week|Stage)\s+(\d+)\s*(?:[:·–-]\s*|$)',
  caseSensitive: false,
);

String roadmapStageTopic(String? title) {
  var topic = title?.trim() ?? '';
  while (_legacyStagePrefix.hasMatch(topic)) {
    topic = topic.replaceFirst(_legacyStagePrefix, '').trim();
  }
  return topic;
}

String roadmapStageTitle(AppLocalizations l, int? number, String? title) {
  final topic = roadmapStageTopic(title);
  if (number == null || number <= 0) {
    return topic.isEmpty ? l.roadmapMilestone : topic;
  }
  final label = l.roadmapWeek(number);
  return topic.isEmpty ? label : '$label: $topic';
}

/// Today Plan may carry a legacy label without a separate stage number.
String roadmapStageReference(AppLocalizations l, String? title) {
  final raw = title?.trim() ?? '';
  final match = _legacyStagePrefix.firstMatch(raw);
  return match == null
      ? raw
      : roadmapStageTitle(l, int.tryParse(match.group(1)!), raw);
}
