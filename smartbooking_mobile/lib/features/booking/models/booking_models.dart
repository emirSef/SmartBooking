import 'package:flutter/material.dart' show TimeOfDay;

class CreateAppointmentRequest {
  const CreateAppointmentRequest({
    required this.serviceId,
    required this.startAt,
    this.notes,
  });

  final String serviceId;
  final DateTime startAt;
  final String? notes;

  Map<String, dynamic> toJson() {
    return {
      'serviceId': serviceId,
      'startAt': startAt.toUtc().toIso8601String(),
      if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
    };
  }
}

class CreatedAppointment {
  const CreatedAppointment({
    required this.id,
    required this.serviceName,
    required this.startAt,
    required this.statusName,
  });

  factory CreatedAppointment.fromJson(Map<String, dynamic> json) {
    return CreatedAppointment(
      id: json['id']?.toString() ?? '',
      serviceName: json['serviceName']?.toString() ?? '',
      startAt: DateTime.tryParse(json['startAt']?.toString() ?? '') ?? DateTime.now(),
      statusName: json['appointmentStatusName']?.toString() ?? 'Pending',
    );
  }

  final String id;
  final String serviceName;
  final DateTime startAt;
  final String statusName;
}

const bookingTimeSlots = <String>[
  '09:00',
  '10:00',
  '11:00',
  '13:00',
  '14:00',
  '15:00',
  '16:00',
];

DateTime combineDateAndTimeSlot(DateTime date, String timeSlot) {
  final parts = timeSlot.split(':');
  final hour = int.parse(parts[0]);
  final minute = int.parse(parts[1]);
  return DateTime(date.year, date.month, date.day, hour, minute);
}

TimeOfDay? parseTimeSlot(String timeSlot) {
  final parts = timeSlot.split(':');
  if (parts.length != 2) {
    return null;
  }
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) {
    return null;
  }
  return TimeOfDay(hour: hour, minute: minute);
}
