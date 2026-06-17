class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.notificationType,
    required this.isRead,
    this.readAt,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String message;
  final String notificationType;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['id'] ?? json['Id']).toString(),
      title: (json['title'] ?? json['Title'] ?? '').toString(),
      message: (json['message'] ?? json['Message'] ?? '').toString(),
      notificationType:
          (json['notificationType'] ?? json['NotificationType'] ?? '').toString(),
      isRead: (json['isRead'] ?? json['IsRead'] ?? false) == true,
      readAt: _parseDate(json['readAt'] ?? json['ReadAt']),
      createdAt: _parseDate(json['createdAt'] ?? json['CreatedAt']) ?? DateTime.now(),
    );
  }

  AppNotification copyWith({bool? isRead, DateTime? readAt}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      notificationType: notificationType,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt,
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString())?.toLocal();
  }
}
