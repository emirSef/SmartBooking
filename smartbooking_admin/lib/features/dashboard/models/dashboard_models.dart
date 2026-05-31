class DashboardSummary {
  const DashboardSummary({
    required this.totalAppointments,
    required this.pendingAppointments,
    required this.confirmedAppointments,
    required this.completedAppointments,
    required this.cancelledAppointments,
    required this.totalRevenue,
    required this.paidAppointmentsCount,
    required this.activeServicesCount,
    required this.activeTechniciansCount,
    required this.averageCustomerRating,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      totalAppointments: json['totalAppointments'] as int? ?? 0,
      pendingAppointments: json['pendingAppointments'] as int? ?? 0,
      confirmedAppointments: json['confirmedAppointments'] as int? ?? 0,
      completedAppointments: json['completedAppointments'] as int? ?? 0,
      cancelledAppointments: json['cancelledAppointments'] as int? ?? 0,
      totalRevenue: _toDouble(json['totalRevenue']),
      paidAppointmentsCount: json['paidAppointmentsCount'] as int? ?? 0,
      activeServicesCount: json['activeServicesCount'] as int? ?? 0,
      activeTechniciansCount: json['activeTechniciansCount'] as int? ?? 0,
      averageCustomerRating: (json['averageCustomerRating'] as num?)?.toDouble(),
    );
  }

  final int totalAppointments;
  final int pendingAppointments;
  final int confirmedAppointments;
  final int completedAppointments;
  final int cancelledAppointments;
  final double totalRevenue;
  final int paidAppointmentsCount;
  final int activeServicesCount;
  final int activeTechniciansCount;
  final double? averageCustomerRating;
}

class AppointmentsByDay {
  const AppointmentsByDay({required this.date, required this.count});

  factory AppointmentsByDay.fromJson(Map<String, dynamic> json) {
    return AppointmentsByDay(
      date: DateTime.parse(json['date'] as String),
      count: json['count'] as int? ?? 0,
    );
  }

  final DateTime date;
  final int count;
}

class RevenueByService {
  const RevenueByService({
    required this.serviceName,
    required this.revenue,
    required this.paymentCount,
  });

  factory RevenueByService.fromJson(Map<String, dynamic> json) {
    return RevenueByService(
      serviceName: json['serviceName']?.toString() ?? 'Unknown',
      revenue: _toDouble(json['revenue']),
      paymentCount: json['paymentCount'] as int? ?? 0,
    );
  }

  final String serviceName;
  final double revenue;
  final int paymentCount;
}

class TopService {
  const TopService({
    required this.serviceName,
    required this.completedCount,
    required this.averageRating,
    required this.reviewCount,
  });

  factory TopService.fromJson(Map<String, dynamic> json) {
    return TopService(
      serviceName: json['serviceName']?.toString() ?? 'Unknown',
      completedCount: json['completedCount'] as int? ?? 0,
      averageRating: (json['averageRating'] as num?)?.toDouble(),
      reviewCount: json['reviewCount'] as int? ?? 0,
    );
  }

  final String serviceName;
  final int completedCount;
  final double? averageRating;
  final int reviewCount;
}

class DashboardData {
  const DashboardData({
    required this.summary,
    required this.appointmentsByDay,
    required this.revenueByService,
    required this.topServices,
  });

  final DashboardSummary summary;
  final List<AppointmentsByDay> appointmentsByDay;
  final List<RevenueByService> revenueByService;
  final List<TopService> topServices;
}

double _toDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
