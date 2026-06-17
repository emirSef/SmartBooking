class AdminNotification {
  const AdminNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.notificationType,
    required this.isRead,
    this.readAt,
    required this.createdAt,
  });

  factory AdminNotification.fromJson(Map<String, dynamic> json) {
    return AdminNotification(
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

  final String id;
  final String title;
  final String message;
  final String notificationType;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  AdminNotification copyWith({bool? isRead, DateTime? readAt}) {
    return AdminNotification(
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

class NotificationsQuery {
  const NotificationsQuery({
    this.isRead,
    this.page = 1,
    this.pageSize = 20,
  });

  final bool? isRead;
  final int page;
  final int pageSize;

  NotificationsQuery copyWith({
    bool? isRead,
    int? page,
    int? pageSize,
    bool clearRead = false,
  }) {
    return NotificationsQuery(
      isRead: clearRead ? null : (isRead ?? this.isRead),
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
    );
  }

  Map<String, dynamic> toQueryParameters() {
    final params = <String, dynamic>{
      'page': page,
      'pageSize': pageSize,
    };

    if (isRead != null) {
      params['isRead'] = isRead;
    }

    return params;
  }
}

class PagedNotifications {
  const PagedNotifications({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
  });

  factory PagedNotifications.fromJson(Map<String, dynamic> json) {
    return PagedNotifications(
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => AdminNotification.fromJson(item as Map<String, dynamic>))
          .toList(),
      page: json['page'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 20,
      totalCount: json['totalCount'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }

  final List<AdminNotification> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;
}
