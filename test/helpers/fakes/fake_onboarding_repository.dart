import 'package:nexlingo/features/onboarding/domain/onboarding_repository.dart';

final class FakeOnboardingRepository implements OnboardingRepository {
  FakeOnboardingRepository({bool completed = true}) : _completed = completed;

  bool _completed;

  @override
  Future<bool> isOnboardingCompleted() async {
    return _completed;
  }

  @override
  Future<void> resetOnboardingCompleted() async {
    _completed = false;
  }

  @override
  Future<void> setOnboardingCompleted() async {
    _completed = true;
  }
}
