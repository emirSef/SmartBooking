import 'package:flutter/foundation.dart';

class AppointmentStatuses {
  AppointmentStatuses._();

  static const int pending = 1;
  static const int confirmed = 2;
  static const int inProgress = 3;
  static const int completed = 4;
  static const int cancelled = 5;
}

enum BookingsFilter {
  upcoming,
  completed,
  cancelled,
  all,
}

extension BookingsFilterLabel on BookingsFilter {
  String get label {
    switch (this) {
      case BookingsFilter.upcoming:
        return 'Upcoming';
      case BookingsFilter.completed:
        return 'Completed';
      case BookingsFilter.cancelled:
        return 'Cancelled';
      case BookingsFilter.all:
        return 'All';
    }
  }
}

class BookingAppointment {
  const BookingAppointment({
    required this.id,
    required this.serviceName,
    required this.statusId,
    required this.statusName,
    required this.startAt,
    required this.endAt,
    this.technicianName,
    this.paymentStatusName,
    this.servicePrice,
    this.notes,
  });

  factory BookingAppointment.fromJson(Map<String, dynamic> json) {
    return BookingAppointment(
      id: _readString(json, const ['id', 'Id']),
      serviceName: _readString(json, const ['serviceName', 'ServiceName'], fallback: 'Service'),
      statusId: _toInt(json['appointmentStatusId'] ?? json['AppointmentStatusId']),
      statusName: _readString(
        json,
        const ['appointmentStatusName', 'AppointmentStatusName'],
        fallback: 'Unknown',
      ),
      startAt: _parseDateTime(json['startAt'] ?? json['StartAt']) ?? DateTime.now(),
      endAt: _parseDateTime(json['endAt'] ?? json['EndAt']) ?? DateTime.now(),
      technicianName: _readNullableString(json, const ['technicianName', 'TechnicianName']),
      paymentStatusName: _readNullableString(
        json,
        const ['paymentStatusName', 'PaymentStatusName'],
      ),
      servicePrice: _toDoubleOrNull(
        json['servicePrice'] ?? json['ServicePrice'] ?? json['totalAmount'] ?? json['TotalAmount'],
      ),
      notes: _readNullableString(json, const ['notes', 'Notes']),
    );
  }

  final String id;
  final String serviceName;
  final int statusId;
  final String statusName;
  final DateTime startAt;
  final DateTime endAt;
  final String? technicianName;
  final String? paymentStatusName;
  final double? servicePrice;
  final String? notes;

  bool get isUpcoming =>
      statusId == AppointmentStatuses.pending ||
      statusId == AppointmentStatuses.confirmed ||
      statusId == AppointmentStatuses.inProgress;

  bool get isCompleted => statusId == AppointmentStatuses.completed;

  bool get isCancelled => statusId == AppointmentStatuses.cancelled;

  bool get canCancel =>
      statusId != AppointmentStatuses.completed &&
      statusId != AppointmentStatuses.cancelled &&
      statusId != AppointmentStatuses.inProgress;

  bool get canReview => statusId == AppointmentStatuses.completed;

  bool get canPay {
    if (statusId != AppointmentStatuses.confirmed && statusId != AppointmentStatuses.completed) {
      return false;
    }

    final status = paymentStatusName?.trim().toLowerCase();
    if (status == null || status.isEmpty) {
      return true;
    }

    return status == 'unpaid' || status == 'failed' || status == 'refunded';
  }

  bool get needsPaymentCreation =>
      paymentStatusName == null || paymentStatusName!.trim().isEmpty;

  String get technicianLabel {
    final name = technicianName?.trim();
    if (name == null || name.isEmpty) {
      return 'Technician not assigned yet';
    }
    return name;
  }

  bool matchesFilter(BookingsFilter filter) {
    switch (filter) {
      case BookingsFilter.upcoming:
        return isUpcoming;
      case BookingsFilter.completed:
        return isCompleted;
      case BookingsFilter.cancelled:
        return isCancelled;
      case BookingsFilter.all:
        return true;
    }
  }
}

List<Map<String, dynamic>> extractAppointmentJsonMaps(Object? data) {
  if (data == null) {
    return const [];
  }

  if (data is List) {
    return data.whereType<Map>().map(Map<String, dynamic>.from).toList();
  }

  if (data is Map) {
    final map = Map<String, dynamic>.from(data);

    for (final key in const ['items', 'Items', 'data', 'Data']) {
      final value = map[key];
      if (value is List) {
        return value.whereType<Map>().map(Map<String, dynamic>.from).toList();
      }
    }

    final result = map['result'] ?? map['Result'];
    if (result != null) {
      return extractAppointmentJsonMaps(result);
    }
  }

  return const [];
}

List<BookingAppointment> parseBookingAppointments(Object? data) {
  final maps = extractAppointmentJsonMaps(data);
  final appointments = <BookingAppointment>[];

  for (final json in maps) {
    try {
      final appointment = BookingAppointment.fromJson(json);
      if (appointment.id.isNotEmpty) {
        appointments.add(appointment);
      }
    } catch (error, stackTrace) {
      debugPrint('[BookingsAPI] Skipped invalid appointment: $error');
      debugPrint('[BookingsAPI] $stackTrace');
    }
  }

  return appointments;
}

String describeBookingsResponseShape(Object? data) {
  if (data == null) {
    return 'null';
  }
  if (data is List) {
    return 'List(length=${data.length})';
  }
  if (data is Map) {
    final keys = Map<String, dynamic>.from(data).keys.take(8).join(', ');
    return 'Map(keys=[$keys])';
  }
  return data.runtimeType.toString();
}

String _readString(
  Map<String, dynamic> json,
  List<String> keys, {
  String fallback = '',
}) {
  for (final key in keys) {
    final value = json[key];
    if (value != null) {
      final text = value.toString().trim();
      if (text.isNotEmpty) {
        return text;
      }
    }
  }
  return fallback;
}

String? _readNullableString(Map<String, dynamic> json, List<String> keys) {
  final value = _readString(json, keys);
  return value.isEmpty ? null : value;
}

int _toInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.round();
  }
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double? _toDoubleOrNull(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value.toString());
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
