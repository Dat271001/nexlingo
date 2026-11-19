enum NotificationRoute {
  chat,
  assignment,
  course,
  availableCourses,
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
    this.conversationId,
    this.senderId,
  });
  final NotificationRoute route;
  final int? courseId;
  final int? assignmentId;
  final int? materialId;
  final int? assessmentId;
  final int? conversationId, senderId;
}
