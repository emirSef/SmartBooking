class TechnicianListItem {
  const TechnicianListItem({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.cityName,
    required this.isActive,
    required this.serviceIds,
    required this.serviceNames,
    required this.serviceCount,
    required this.availabilityWindowCount,
  });

  factory TechnicianListItem.fromJson(Map<String, dynamic> json) {
    return TechnicianListItem(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString(),
      cityName: json['cityName']?.toString(),
      isActive: json['isActive'] as bool? ?? true,
      serviceIds: (json['serviceIds'] as List<dynamic>? ?? [])
          .map((id) => id.toString())
          .toList(),
      serviceNames: (json['serviceNames'] as List<dynamic>? ?? [])
          .map((name) => name.toString())
          .toList(),
      serviceCount: json['serviceCount'] as int? ?? 0,
      availabilityWindowCount: json['availabilityWindowCount'] as int? ?? 0,
    );
  }

  final String id;
  final String userId;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? cityName;
  final bool isActive;
  final List<String> serviceIds;
  final List<String> serviceNames;
  final int serviceCount;
  final int availabilityWindowCount;
}

class AvailabilityWindow {
  const AvailabilityWindow({
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
  });

  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final bool isAvailable;

  AvailabilityWindow copyWith({
    int? dayOfWeek,
    String? startTime,
    String? endTime,
    bool? isAvailable,
  }) {
    return AvailabilityWindow(
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dayOfWeek': dayOfWeek,
      'startTime': _normalizeTime(startTime),
      'endTime': _normalizeTime(endTime),
      'isAvailable': isAvailable,
    };
  }

  static String _normalizeTime(String value) {
    final parts = value.split(':');
    if (parts.length >= 2) {
      final hour = parts[0].padLeft(2, '0');
      final minute = parts[1].padLeft(2, '0');
      return '$hour:$minute:00';
    }
    return value;
  }

  static List<AvailabilityWindow> defaultWeek() {
    return List.generate(7, (index) {
      final enabled = index >= 1 && index <= 5;
      return AvailabilityWindow(
        dayOfWeek: index,
        startTime: '09:00',
        endTime: '17:00',
        isAvailable: enabled,
      );
    });
  }

  static const dayLabels = {
    0: 'Sunday',
    1: 'Monday',
    2: 'Tuesday',
    3: 'Wednesday',
    4: 'Thursday',
    5: 'Friday',
    6: 'Saturday',
  };
}

class CreateTechnicianFormData {
  const CreateTechnicianFormData({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    this.phoneNumber,
    required this.cityId,
    required this.isActive,
    required this.serviceIds,
    required this.availability,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String? phoneNumber;
  final String cityId;
  final bool isActive;
  final List<String> serviceIds;
  final List<AvailabilityWindow> availability;

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'email': email.trim(),
      'password': password,
      'phoneNumber': phoneNumber?.trim().isEmpty ?? true ? null : phoneNumber!.trim(),
      'cityId': cityId,
      'isActive': isActive,
      'serviceIds': serviceIds,
      'availability': availability.where((window) => window.isAvailable).map((w) => w.toJson()).toList(),
    };
  }
}

class TechniciansQuery {
  const TechniciansQuery({
    this.search = '',
    this.isActive,
    this.page = 1,
    this.pageSize = 20,
  });

  final String search;
  final bool? isActive;
  final int page;
  final int pageSize;

  TechniciansQuery copyWith({
    String? search,
    bool? isActive,
    int? page,
    int? pageSize,
    bool clearActive = false,
  }) {
    return TechniciansQuery(
      search: search ?? this.search,
      isActive: clearActive ? null : (isActive ?? this.isActive),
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
    if (isActive != null) {
      params['isActive'] = isActive;
    }

    return params;
  }
}

class PagedTechnicians {
  const PagedTechnicians({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
  });

  factory PagedTechnicians.fromJson(Map<String, dynamic> json) {
    return PagedTechnicians(
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => TechnicianListItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      page: json['page'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 20,
      totalCount: json['totalCount'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }

  final List<TechnicianListItem> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;
}

class TechnicianLookupOption {
  const TechnicianLookupOption({
    required this.id,
    required this.name,
  });

  factory TechnicianLookupOption.fromJson(Map<String, dynamic> json) {
    return TechnicianLookupOption(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  final String id;
  final String name;
}

class ServiceLookupOption {
  const ServiceLookupOption({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

class CityLookupOption {
  const CityLookupOption({
    required this.id,
    required this.name,
  });

  factory CityLookupOption.fromJson(Map<String, dynamic> json) {
    return CityLookupOption(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }

  final String id;
  final String name;
}
