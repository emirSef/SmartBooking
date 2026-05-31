class AppointmentStatuses {
  static const int pending = 1;
  static const int confirmed = 2;
  static const int inProgress = 3;
  static const int completed = 4;
  static const int cancelled = 5;

  static const Map<int, String> labels = {
    pending: 'Pending',
    confirmed: 'Confirmed',
    inProgress: 'In Progress',
    completed: 'Completed',
    cancelled: 'Cancelled',
  };
}

class AppointmentListItem {
  const AppointmentListItem({
    required this.id,
    required this.customerName,
    required this.customerEmail,
    required this.serviceName,
    required this.technicianName,
    required this.appointmentStatusId,
    required this.appointmentStatusName,
    required this.startAt,
    required this.endAt,
    required this.notes,
  });

  factory AppointmentListItem.fromJson(Map<String, dynamic> json) {
    return AppointmentListItem(
      id: json['id']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
      customerEmail: json['customerEmail']?.toString() ?? '',
      serviceName: json['serviceName']?.toString() ?? '',
      technicianName: json['technicianName']?.toString(),
      appointmentStatusId: json['appointmentStatusId'] as int? ?? 0,
      appointmentStatusName: json['appointmentStatusName']?.toString() ?? '',
      startAt: DateTime.parse(json['startAt'] as String),
      endAt: DateTime.parse(json['endAt'] as String),
      notes: json['notes']?.toString(),
    );
  }

  final String id;
  final String customerName;
  final String customerEmail;
  final String serviceName;
  final String? technicianName;
  final int appointmentStatusId;
  final String appointmentStatusName;
  final DateTime startAt;
  final DateTime endAt;
  final String? notes;

  bool get canConfirm => appointmentStatusId == AppointmentStatuses.pending;

  bool get canCancel =>
      appointmentStatusId != AppointmentStatuses.completed &&
      appointmentStatusId != AppointmentStatuses.cancelled;
}

class AppointmentDetails extends AppointmentListItem {
  const AppointmentDetails({
    required super.id,
    required super.customerName,
    required super.customerEmail,
    required super.serviceName,
    required super.technicianName,
    required super.appointmentStatusId,
    required super.appointmentStatusName,
    required super.startAt,
    required super.endAt,
    required super.notes,
    required this.cancellationReason,
    required this.servicePrice,
    required this.paymentStatusName,
  });

  factory AppointmentDetails.fromJson(Map<String, dynamic> json) {
    return AppointmentDetails(
      id: json['id']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
      customerEmail: json['customerEmail']?.toString() ?? '',
      serviceName: json['serviceName']?.toString() ?? '',
      technicianName: json['technicianName']?.toString(),
      appointmentStatusId: json['appointmentStatusId'] as int? ?? 0,
      appointmentStatusName: json['appointmentStatusName']?.toString() ?? '',
      startAt: DateTime.parse(json['startAt'] as String),
      endAt: DateTime.parse(json['endAt'] as String),
      notes: json['notes']?.toString(),
      cancellationReason: json['cancellationReason']?.toString(),
      servicePrice: _toDouble(json['servicePrice']),
      paymentStatusName: json['paymentStatusName']?.toString(),
    );
  }

  final String? cancellationReason;
  final double servicePrice;
  final String? paymentStatusName;
}

class PagedAppointments {
  const PagedAppointments({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
  });

  factory PagedAppointments.fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List<dynamic>? ?? [])
        .map((item) => AppointmentListItem.fromJson(item as Map<String, dynamic>))
        .toList();

    return PagedAppointments(
      items: items,
      page: json['page'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 10,
      totalCount: json['totalCount'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }

  final List<AppointmentListItem> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;
}

class AppointmentsQuery {
  const AppointmentsQuery({
    this.search = '',
    this.statusId,
    this.dateFrom,
    this.dateTo,
    this.page = 1,
    this.pageSize = 10,
  });

  final String search;
  final int? statusId;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final int page;
  final int pageSize;

  AppointmentsQuery copyWith({
    String? search,
    int? statusId,
    DateTime? dateFrom,
    DateTime? dateTo,
    int? page,
    int? pageSize,
    bool clearStatus = false,
    bool clearDateFrom = false,
    bool clearDateTo = false,
  }) {
    return AppointmentsQuery(
      search: search ?? this.search,
      statusId: clearStatus ? null : (statusId ?? this.statusId),
      dateFrom: clearDateFrom ? null : (dateFrom ?? this.dateFrom),
      dateTo: clearDateTo ? null : (dateTo ?? this.dateTo),
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
    );
  }

  Map<String, dynamic> toQueryParameters() {
    final params = <String, dynamic>{
      'page': page,
      'pageSize': pageSize,
    };

    if (search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (statusId != null) {
      params['statusId'] = statusId;
    }
    if (dateFrom != null) {
      params['dateFrom'] = DateTime(dateFrom!.year, dateFrom!.month, dateFrom!.day).toIso8601String();
    }
    if (dateTo != null) {
      params['dateTo'] = DateTime(
        dateTo!.year,
        dateTo!.month,
        dateTo!.day,
        23,
        59,
        59,
      ).toIso8601String();
    }

    return params;
  }
}

double _toDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

class AppointmentLookupOption {
  const AppointmentLookupOption({
    required this.id,
    required this.name,
    this.email,
  });

  factory AppointmentLookupOption.fromJson(Map<String, dynamic> json) {
    return AppointmentLookupOption(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString(),
    );
  }

  final String id;
  final String name;
  final String? email;

  String get displayLabel {
    if (email != null && email!.trim().isNotEmpty) {
      return '$name • $email';
    }
    return name;
  }
}

class CreateAppointmentFormData {
  const CreateAppointmentFormData({
    required this.customerId,
    required this.serviceId,
    required this.startAt,
    this.technicianId,
    this.notes,
  });

  final String customerId;
  final String serviceId;
  final DateTime startAt;
  final String? technicianId;
  final String? notes;

  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'serviceId': serviceId,
      'startAt': startAt.toUtc().toIso8601String(),
      if (technicianId != null && technicianId!.isNotEmpty) 'technicianId': technicianId,
      if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
    };
  }
}
