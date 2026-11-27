import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/repositories/review_repository.dart';

/// Stores only an account-bound identifier, never answers or learning outcomes.
final class PreferencesReviewRecoveryStore implements ReviewRecoveryStore {
  PreferencesReviewRecoveryStore(String accountId, {int? knownWordId})
    : _key =
          'vocabulary.review.v2.${Uri.encodeComponent(accountId)}.${knownWordId ?? 'due'}';
  final String _key;
  @override
  Future<int?> read() async =>
      (await SharedPreferences.getInstance()).getInt(_key);
  @override
  Future<void> write(int? sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    if (sessionId == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setInt(_key, sessionId);
    }
  }
}
