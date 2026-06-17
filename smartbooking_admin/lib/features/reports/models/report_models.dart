import 'package:flutter/material.dart';

enum ReportType {
  appointments,
  revenue,
  technicianPerformance,
  servicePopularity,
}

extension ReportTypeLabels on ReportType {
  String get filterLabel {
    switch (this) {
      case ReportType.appointments:
        return 'Appointments';
      case ReportType.revenue:
        return 'Revenue';
      case ReportType.technicianPerformance:
        return 'Technician Performance';
      case ReportType.servicePopularity:
        return 'Service Popularity';
    }
  }

  String get title {
    switch (this) {
      case ReportType.appointments:
        return 'Appointments Report';
      case ReportType.revenue:
        return 'Revenue Report';
      case ReportType.technicianPerformance:
        return 'Technician Performance';
      case ReportType.servicePopularity:
        return 'Service Popularity';
    }
  }

  String get description {
    switch (this) {
      case ReportType.appointments:
        return 'Detailed appointment list with status and payment info.';
      case ReportType.revenue:
        return 'Payment totals and individual revenue transactions.';
      case ReportType.technicianPerformance:
        return 'Completion rates and workload by technician.';
      case ReportType.servicePopularity:
        return 'Booking volume and ratings by service.';
    }
  }

  IconData get icon {
    switch (this) {
      case ReportType.appointments:
        return Icons.event_note_outlined;
      case ReportType.revenue:
        return Icons.payments_outlined;
      case ReportType.technicianPerformance:
        return Icons.engineering_outlined;
      case ReportType.servicePopularity:
        return Icons.trending_up_outlined;
    }
  }
}

class ReportsFilter {
  const ReportsFilter({
    this.dateFrom,
    this.dateTo,
    this.serviceId,
    this.technicianId,
    this.statusId,
  });

  factory ReportsFilter.defaultLast30Days([DateTime? referenceDate]) {
    final today = referenceDate ?? _todayDate();
    return ReportsFilter(
      dateFrom: today.subtract(const Duration(days: 29)),
      dateTo: today,
    );
  }

  static DateTime _todayDate() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  final DateTime? dateFrom;
  final DateTime? dateTo;
  final String? serviceId;
  final String? technicianId;
  final int? statusId;

  bool get hasActiveFilters =>
      serviceId != null ||
      technicianId != null ||
      statusId != null ||
      dateFrom != null ||
      dateTo != null;

  /// When no explicit range is selected, default analytics to the last 30 days.
  ReportsFilter get effectiveFilter {
    if (dateFrom != null || dateTo != null) {
      return this;
    }
    return ReportsFilter.defaultLast30Days();
  }

  ReportsFilter copyWith({
    DateTime? dateFrom,
    DateTime? dateTo,
    String? serviceId,
    String? technicianId,
    int? statusId,
    bool clearDateFrom = false,
    bool clearDateTo = false,
    bool clearService = false,
    bool clearTechnician = false,
    bool clearStatus = false,
  }) {
    return ReportsFilter(
      dateFrom: clearDateFrom ? null : (dateFrom ?? this.dateFrom),
      dateTo: clearDateTo ? null : (dateTo ?? this.dateTo),
      serviceId: clearService ? null : (serviceId ?? this.serviceId),
      technicianId: clearTechnician ? null : (technicianId ?? this.technicianId),
      statusId: clearStatus ? null : (statusId ?? this.statusId),
    );
  }

  Map<String, dynamic> toQueryParameters() {
    final effective = effectiveFilter;
    final params = <String, dynamic>{};

    if (effective.dateFrom != null) {
      params['dateFrom'] = DateTime(
        effective.dateFrom!.year,
        effective.dateFrom!.month,
        effective.dateFrom!.day,
      ).toIso8601String();
    }
    if (effective.dateTo != null) {
      params['dateTo'] = DateTime(
        effective.dateTo!.year,
        effective.dateTo!.month,
        effective.dateTo!.day,
        23,
        59,
        59,
      ).toIso8601String();
    }
    if (serviceId != null && serviceId!.isNotEmpty) {
      params['serviceId'] = serviceId;
    }
    if (technicianId != null && technicianId!.isNotEmpty) {
      params['technicianId'] = technicianId;
    }
    if (statusId != null) {
      params['statusId'] = statusId;
    }

    return params;
  }
}

