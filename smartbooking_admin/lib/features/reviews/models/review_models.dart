class AdminReviewItem {
  const AdminReviewItem({
    required this.id,
    required this.appointmentId,
    required this.userId,
    required this.userName,
    required this.serviceId,
    required this.serviceName,
    required this.rating,
    this.comment,
    required this.isApproved,
    required this.moderationStatus,
    this.rejectionReason,
    required this.createdAt,
  });

  factory AdminReviewItem.fromJson(Map<String, dynamic> json) {
    return AdminReviewItem(
      id: json['id']?.toString() ?? '',
      appointmentId: json['appointmentId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      userName: json['userName']?.toString() ?? '',
      serviceId: json['serviceId']?.toString() ?? '',
      serviceName: json['serviceName']?.toString() ?? '',
      rating: json['rating'] as int? ?? 0,
      comment: json['comment']?.toString(),
      isApproved: json['isApproved'] as bool? ?? false,
      moderationStatus: json['moderationStatus']?.toString() ?? 'Pending',
      rejectionReason: json['rejectionReason']?.toString(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  final String id;
  final String appointmentId;
  final String userId;
  final String userName;
  final String serviceId;
  final String serviceName;
  final int rating;
  final String? comment;
  final bool isApproved;
  final String moderationStatus;
  final String? rejectionReason;
  final DateTime createdAt;

  bool get isPending => moderationStatus.toLowerCase() == 'pending' && !isApproved;
}

class ReviewsQuery {
  const ReviewsQuery({
    this.isApproved,
    this.rating,
    this.page = 1,
    this.pageSize = 20,
  });

  final bool? isApproved;
  final int? rating;
  final int page;
  final int pageSize;

  ReviewsQuery copyWith({
    bool? isApproved,
    int? rating,
    int? page,
    int? pageSize,
    bool clearApproved = false,
    bool clearRating = false,
  }) {
    return ReviewsQuery(
      isApproved: clearApproved ? null : (isApproved ?? this.isApproved),
      rating: clearRating ? null : (rating ?? this.rating),
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
    );
  }

  Map<String, dynamic> toQueryParameters() {
    final params = <String, dynamic>{
      'page': page,
      'pageSize': pageSize,
    };

    if (isApproved != null) {
      params['isApproved'] = isApproved;
    }
    if (rating != null) {
      params['rating'] = rating;
    }

    return params;
  }
}

class PagedReviews {
  const PagedReviews({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
  });

  factory PagedReviews.fromJson(Map<String, dynamic> json) {
    return PagedReviews(
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => AdminReviewItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      page: json['page'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 20,
      totalCount: json['totalCount'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }

  final List<AdminReviewItem> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;
}
