/// Reviewed release configuration, compiled into every build of the same SHA.
/// Do not replace approval with a developer-controlled activation flag.
abstract final class CrashlyticsReleaseConfig {
  // Set to the approved privacy review/ticket reference in a reviewed commit.
  // Empty means NOT approved. Never put account data or secrets here.
  static const productionApprovalReference = '';

  // Repository-wide emergency stop; a build can additionally disable reporting.
  static const collectionSuspended = false;

  static bool get productionApproved =>
      productionApprovalReference.trim().isNotEmpty;

  static const emergencyDisabled =
      collectionSuspended || bool.fromEnvironment('CRASHLYTICS_DISABLED');
}