class ServiceFilterOption {
  const ServiceFilterOption({
    required this.id,
    required this.name,
  });

  factory ServiceFilterOption.fromJson(Map<String, dynamic> json) {
    return ServiceFilterOption(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  final String id;
  final String name;
}

class TechnicianFilterOption {
  const TechnicianFilterOption({
    required this.id,
    required this.name,
  });

  factory TechnicianFilterOption.fromJson(Map<String, dynamic> json) {
    return TechnicianFilterOption(
      id: json['id']?.toString() ?? json['technicianId']?.toString() ?? '',
      name: json['name']?.toString() ?? json['technicianName']?.toString() ?? '',
    );
  }

  final String id;
  final String name;
}

class AppointmentsReport {
  const AppointmentsReport({
    required this.generatedAt,
    required this.dateFrom,
    required this.dateTo,
    required this.totalAppointments,
    required this.items,
  });

  factory AppointmentsReport.fromJson(Map<String, dynamic> json) {
    return AppointmentsReport(
      generatedAt: DateTime.tryParse(json['generatedAt']?.toString() ?? '') ?? DateTime.now(),
      dateFrom: DateTime.tryParse(json['dateFrom']?.toString() ?? ''),
      dateTo: DateTime.tryParse(json['dateTo']?.toString() ?? ''),
      totalAppointments: json['totalAppointments'] as int? ?? 0,
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => AppointmentReportRow.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final DateTime generatedAt;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final int totalAppointments;
  final List<AppointmentReportRow> items;
}

class AppointmentReportRow {
  const AppointmentReportRow({
    required this.appointmentId,
    required this.customerName,
    required this.serviceName,
    required this.technicianName,
    required this.statusName,
    required this.startAt,
    required this.paymentAmount,
    required this.paymentStatusName,
  });

  factory AppointmentReportRow.fromJson(Map<String, dynamic> json) {
    return AppointmentReportRow(
      appointmentId: json['appointmentId']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
      serviceName: json['serviceName']?.toString() ?? '',
      technicianName: json['technicianName']?.toString(),
      statusName: json['statusName']?.toString() ?? '',
      startAt: DateTime.tryParse(json['startAt']?.toString() ?? '') ?? DateTime.now(),
      paymentAmount: _toNullableDouble(json['paymentAmount']),
      paymentStatusName: json['paymentStatusName']?.toString(),
    );
  }

  final String appointmentId;
  final String customerName;
  final String serviceName;
  final String? technicianName;
  final String statusName;
  final DateTime startAt;
  final double? paymentAmount;
  final String? paymentStatusName;
}

class RevenueReport {
  const RevenueReport({
    required this.generatedAt,
    required this.dateFrom,
    required this.dateTo,
    required this.totalRevenue,
    required this.totalPayments,
    required this.items,
  });

  factory RevenueReport.fromJson(Map<String, dynamic> json) {
    return RevenueReport(
      generatedAt: DateTime.tryParse(json['generatedAt']?.toString() ?? '') ?? DateTime.now(),
      dateFrom: DateTime.tryParse(json['dateFrom']?.toString() ?? ''),
      dateTo: DateTime.tryParse(json['dateTo']?.toString() ?? ''),
      totalRevenue: _toDouble(json['totalRevenue']),
      totalPayments: json['totalPayments'] as int? ?? 0,
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => RevenueReportRow.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final DateTime generatedAt;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final double totalRevenue;
  final int totalPayments;
  final List<RevenueReportRow> items;
}

class RevenueReportRow {
  const RevenueReportRow({
    required this.paymentId,
    required this.serviceName,
    required this.customerName,
    required this.amount,
    required this.currency,
    required this.paidAt,
    required this.paymentMethodName,
  });

  factory RevenueReportRow.fromJson(Map<String, dynamic> json) {
    return RevenueReportRow(
      paymentId: json['paymentId']?.toString() ?? '',
      serviceName: json['serviceName']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '',
      amount: _toDouble(json['amount']),
      currency: json['currency']?.toString() ?? 'KM',
      paidAt: DateTime.tryParse(json['paidAt']?.toString() ?? ''),
      paymentMethodName: json['paymentMethodName']?.toString() ?? '',
    );
  }

  final String paymentId;
  final String serviceName;
  final String customerName;
  final double amount;
  final String currency;
  final DateTime? paidAt;
  final String paymentMethodName;
}

class TechnicianPerformanceReport {
  const TechnicianPerformanceReport({
    required this.generatedAt,
    required this.dateFrom,
    required this.dateTo,
    required this.items,
  });

  factory TechnicianPerformanceReport.fromJson(Map<String, dynamic> json) {
    return TechnicianPerformanceReport(
      generatedAt: DateTime.tryParse(json['generatedAt']?.toString() ?? '') ?? DateTime.now(),
      dateFrom: DateTime.tryParse(json['dateFrom']?.toString() ?? ''),
      dateTo: DateTime.tryParse(json['dateTo']?.toString() ?? ''),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => TechnicianPerformanceRow.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final DateTime generatedAt;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final List<TechnicianPerformanceRow> items;
}

class TechnicianPerformanceRow {
  const TechnicianPerformanceRow({
    required this.technicianId,
    required this.technicianName,
    required this.assignedAppointmentsCount,
    required this.completedAppointmentsCount,
    required this.cancellationCount,
    required this.completionRate,
  });

  factory TechnicianPerformanceRow.fromJson(Map<String, dynamic> json) {
    return TechnicianPerformanceRow(
      technicianId: json['technicianId']?.toString() ?? '',
      technicianName: json['technicianName']?.toString() ?? '',
      assignedAppointmentsCount: json['assignedAppointmentsCount'] as int? ?? 0,
      completedAppointmentsCount: json['completedAppointmentsCount'] as int? ?? 0,
      cancellationCount: json['cancellationCount'] as int? ?? 0,
      completionRate: _toDouble(json['completionRate']),
    );
  }

  final String technicianId;
  final String technicianName;
  final int assignedAppointmentsCount;
  final int completedAppointmentsCount;
  final int cancellationCount;
  final double completionRate;
}

class ServicePopularityReport {
  const ServicePopularityReport({
    required this.generatedAt,
    required this.dateFrom,
    required this.dateTo,
    required this.items,
  });

  factory ServicePopularityReport.fromJson(Map<String, dynamic> json) {
    return ServicePopularityReport(
      generatedAt: DateTime.tryParse(json['generatedAt']?.toString() ?? '') ?? DateTime.now(),
      dateFrom: DateTime.tryParse(json['dateFrom']?.toString() ?? ''),
      dateTo: DateTime.tryParse(json['dateTo']?.toString() ?? ''),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => ServicePopularityRow.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final DateTime generatedAt;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final List<ServicePopularityRow> items;
}

class ServicePopularityRow {
  const ServicePopularityRow({
    required this.serviceId,
    required this.serviceName,
    required this.completedAppointmentsCount,
    required this.totalAppointmentsCount,
    required this.averageRating,
    required this.reviewCount,
  });

  factory ServicePopularityRow.fromJson(Map<String, dynamic> json) {
    return ServicePopularityRow(
      serviceId: json['serviceId']?.toString() ?? '',
      serviceName: json['serviceName']?.toString() ?? '',
      completedAppointmentsCount: json['completedAppointmentsCount'] as int? ?? 0,
      totalAppointmentsCount: json['totalAppointmentsCount'] as int? ?? 0,
      averageRating: (json['averageRating'] as num?)?.toDouble(),
      reviewCount: json['reviewCount'] as int? ?? 0,
    );
  }

  final String serviceId;
  final String serviceName;
  final int completedAppointmentsCount;
  final int totalAppointmentsCount;
  final double? averageRating;
  final int reviewCount;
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
