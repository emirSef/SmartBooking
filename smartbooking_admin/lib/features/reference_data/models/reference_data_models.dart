class ServiceCategoryItem {
  const ServiceCategoryItem({
    required this.id,
    required this.name,
    required this.description,
    required this.isActive,
  });

  factory ServiceCategoryItem.fromJson(Map<String, dynamic> json) {
    return ServiceCategoryItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  final String id;
  final String name;
  final String description;
  final bool isActive;
}

class CountryItem {
  const CountryItem({
    required this.id,
    required this.name,
    required this.isoCode,
    required this.isActive,
  });

  factory CountryItem.fromJson(Map<String, dynamic> json) {
    return CountryItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      isoCode: json['isoCode']?.toString() ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  final String id;
  final String name;
  final String isoCode;
  final bool isActive;
}

class CityItem {
  const CityItem({
    required this.id,
    required this.countryId,
    required this.countryName,
    required this.name,
    required this.isActive,
  });

  factory CityItem.fromJson(Map<String, dynamic> json) {
    return CityItem(
      id: json['id']?.toString() ?? '',
      countryId: json['countryId']?.toString() ?? '',
      countryName: json['countryName']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  final String id;
  final String countryId;
  final String countryName;
  final String name;
  final bool isActive;
}

/// A single read-only system lookup value (e.g. an appointment status or role).
/// These are managed by the backend and drive business rules, so they are shown
/// as read-only in the admin UI.
class SystemLookupItem {
  const SystemLookupItem({
    required this.id,
    required this.name,
    required this.code,
    required this.isActive,
  });

  factory SystemLookupItem.fromJson(Map<String, dynamic> json) {
    return SystemLookupItem(
      id: json['id'] as int? ?? 0,
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  final int id;
  final String name;
  final String code;
  final bool isActive;
}

/// Aggregated read-only system lookups returned by `GET /api/lookups/system`.
class SystemLookupsData {
  const SystemLookupsData({
    required this.appointmentStatuses,
    required this.paymentStatuses,
    required this.paymentMethods,
    required this.roles,
  });

  factory SystemLookupsData.fromJson(Map<String, dynamic> json) {
    List<SystemLookupItem> parse(String key) {
      return (json[key] as List<dynamic>? ?? [])
          .map((item) => SystemLookupItem.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return SystemLookupsData(
      appointmentStatuses: parse('appointmentStatuses'),
      paymentStatuses: parse('paymentStatuses'),
      paymentMethods: parse('paymentMethods'),
      roles: parse('roles'),
    );
  }

  final List<SystemLookupItem> appointmentStatuses;
  final List<SystemLookupItem> paymentStatuses;
  final List<SystemLookupItem> paymentMethods;
  final List<SystemLookupItem> roles;
}

/// Combined read-only reference data shown on the "System Lookups" tab.
class ReferenceLookups {
  const ReferenceLookups({
    required this.countries,
    required this.system,
  });

  final List<CountryItem> countries;
  final SystemLookupsData system;
}

class PagedReferenceItems<T> {
  const PagedReferenceItems({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
  });

  factory PagedReferenceItems.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemParser,
  ) {
    return PagedReferenceItems(
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => itemParser(item as Map<String, dynamic>))
          .toList(),
      page: json['page'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 10,
      totalCount: json['totalCount'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }

  final List<T> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;
}

class ReferenceQuery {
  const ReferenceQuery({
    this.search = '',
    this.isActive,
    this.page = 1,
    this.pageSize = 20,
  });

  final String search;
  final bool? isActive;
  final int page;
  final int pageSize;

  ReferenceQuery copyWith({
    String? search,
    bool? isActive,
    int? page,
    int? pageSize,
    bool clearActive = false,
  }) {
    return ReferenceQuery(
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

class CategoryFormData {
  const CategoryFormData({
    required this.name,
    required this.description,
    required this.isActive,
  });

  final String name;
  final String description;
  final bool isActive;

  Map<String, dynamic> toCreateJson() {
    return {
      'name': name.trim(),
      'description': description.trim(),
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'name': name.trim(),
      'description': description.trim(),
      'isActive': isActive,
    };
  }
}

class CityFormData {
  const CityFormData({
    required this.countryId,
    required this.name,
    required this.isActive,
  });

  final String countryId;
  final String name;
  final bool isActive;

  Map<String, dynamic> toCreateJson() {
    return {
      'countryId': countryId,
      'name': name.trim(),
    };
  }

  Map<String, dynamic> toUpdateJson() {
    return {
      'countryId': countryId,
      'name': name.trim(),
      'isActive': isActive,
    };
  }
}

class ReferenceDeleteResult<T> {
  const ReferenceDeleteResult({
    required this.deactivated,
    this.message,
    this.item,
  });

  final bool deactivated;
  final String? message;
  final T? item;
}
