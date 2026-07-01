import 'package:flutter/foundation.dart';

/// Extracts a list of service JSON maps from common API response shapes.
List<Map<String, dynamic>> extractServiceJsonMaps(Object? data) {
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
      return extractServiceJsonMaps(result);
    }
  }

  return const [];
}

List<ServiceItem> parseServiceItems(Object? data) {
  final maps = extractServiceJsonMaps(data);
  final services = <ServiceItem>[];

  for (final json in maps) {
    try {
      final service = ServiceItem.fromJson(json);
      if (service.id.isNotEmpty) {
        services.add(service);
      }
    } catch (error, stackTrace) {
      debugPrint('[ServicesAPI] Skipped invalid service item: $error');
      debugPrint('[ServicesAPI] Item json: $json');
      debugPrint('[ServicesAPI] $stackTrace');
    }
  }

  return services;
}

class ServiceCategoryOption {
  const ServiceCategoryOption({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMinutes,
    required this.categoryId,
    required this.categoryName,
    this.averageRating,
    this.reviewCount,
    this.reason,
    this.isActive = true,
    this.imageUrl,
  });

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    return ServiceItem(
      id: _readString(json, const ['id', 'Id', 'serviceId', 'ServiceId']),
      name: _readString(json, const ['name', 'Name'], fallback: 'Service'),
      description: _readString(json, const ['description', 'Description']),
      price: _toDouble(json['price'] ?? json['Price']),
      durationMinutes: _toInt(json['durationMinutes'] ?? json['DurationMinutes']),
      categoryId: _readString(
        json,
        const ['serviceCategoryId', 'ServiceCategoryId', 'categoryId', 'CategoryId'],
      ),
      categoryName: _readString(
        json,
        const ['serviceCategoryName', 'ServiceCategoryName', 'categoryName', 'CategoryName'],
      ),
      averageRating: _toDoubleOrNull(json['averageRating'] ?? json['AverageRating']),
      reviewCount: _toIntOrNull(json['reviewCount'] ?? json['ReviewCount']),
      isActive: _toBool(json['isActive'] ?? json['IsActive'], fallback: true),
      imageUrl: _readNullableString(json, const ['imageUrl', 'ImageUrl']),
    );
  }

  factory ServiceItem.fromRecommendationJson(Map<String, dynamic> json) {
    return ServiceItem(
      id: _readString(json, const ['serviceId', 'ServiceId', 'id', 'Id']),
      name: _readString(json, const ['name', 'Name'], fallback: 'Service'),
      description: _readString(json, const ['description', 'Description']),
      price: _toDouble(json['price'] ?? json['Price']),
      durationMinutes: _toInt(json['durationMinutes'] ?? json['DurationMinutes']),
      categoryId: _readString(
        json,
        const ['serviceCategoryId', 'ServiceCategoryId', 'categoryId', 'CategoryId'],
      ),
      categoryName: _readString(
        json,
        const ['categoryName', 'CategoryName', 'serviceCategoryName', 'ServiceCategoryName'],
      ),
      averageRating: _toDoubleOrNull(json['averageRating'] ?? json['AverageRating']),
      reason: _readString(
        json,
        const ['reason', 'Reason'],
        fallback: 'Recommended for you',
      ),
      imageUrl: _readNullableString(json, const ['imageUrl', 'ImageUrl']),
    );
  }

  final String id;
  final String name;
  final String description;
  final double price;
  final int durationMinutes;
  final String categoryId;
  final String categoryName;
  final double? averageRating;
  final int? reviewCount;
  final String? reason;
  final bool isActive;
  final String? imageUrl;

  String get shortDescription {
    final text = description.trim();
    if (text.isEmpty) {
      return 'Professional ${categoryName.isNotEmpty ? categoryName.toLowerCase() : 'repair'} service.';
    }
    return text;
  }
}

class ServicesQuery {
  const ServicesQuery({
    this.search = '',
    this.categoryId,
    this.page = 1,
    this.pageSize = 50,
    this.activeOnly = false,
  });

  final String search;
  final String? categoryId;
  final int page;
  final int pageSize;
  final bool activeOnly;

  ServicesQuery copyWith({
    String? search,
    String? categoryId,
    int? page,
    int? pageSize,
    bool? activeOnly,
    bool clearCategory = false,
  }) {
    return ServicesQuery(
      search: search ?? this.search,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      activeOnly: activeOnly ?? this.activeOnly,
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
    if (categoryId != null && categoryId!.isNotEmpty) {
      params['categoryId'] = categoryId;
    }
    if (activeOnly) {
      params['isActive'] = true;
    }

    return params;
  }
}

List<ServiceCategoryOption> extractCategories(List<ServiceItem> services) {
  final map = <String, ServiceCategoryOption>{};
  for (final service in services) {
    if (service.categoryId.isEmpty) {
      continue;
    }
    map.putIfAbsent(
      service.categoryId,
      () => ServiceCategoryOption(
        id: service.categoryId,
        name: service.categoryName.isNotEmpty ? service.categoryName : 'Category',
      ),
    );
  }

  final categories = map.values.toList()
    ..sort((a, b) => a.name.compareTo(b.name));
  return categories;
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

int? _toIntOrNull(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.round();
  }
  return int.tryParse(value.toString());
}

double _toDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString() ?? '') ?? 0;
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

bool _toBool(Object? value, {required bool fallback}) {
  if (value is bool) {
    return value;
  }
  if (value is String) {
    return value.toLowerCase() == 'true';
  }
  return fallback;
}

String describeResponseShape(Object? data) {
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
