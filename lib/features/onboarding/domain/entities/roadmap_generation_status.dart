enum RoadmapGenerationKind { pending, processing, ready, failed, unknown }

final class RoadmapGenerationStatus {
  const RoadmapGenerationStatus({required this.kind, this.retryAfterMs});

  final RoadmapGenerationKind kind;
  final int? retryAfterMs;
}
