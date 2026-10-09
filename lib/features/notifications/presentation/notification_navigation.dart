import 'package:nexlingo/app/router/app_router.dart';

/// refUrl has no documented backend enum. Accept only exact existing local
/// destinations, with no authority/query/fragment or guessed feature mapping.
String? notificationLocation(String? value) {
  if (value == null) return null;
  final uri = Uri.tryParse(value);
  if (uri == null ||
      uri.hasScheme ||
      uri.hasAuthority ||
      uri.hasQuery ||
      uri.hasFragment ||
      uri.path != value) {
    return null;
  }
  const roots = {
    AppRoutes.home,
    AppRoutes.todayPlan,
    AppRoutes.roadmap,
    AppRoutes.practice,
    AppRoutes.learning,
    AppRoutes.vocabularyTopics,
    AppRoutes.vocabularyReview,
    AppRoutes.vocabularyWords,
    AppRoutes.vocabularyProgress,
    AppRoutes.pronunciationList,
    AppRoutes.pronunciationIpaLibrary,
    AppRoutes.speaking,
    AppRoutes.speakingHistory,
    AppRoutes.progress,
    AppRoutes.profile,
    AppRoutes.settings,
  };
  if (roots.contains(value)) return value;
  if (RegExp(
        r'^/learning/vocabulary/(topics|words)/[1-9][0-9]*$',
      ).hasMatch(value) ||
      RegExp(r'^/practice/pronunciation/ipa/[1-9][0-9]*$').hasMatch(value)) {
    return value;
  }
  return null;
}
