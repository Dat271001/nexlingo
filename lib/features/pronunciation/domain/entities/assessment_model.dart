final class AssessmentModel {
  const AssessmentModel({
    required this.name,
    required this.version,
    required this.dataFreezeVersion,
    required this.scoreMappingVersion,
  });

  final String name;
  final String version;
  final String dataFreezeVersion;
  final String scoreMappingVersion;
}
