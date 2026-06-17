class AdminUserItem {
  const AdminUserItem({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phoneNumber,
    this.cityId,
    this.cityName,
    required this.isActive,
    required this.roles,
    required this.createdAt,
  });

  factory AdminUserItem.fromJson(Map<String, dynamic> json) {
    return AdminUserItem(
      id: json['id']?.toString() ?? '',
      firstName: json['firstName']?.toString() ?? '',
      lastName: json['lastName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString(),
      cityId: json['cityId']?.toString(),
      cityName: json['cityName']?.toString(),
      isActive: json['isActive'] as bool? ?? true,
      roles: (json['roles'] as List<dynamic>? ?? [])
          .map((role) => role.toString())
          .toList(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phoneNumber;
  final String? cityId;
  final String? cityName;
  final bool isActive;
  final List<String> roles;
  final DateTime createdAt;

  String get fullName => '$firstName $lastName'.trim();
}

class UsersQuery {
  const UsersQuery({
    this.search = '',
    this.role,
    this.isActive,
    this.page = 1,
    this.pageSize = 20,
  });

  final String search;
  final String? role;
  final bool? isActive;
  final int page;
  final int pageSize;

  UsersQuery copyWith({
    String? search,
    String? role,
    bool? isActive,
    int? page,
    int? pageSize,
    bool clearRole = false,
    bool clearActive = false,
  }) {
    return UsersQuery(
      search: search ?? this.search,
      role: clearRole ? null : (role ?? this.role),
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
    if (role != null && role!.isNotEmpty) {
      params['role'] = role;
    }
    if (isActive != null) {
      params['isActive'] = isActive;
    }

    return params;
  }
}

class UserFormData {
  const UserFormData({
    required this.firstName,
    required this.lastName,
    this.phoneNumber,
  });

  final String firstName;
  final String lastName;
  final String? phoneNumber;

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'phoneNumber': phoneNumber?.trim().isEmpty ?? true ? null : phoneNumber!.trim(),
    };
  }
}

class PagedUsers {
  const PagedUsers({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
  });

  factory PagedUsers.fromJson(Map<String, dynamic> json) {
    return PagedUsers(
      items: (json['items'] as List<dynamic>? ?? [])
          .map((item) => AdminUserItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      page: json['page'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 20,
      totalCount: json['totalCount'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
    );
  }

  final List<AdminUserItem> items;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;
}
