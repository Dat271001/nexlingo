enum NotificationRoute {
  assignment,
  course,
  material,
  roadmap,
  todayPlan,
  subscription,
  finalReport,
  finalTest,
}

final class NotificationTarget {
  const NotificationTarget(
    this.route,
    this.courseId, {
    this.assignmentId,
    this.materialId,
    this.assessmentId,
  });
  final NotificationRoute route;
  final int? courseId;
  final int? assignmentId;
  final int? materialId;
  final int? assessmentId;
}
