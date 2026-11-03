enum NotificationRoute {
  assignment,
  course,
  material,
  roadmap,
  todayPlan,
  subscription,
}

final class NotificationTarget {
  const NotificationTarget(
    this.route,
    this.courseId, {
    this.assignmentId,
    this.materialId,
  });
  final NotificationRoute route;
  final int? courseId;
  final int? assignmentId;
  final int? materialId;
}
