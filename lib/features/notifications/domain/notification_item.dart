final class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.read,
    this.createdAt,
    this.type,
    this.refUrl,
  });

  final int id;
  final String title, message;
  final bool read;
  final DateTime? createdAt;
  final String? type, refUrl;

  NotificationItem asRead() => NotificationItem(
    id: id,
    title: title,
    message: message,
    read: true,
    createdAt: createdAt,
    type: type,
    refUrl: refUrl,
  );
}

final class NotificationPageData {
  const NotificationPageData({
    required this.items,
    required this.currentPage,
    required this.totalPages,
  });
  final List<NotificationItem> items;
  final int currentPage, totalPages;
  bool get hasMore => currentPage + 1 < totalPages;
}
