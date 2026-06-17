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

class PaymentStatuses {
  static const int unpaid = 1;
  static const int paid = 2;
  static const int failed = 3;
  static const int refunded = 4;
}

class PaymentMethods {
  static const int stripe = 4;
}

class AppointmentListItem {
  const AppointmentListItem({
    required this.id,
    required this.customerName,
    required this.customerEmail,
    required this.serviceId,
    required this.serviceName,
    this.technicianId,
    required this.technicianName,
    required this.appointmentStatusId,
    required this.appointmentStatusName,
    required this.startAt,
    required this.endAt,
    required this.notes,
    this.paymentStatusId,
    this.paymentStatusName,
  });

  factory AppointmentListItem.fromJson(Map<String, dynamic> json) {
    return AppointmentListItem(
      id: json['id']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
      customerEmail: json['customerEmail']?.toString() ?? '',
      serviceId: json['serviceId']?.toString() ?? '',
      serviceName: json['serviceName']?.toString() ?? '',
      technicianId: json['technicianId']?.toString(),
      technicianName: json['technicianName']?.toString(),
      appointmentStatusId: json['appointmentStatusId'] as int? ?? 0,
      appointmentStatusName: json['appointmentStatusName']?.toString() ?? '',
      startAt: DateTime.parse(json['startAt'] as String),
      endAt: DateTime.parse(json['endAt'] as String),
      notes: json['notes']?.toString(),
      paymentStatusId: json['paymentStatusId'] as int?,
      paymentStatusName: json['paymentStatusName']?.toString(),
    );
  }

  final String id;
  final String customerName;
  final String customerEmail;
  final String serviceId;
  final String serviceName;
  final String? technicianId;
  final String? technicianName;
  final int appointmentStatusId;
  final String appointmentStatusName;
  final DateTime startAt;
  final DateTime endAt;
  final String? notes;
  final int? paymentStatusId;
  final String? paymentStatusName;

  bool get canConfirm => appointmentStatusId == AppointmentStatuses.pending;

  bool get canCancel =>
      appointmentStatusId != AppointmentStatuses.completed &&
      appointmentStatusId != AppointmentStatuses.cancelled;

  bool get canAssignTechnician =>
      appointmentStatusId != AppointmentStatuses.completed &&
      appointmentStatusId != AppointmentStatuses.cancelled;

  bool get hasTechnician =>
      technicianId != null &&
      technicianId!.isNotEmpty &&
      technicianName != null &&
      technicianName!.trim().isNotEmpty;
}

class AppointmentDetails extends AppointmentListItem {
  const AppointmentDetails({
    required super.id,
    required super.customerName,
    required super.customerEmail,
    required super.serviceId,
    required super.serviceName,
    super.technicianId,
    required super.technicianName,
    required super.appointmentStatusId,
    required super.appointmentStatusName,
    required super.startAt,
    required super.endAt,
    required super.notes,
    super.paymentStatusId,
    super.paymentStatusName,
    required this.cancellationReason,
    required this.servicePrice,
    this.paymentId,
    this.paymentMethodId,
    this.paymentMethodName,
    this.paymentAmount,
    this.paymentCurrency,
    this.paymentChargedAmount,
    this.paymentChargedCurrency,
    this.paymentExchangeRate,
    this.paymentHistory = const [],
  });

