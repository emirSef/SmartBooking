class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.serviceCategoryId,
    required this.serviceCategoryName,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMinutes,
    required this.isActive,
    required this.averageRating,
    required this.reviewCount,
    this.imageUrl,
  });

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    final rawImageUrl = json['imageUrl']?.toString().trim();
    return ServiceItem(
      id: json['id']?.toString() ?? '',
      serviceCategoryId: json['serviceCategoryId']?.toString() ?? '',
      serviceCategoryName: json['serviceCategoryName']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: _toDouble(json['price']),
      durationMinutes: json['durationMinutes'] as int? ?? 0,
      isActive: json['isActive'] as bool? ?? true,
      averageRating: (json['averageRating'] as num?)?.toDouble(),
      reviewCount: json['reviewCount'] as int? ?? 0,
      imageUrl: (rawImageUrl == null || rawImageUrl.isEmpty) ? null : rawImageUrl,
    );
  }

  final String id;
  final String serviceCategoryId;
  final String serviceCategoryName;
  final String name;
  final String description;
  final double price;
  final int durationMinutes;
  final bool isActive;
  final double? averageRating;
  final int reviewCount;
  final String? imageUrl;
}

class ServiceCategoryItem {
  const ServiceCategoryItem({
    required this.id,
    required this.name,
    required this.isActive,
  });

  factory ServiceCategoryItem.fromJson(Map<String, dynamic> json) {
    return ServiceCategoryItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  final String id;
  final String name;
  final bool isActive;
}

class PagedServices {
  const PagedServices({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
  });

  factory PagedServices.fromJson(Map<String, dynamic> json) {
    return PagedServices(
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => ServiceItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      page: json['page'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 10,
      totalCount: json['totalCount'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }

  final List<ServiceItem> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;
}

class ServicesQuery {
  const ServicesQuery({
    this.search = '',
    this.categoryId,
    this.isActive,
    this.minPrice,
    this.maxPrice,
    this.page = 1,
    this.pageSize = 10,
  });

  final String search;
  final String? categoryId;
  final bool? isActive;
  final double? minPrice;
  final double? maxPrice;
  final int page;
  final int pageSize;

  ServicesQuery copyWith({
    String? search,
    String? categoryId,
    bool? isActive,
    double? minPrice,
    double? maxPrice,
    int? page,
    int? pageSize,
    bool clearCategory = false,
    bool clearActive = false,
    bool clearMinPrice = false,
    bool clearMaxPrice = false,
  }) {
    return ServicesQuery(
      search: search ?? this.search,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      isActive: clearActive ? null : (isActive ?? this.isActive),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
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
    if (categoryId != null && categoryId!.isNotEmpty) {
      params['categoryId'] = categoryId;
    }
    if (isActive != null) {
      params['isActive'] = isActive;
    }
    if (minPrice != null) {
      params['minPrice'] = minPrice;
    }
    if (maxPrice != null) {
      params['maxPrice'] = maxPrice;
    }

    return params;
  }
}

class ServiceFormData {
  const ServiceFormData({
    required this.name,
    required this.description,
    required this.serviceCategoryId,
    required this.price,
    required this.durationMinutes,
    required this.isActive,
    this.imageUrl,
  });

  final String name;
  final String description;
  final String serviceCategoryId;
  final double price;
  final int durationMinutes;
  final bool isActive;
  final String? imageUrl;

  Map<String, dynamic> toJson() {
    final trimmedImageUrl = imageUrl?.trim();
    return {
      'name': name.trim(),
      'description': description.trim(),
      'serviceCategoryId': serviceCategoryId,
      'price': price,
      'durationMinutes': durationMinutes,
      'isActive': isActive,
      'imageUrl':
          (trimmedImageUrl == null || trimmedImageUrl.isEmpty) ? null : trimmedImageUrl,
    };
  }

  Map<String, dynamic> toCreateJson() {
    final json = toJson();
    json.remove('isActive');
    return json;
  }

  Map<String, dynamic> toUpdateJson() => toJson();
}

class ServiceDeleteResult {
  const ServiceDeleteResult({
    required this.deactivated,
    this.message,
    this.service,
  });

  final bool deactivated;
  final String? message;
  final ServiceItem? service;
}

double _toDouble(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
