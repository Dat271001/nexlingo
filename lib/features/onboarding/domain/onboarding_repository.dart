abstract interface class OnboardingRepository {
  Future<bool> isOnboardingCompleted();

  Future<void> setOnboardingCompleted();

  Future<void> resetOnboardingCompleted();
}