  factory AppointmentDetails.fromJson(Map<String, dynamic> json) {
    return AppointmentDetails(
      id: json['id']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
      customerEmail: json['customerEmail']?.toString() ?? '',
      serviceId: json['serviceId']?.toString() ?? '',
      serviceName: json['serviceName']?.toString() ?? '',
      technicianId: json['technicianId']?.toString(),
      technicianName: json['technicianName']?.toString(),
      appointmentStatusId: json['appointmentStatusId'] as int? ?? 0,
      appointmentStatusName: json['appointmentStatusName']?.toString() ?? '',
      startAt: DateTime.parse(json['startAt'] as String),
      endAt: DateTime.parse(json['endAt'] as String),
      notes: json['notes']?.toString(),
      paymentStatusId: json['paymentStatusId'] as int?,
      paymentStatusName: json['paymentStatusName']?.toString(),
      cancellationReason: json['cancellationReason']?.toString(),
      servicePrice: _toDouble(json['servicePrice']),
      paymentId: json['paymentId']?.toString(),
      paymentMethodId: json['paymentMethodId'] as int?,
      paymentMethodName: json['paymentMethodName']?.toString(),
      paymentAmount: _toNullableDouble(json['paymentAmount'] ?? json['PaymentAmount']),
      paymentCurrency: json['paymentCurrency']?.toString() ?? json['PaymentCurrency']?.toString(),
      paymentChargedAmount: _toNullableDouble(
        json['paymentChargedAmount'] ?? json['PaymentChargedAmount'],
      ),
      paymentChargedCurrency:
          json['paymentChargedCurrency']?.toString() ?? json['PaymentChargedCurrency']?.toString(),
      paymentExchangeRate: _toNullableDouble(
        json['paymentExchangeRate'] ?? json['PaymentExchangeRate'],
      ),
      paymentHistory: _parsePaymentHistory(json['paymentHistory'] ?? json['PaymentHistory']),
    );
  }

  final String? cancellationReason;
  final double servicePrice;
  final String? paymentId;
  final int? paymentMethodId;
  final String? paymentMethodName;
  final double? paymentAmount;
  final String? paymentCurrency;
  final double? paymentChargedAmount;
  final String? paymentChargedCurrency;
  final double? paymentExchangeRate;
  final List<AppointmentPaymentHistoryItem> paymentHistory;

  bool get canRefundPayment =>
      paymentId != null &&
      paymentId!.isNotEmpty &&
      paymentStatusId == PaymentStatuses.paid;

  bool get isStripePayment => paymentMethodId == PaymentMethods.stripe;

  bool get hasForeignStripeCharge =>
      isStripePayment &&
      paymentChargedAmount != null &&
      paymentChargedCurrency != null &&
      paymentChargedCurrency!.trim().isNotEmpty &&
      paymentCurrency != null &&
      paymentChargedCurrency!.toUpperCase() != paymentCurrency!.toUpperCase();
}

class AppointmentPaymentHistoryItem {
  const AppointmentPaymentHistoryItem({
    required this.id,
    required this.paymentStatusId,
    required this.paymentStatusName,
    required this.paymentMethodName,
    required this.amount,
    required this.currency,
    this.chargedAmount,
    this.chargedCurrency,
    this.transactionReference,
    this.refundReason,
    this.paidAt,
    this.refundedAt,
    required this.createdAt,
  });

  factory AppointmentPaymentHistoryItem.fromJson(Map<String, dynamic> json) {
    return AppointmentPaymentHistoryItem(
      id: json['id']?.toString() ?? '',
      paymentStatusId: json['paymentStatusId'] as int? ?? 0,
      paymentStatusName: json['paymentStatusName']?.toString() ?? '',
      paymentMethodName: json['paymentMethodName']?.toString() ?? '',
      amount: _toDouble(json['amount']),
      currency: json['currency']?.toString() ?? 'KM',
      chargedAmount: _toNullableDouble(json['chargedAmount']),
      chargedCurrency: json['chargedCurrency']?.toString(),
      transactionReference: json['transactionReference']?.toString(),
      refundReason: json['refundReason']?.toString(),
      paidAt: _parseDateTime(json['paidAt']),
      refundedAt: _parseDateTime(json['refundedAt']),
      createdAt: _parseDateTime(json['createdAt']) ?? DateTime.now(),
    );
  }

  final String id;
  final int paymentStatusId;
  final String paymentStatusName;
  final String paymentMethodName;
  final double amount;
  final String currency;
  final double? chargedAmount;
  final String? chargedCurrency;
  final String? transactionReference;
  final String? refundReason;
  final DateTime? paidAt;
  final DateTime? refundedAt;
  final DateTime createdAt;
}

List<AppointmentPaymentHistoryItem> _parsePaymentHistory(Object? value) {
  if (value is! List) {
    return const [];
  }

  return value
      .whereType<Map>()
      .map((item) => AppointmentPaymentHistoryItem.fromJson(Map<String, dynamic>.from(item)))
      .toList();
}

DateTime? _parseDateTime(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is DateTime) {
    return value;
  }
  return DateTime.tryParse(value.toString());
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

double? _toNullableDouble(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value.toString());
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
