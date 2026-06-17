class CreateAppointmentRequest {
  const CreateAppointmentRequest({
    required this.serviceId,
    required this.startAt,
    required this.technicianId,
    this.notes,
  });

  final String serviceId;
  final DateTime startAt;
  final String technicianId;
  final String? notes;

  Map<String, dynamic> toJson() {
    return {
      'serviceId': serviceId,
      'startAt': startAt.toUtc().toIso8601String(),
      'technicianId': technicianId,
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

/// A real free slot returned by GET /api/availability.
class AvailableSlot {
  const AvailableSlot({
    required this.startAt,
    required this.endAt,
    required this.localStartAt,
    required this.technicians,
  });

  factory AvailableSlot.fromJson(Map<String, dynamic> json) {
    final technicians = (json['technicians'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(AvailableTechnician.fromJson)
        .toList();

    return AvailableSlot(
      startAt: DateTime.tryParse(json['startAt']?.toString() ?? '') ?? DateTime.now(),
      endAt: DateTime.tryParse(json['endAt']?.toString() ?? '') ?? DateTime.now(),
      localStartAt:
          DateTime.tryParse(json['localStartAt']?.toString() ?? '') ?? DateTime.now(),
      technicians: technicians,
    );
  }

  /// UTC instant sent to the backend when booking.
  final DateTime startAt;
  final DateTime endAt;

  /// Business-local wall-clock time shown to the user.
  final DateTime localStartAt;
  final List<AvailableTechnician> technicians;

  String get timeLabel {
    final h = localStartAt.hour.toString().padLeft(2, '0');
    final m = localStartAt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class AvailableTechnician {
  const AvailableTechnician({required this.technicianId, required this.fullName});

  factory AvailableTechnician.fromJson(Map<String, dynamic> json) {
    return AvailableTechnician(
      technicianId: json['technicianId']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
    );
  }

  final String technicianId;
  final String fullName;
}
